#define _POSIX_C_SOURCE 200809L
#include "lnnr.h"
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <math.h>
#include <time.h>
#include <stdatomic.h>

#define MAX_THREADS 16
#define REPEATS 9
static double now(void){struct timespec ts;clock_gettime(CLOCK_MONOTONIC,&ts);return ts.tv_sec+ts.tv_nsec*1e-9;}
static float weights[4][128*128],bias[4][128];
static void init_weights(void){for(int n=0;n<4;n++){for(int i=0;i<128*128;i++)weights[n][i]=(float)(((i*17+n*23)%101)-50)*0.0002f;for(int i=0;i<128;i++)bias[n][i]=(float)((i+n)%7)*0.003f;}}
static void make_graph(lnnr_graph *g,int branched){
 memset(g,0,sizeof(*g));g->count=branched?5:4;g->output=g->count-1;
 g->nodes[0]=(lnnr_node){.op=LNNR_INPUT,.len=128};
 g->nodes[1]=(lnnr_node){.op=LNNR_DENSE_RELU,.a=0,.len=64,.weights=weights[0],.bias=bias[0]};
 if(!branched){g->nodes[2]=(lnnr_node){.op=LNNR_DENSE_RELU,.a=1,.len=32,.weights=weights[1],.bias=bias[1]};g->nodes[3]=(lnnr_node){.op=LNNR_DENSE_RELU,.a=2,.len=16,.weights=weights[2],.bias=bias[2]};}
 else {g->nodes[2]=(lnnr_node){.op=LNNR_DENSE_RELU,.a=1,.len=64,.weights=weights[1],.bias=bias[1]};g->nodes[3]=(lnnr_node){.op=LNNR_DENSE_RELU,.a=1,.len=64,.weights=weights[2],.bias=bias[2]};g->nodes[4]=(lnnr_node){.op=LNNR_ADD,.a=2,.b=3,.len=64};}
}
static int test_graph(int branched){
 lnnr_graph g;lnnr_plan p;make_graph(&g,branched);if(lnnr_plan_graph(&g,&p))return -1;
 void *arena=aligned_alloc(LNNR_ALIGN,p.arena_bytes);if(!arena)return -1;
 float input[128],out[128],ref[128],sep[128];double maxerr=0;
 float *buffers[LNNR_MAX_NODES]={0};for(int j=1;j<g.count;j++){buffers[j]=malloc(g.nodes[j].len*sizeof(float));if(!buffers[j])return -1;}
 for(int k=0;k<100;k++){
  for(int i=0;i<128;i++)input[i]=sinf((float)(i*3+k)*0.09f);
  if(lnnr_reference(&g,input,ref)||lnnr_execute(&g,&p,input,out,arena,p.arena_bytes)||lnnr_execute_separate(&g,input,sep,buffers)){free(arena);return -1;}
  for(size_t j=0;j<g.nodes[g.output].len;j++){double err=fabs((double)out[j]-ref[j]);if(err>maxerr)maxerr=err;if(err>1e-5||fabs((double)sep[j]-ref[j])>1e-5){free(arena);return -1;}}
 }
 printf("TEST graph=%s arena=%zu separate=%zu saved=%.1f%% max_error=%.9g PASS\n",branched?"branch":"mlp",p.arena_bytes,p.separate_bytes,100.*(1.-(double)p.arena_bytes/p.separate_bytes),maxerr);
 free(arena);for(int j=1;j<g.count;j++)free(buffers[j]);return 0;
}
typedef struct {const lnnr_graph *g;const lnnr_plan *p;int mode;atomic_int *stop;uint64_t done;double *latencies;size_t latency_cap;size_t count;} worker;
static void *run_worker(void *arg){
 worker *w=arg;float in[128],out[128];for(int i=0;i<128;i++)in[i]=0.01f*i;
 void *arena=NULL;float *buffers[LNNR_MAX_NODES]={0};
 if(w->mode==2){for(int i=1;i<w->g->count;i++){buffers[i]=malloc(w->g->nodes[i].len*sizeof(float));if(!buffers[i])return NULL;}}
 if(w->mode==1){arena=aligned_alloc(LNNR_ALIGN,w->p->arena_bytes);if(!arena)return NULL;}
 while(!atomic_load_explicit(w->stop,memory_order_relaxed)){
  double t0=now();
  if(w->mode==0)lnnr_reference(w->g,in,out);
  else if(w->mode==2)lnnr_execute_separate(w->g,in,out,buffers);
  else lnnr_execute(w->g,w->p,in,out,arena,w->p->arena_bytes);
  double dt=now()-t0;
  if(w->count<w->latency_cap)w->latencies[w->count++]=dt*1e6;
  w->done++;
  in[0]=out[0]*0.00001f+0.1f;
 }
 free(arena);for(int i=1;i<w->g->count;i++)free(buffers[i]);return NULL;
}
static int cmp_double(const void *a,const void *b){double x=*(const double*)a,y=*(const double*)b;return (x>y)-(x<y);}
static void benchmark(int branched,int threads,int mode,double seconds,int repeat){
 lnnr_graph g;lnnr_plan p;make_graph(&g,branched);lnnr_plan_graph(&g,&p);
 pthread_t tids[MAX_THREADS];worker ws[MAX_THREADS]={0};atomic_int stop=0;
 for(int i=0;i<threads;i++){ws[i]=(worker){.g=&g,.p=&p,.mode=mode,.stop=&stop,.latency_cap=200000};ws[i].latencies=malloc(ws[i].latency_cap*sizeof(double));if(!ws[i].latencies){fprintf(stderr,"allocation failed\n");exit(2);}}
 double t0=now();for(int i=0;i<threads;i++)if(pthread_create(&tids[i],NULL,run_worker,&ws[i]))exit(2);
 struct timespec sleep_time={(time_t)seconds,(long)((seconds-(time_t)seconds)*1e9)};nanosleep(&sleep_time,NULL);
 atomic_store(&stop,1);for(int i=0;i<threads;i++)pthread_join(tids[i],NULL);
 double elapsed=now()-t0;uint64_t total=0;size_t n=0;
 for(int i=0;i<threads;i++){total+=ws[i].done;n+=ws[i].count;}
 double *all=malloc((n?n:1)*sizeof(double));size_t off=0;
 for(int i=0;i<threads;i++){memcpy(all+off,ws[i].latencies,ws[i].count*sizeof(double));off+=ws[i].count;free(ws[i].latencies);}
 qsort(all,n,sizeof(double),cmp_double);
 double p50=n?all[(size_t)(0.50*(n-1))]:0,p95=n?all[(size_t)(0.95*(n-1))]:0,p99=n?all[(size_t)(0.99*(n-1))]:0;
 // measured bytes: only activation buffers; malloc allocator metadata excluded
 size_t activation_bytes=(mode==1? p.arena_bytes:p.separate_bytes)*(size_t)threads;
 printf("%s,%s,%d,%d,%.6f,%llu,%.3f,%.3f,%.3f,%.3f,%zu,%zu\n",branched?"branch":"mlp",mode==1?"first_fit":(mode==2?"persistent":"malloc_free"),threads,repeat,elapsed,(unsigned long long)total,total/elapsed,p50,p95,p99,activation_bytes,n);
 free(all);
}
int main(int argc,char **argv){
 init_weights();if(argc<2){fprintf(stderr,"Usage: %s test | bench [threads=1] [seconds=0.5] [repeats=9] | budget [seconds=0.3] [repeats=9]\n",argv[0]);return 2;}
 if(!strcmp(argv[1],"test"))return test_graph(0)||test_graph(1)?1:0;
 if(!strcmp(argv[1],"budget")){
  double sec=argc>2?atof(argv[2]):0.3;int repeats=argc>3?atoi(argv[3]):9;
  if(sec<0.05||sec>120||repeats<1||repeats>100)return 2;
  puts("budget_bytes,graph,mode,threads,repeat,elapsed_s,inferences,throughput_per_s,p50_us,p95_us,p99_us,activation_bytes,latency_samples");
  const size_t budgets[]={768,1536,3072,6144};
  for(int r=0;r<repeats;r++)for(int graph=0;graph<2;graph++){
   lnnr_graph g;lnnr_plan p;make_graph(&g,graph);lnnr_plan_graph(&g,&p);
   for(size_t b=0;b<sizeof(budgets)/sizeof(budgets[0]);b++)for(int k=0;k<2;k++){
    int mode=(r+k)%2?1:2;
    size_t per=mode==1?p.arena_bytes:p.separate_bytes;
    int threads=(int)(budgets[b]/per);if(threads>8)threads=8;
    if(threads<1)continue;
    printf("%zu,",budgets[b]);benchmark(graph,threads,mode,sec,r);
   }
  }
  return 0;
 }
 if(!strcmp(argv[1],"bench")){
  int threads=argc>2?atoi(argv[2]):1;double sec=argc>3?atof(argv[3]):0.5;int repeats=argc>4?atoi(argv[4]):REPEATS;
  if(threads<1||threads>MAX_THREADS||sec<0.05||sec>120||repeats<1||repeats>100){fprintf(stderr,"invalid arguments\n");return 2;}
  puts("graph,mode,threads,repeat,elapsed_s,inferences,throughput_per_s,p50_us,p95_us,p99_us,activation_bytes,latency_samples");
  for(int r=0;r<repeats;r++)for(int graph=0;graph<2;graph++)for(int k=0;k<3;k++)benchmark(graph,threads,(r+k)%3,sec,r);
  return 0;
 }
 return 2;
}
