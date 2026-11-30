#define _POSIX_C_SOURCE 200809L
#include "lnnr.h"
#include <pthread.h>
#include <stdatomic.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <time.h>
#include <math.h>
#include <sys/resource.h>
#ifdef __APPLE__
#include <mach/mach.h>
#endif
#define MAX_WORKERS 16
#define QUEUE_CAP 2048
#define MAX_SAMPLES 200000
static double wall(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return (double)t.tv_sec+1e-9*t.tv_nsec;}
static void nap(double s){if(s<=0)return;struct timespec ts={(time_t)s,(long)((s-(time_t)s)*1e9)};nanosleep(&ts,NULL);}
static float W[3][128*128],B[3][128];
static void setup(lnnr_graph *g){
 memset(g,0,sizeof(*g));g->count=4;g->output=3;
 g->nodes[0]=(lnnr_node){.op=LNNR_INPUT,.len=128};
 int lengths[]={64,32,16,0};int prev=128;
 for(int i=1;i<4;i++){
  for(int j=0;j<lengths[i-1]*prev;j++)W[i-1][j]=(float)((j*19+i*7)%103-51)*0.0002f;
  for(int j=0;j<lengths[i-1];j++)B[i-1][j]=(float)((j+i)%9)*0.001f;
  g->nodes[i]=(lnnr_node){.op=LNNR_DENSE_RELU,.a=i-1,.len=(size_t)lengths[i-1],.weights=W[i-1],.bias=B[i-1]};prev=lengths[i-1];
 }
}
typedef struct {uint64_t id;double arrive;} request;
typedef struct {
 request ring[QUEUE_CAP];size_t head,tail,queued,peak;int closed;
 uint64_t arrived,completed,dropped;double wait_sum;
 pthread_mutex_t mu;pthread_cond_t cond;
 lnnr_graph graph;lnnr_plan plan;int mode,work,workers;
 double *sojourn[MAX_WORKERS],*service[MAX_WORKERS];size_t sizes[MAX_WORKERS];
} server;
typedef struct {server *s;int id;} worker_arg;
static void* worker_main(void *arg){
 worker_arg *w=arg;server *s=w->s;int id=w->id;
 void *arena=NULL;float *buffers[LNNR_MAX_NODES]={0};
 if(s->mode==1){arena=aligned_alloc(LNNR_ALIGN,s->plan.arena_bytes);if(!arena)return NULL;}
 else {for(int k=1;k<s->graph.count;k++){buffers[k]=malloc(s->graph.nodes[k].len*sizeof(float));if(!buffers[k])return NULL;}}
 float input[128],out[16];
 for(;;){
  pthread_mutex_lock(&s->mu);
  while(!s->queued&&!s->closed)pthread_cond_wait(&s->cond,&s->mu);
  if(!s->queued&&s->closed){pthread_mutex_unlock(&s->mu);break;}
  request r=s->ring[s->head];s->head=(s->head+1)%QUEUE_CAP;s->queued--;
  pthread_mutex_unlock(&s->mu);
  double begun=wall();
  for(int k=0;k<128;k++)input[k]=(float)((r.id+k*3)%4096)*0.0001f;
  for(int repeat=0;repeat<s->work;repeat++){
   input[0]=(float)((r.id+repeat)%2048)*0.0003f;
   int status=s->mode==1?lnnr_execute(&s->graph,&s->plan,input,out,arena,s->plan.arena_bytes):lnnr_execute_separate(&s->graph,input,out,buffers);
   if(status){fprintf(stderr,"execute failed\n");abort();}
  }
  double finished=wall();
  if(s->sizes[id]<MAX_SAMPLES){size_t ix=s->sizes[id]++;s->sojourn[id][ix]=(finished-r.arrive)*1e6;s->service[id][ix]=(finished-begun)*1e6;}
  pthread_mutex_lock(&s->mu);s->completed++;s->wait_sum+=begun-r.arrive;pthread_mutex_unlock(&s->mu);
 }
 free(arena);for(int k=1;k<s->graph.count;k++)free(buffers[k]);return NULL;
}
static int cmp(const void *aa,const void *bb){double a=*(const double*)aa,b=*(const double*)bb;return (a>b)-(a<b);}
static double pct(double *x,size_t n,double v){return n?x[(size_t)((n-1)*v)]:NAN;}
static int run(int mode,int nthreads,int work,double rate,double duration,int trial){
 server *s=calloc(1,sizeof(*s));if(!s)return 2;
 setup(&s->graph);if(lnnr_plan_graph(&s->graph,&s->plan))return 2;
 s->mode=mode;s->workers=nthreads;s->work=work;
 pthread_mutex_init(&s->mu,NULL);pthread_cond_init(&s->cond,NULL);
 pthread_t threads[MAX_WORKERS];worker_arg args[MAX_WORKERS];
 for(int i=0;i<nthreads;i++){
  s->sojourn[i]=calloc(MAX_SAMPLES,sizeof(double));s->service[i]=calloc(MAX_SAMPLES,sizeof(double));
  if(!s->sojourn[i]||!s->service[i])return 2;
  args[i]=(worker_arg){.s=s,.id=i};if(pthread_create(&threads[i],NULL,worker_main,&args[i]))return 2;
 }
 double start=wall(),next=start,deadline=start+duration;
 // finite deterministic periodic arrivals, queue full => explicitly count drop
 uint64_t id=0;
 while(next<deadline){
  double t=wall();if(next>t)nap(next-t);
  t=wall();
  pthread_mutex_lock(&s->mu);
  s->arrived++;
  if(s->queued==QUEUE_CAP)s->dropped++;
  else {s->ring[s->tail]=(request){.id=id,.arrive=t};s->tail=(s->tail+1)%QUEUE_CAP;s->queued++;if(s->queued>s->peak)s->peak=s->queued;pthread_cond_signal(&s->cond);}
  pthread_mutex_unlock(&s->mu);
  id++;next=start+(double)id/rate;
 }
 double producer_end=wall();
 pthread_mutex_lock(&s->mu);s->closed=1;pthread_cond_broadcast(&s->cond);pthread_mutex_unlock(&s->mu);
 for(int i=0;i<nthreads;i++)pthread_join(threads[i],NULL);
 double end=wall();size_t count=0;for(int i=0;i<nthreads;i++)count+=s->sizes[i];
 double *lat=malloc((count?count:1)*sizeof(double)),*svc=malloc((count?count:1)*sizeof(double));if(!lat||!svc)return 2;
 size_t ofs=0;for(int i=0;i<nthreads;i++){memcpy(lat+ofs,s->sojourn[i],s->sizes[i]*sizeof(double));memcpy(svc+ofs,s->service[i],s->sizes[i]*sizeof(double));ofs+=s->sizes[i];}
 qsort(lat,count,sizeof(double),cmp);qsort(svc,count,sizeof(double),cmp);
 unsigned long long rss_kib=0;
#if defined(__APPLE__)
 /* macOS: task_info provides current resident size in bytes. */
 mach_task_basic_info_data_t info;
 mach_msg_type_number_t mach_info_count=MACH_TASK_BASIC_INFO_COUNT;
 if(task_info(mach_task_self(), MACH_TASK_BASIC_INFO, (task_info_t)&info, &mach_info_count)==KERN_SUCCESS)
  rss_kib=(unsigned long long)info.resident_size/1024ULL;
#elif defined(__linux__)
 /* Linux: ru_maxrss is peak resident set in KiB. */
 struct rusage r={0};
 if(getrusage(RUSAGE_SELF,&r)==0)rss_kib=(unsigned long long)r.ru_maxrss;
#endif
 size_t activation=(mode==1?s->plan.arena_bytes:s->plan.separate_bytes)*(size_t)nthreads;
 printf("%d,%s,%d,%d,%.0f,%.4f,%llu,%llu,%llu,%zu,%llu,%.2f,%.2f,%.2f,%.2f,%.2f,%zu,%.3f,%llu\n",
 trial,mode==1?"first_fit":"persistent",nthreads,work,rate,duration,(unsigned long long)s->arrived,(unsigned long long)s->completed,(unsigned long long)s->dropped,s->peak,(unsigned long long)count,pct(lat,count,0.5),pct(lat,count,0.95),pct(lat,count,0.99),pct(svc,count,0.95),s->completed/(end-start),activation,end-producer_end,rss_kib);
 for(int i=0;i<nthreads;i++){free(s->sojourn[i]);free(s->service[i]);}
 free(lat);free(svc);pthread_cond_destroy(&s->cond);pthread_mutex_destroy(&s->mu);free(s);
 return 0;
}
int main(int argc,char **argv){
 if(argc!=6){fprintf(stderr,"Usage: %s threads(1..16) work(1..1000) requests_per_sec duration_sec trials\n",argv[0]);return 2;}
 int threads=atoi(argv[1]),work=atoi(argv[2]),trials=atoi(argv[5]);double rate=atof(argv[3]),duration=atof(argv[4]);
 if(threads<1||threads>16||work<1||work>1000||trials<1||trials>30||rate<1||rate>100000||duration<0.2||duration>60)return 2;
 puts("trial,mode,threads,work_repetitions,offered_per_s,producer_duration_s,arrivals,completed,dropped,peak_queue,latency_samples,end_to_end_p50_us,end_to_end_p95_us,end_to_end_p99_us,service_p95_us,throughput_including_drain_per_s,activation_payload_bytes,drain_s,process_rss_kib_platform_specific");
 for(int i=0;i<trials;i++){
  // alternate order so fixed OS drift cannot always favor one mode
  int m=i%2; if(run(m,threads,work,rate,duration,i)||run(1-m,threads,work,rate,duration,i))return 1;
 }
 return 0;
}
