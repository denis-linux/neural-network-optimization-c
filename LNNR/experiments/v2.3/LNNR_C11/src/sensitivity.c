#define _GNU_SOURCE
#define _POSIX_C_SOURCE 200809L
#include "lnnr_placement.h"
#include <errno.h>
#include <inttypes.h>
#include <limits.h>
#include <math.h>
#include <sched.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

/* A causal placement probe, not an optimizer. A/B use the same kernels and base. */
typedef struct {int depth,width,input,branch_every,node,shift,pairs,calls,warmup,base_shift,seed;double budget;char topo[16],mode[20];const char *samples;int check_only;} options;
static volatile double sink=0;
static double nsec(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC_RAW,&t);return (double)t.tv_sec*1.e9+(double)t.tv_nsec;}
static int cmp(const void*a,const void*b){double x=*(const double*)a,y=*(const double*)b;return (x>y)-(x<y);}
static double pct(const double*a,size_t n,double p){double *v=malloc(n*sizeof(double));if(!v)return NAN;memcpy(v,a,n*sizeof(double));qsort(v,n,sizeof(double),cmp);double x=v[(size_t)((n-1)*p)];free(v);return x;}
static int getnum(const char *s,int low,int high,int *out){char *e;errno=0;long v=strtol(s,&e,10);if(errno||*e||v<low||v>high)return -1;*out=(int)v;return 0;}
static uint32_t step(uint32_t *s){*s^=*s<<13;*s^=*s>>17;*s^=*s<<5;return *s;}
static int build(lnnr_graph*g,const options*o,float***allocated){
 memset(g,0,sizeof(*g));g->count=o->depth+1;g->output=o->depth;
 g->nodes[0]=(lnnr_node){.op=LNNR_INPUT,.len=(size_t)o->input};
 float **mem=calloc((size_t)o->depth*2,sizeof(float*));if(!mem)return -1;
 uint32_t s=(uint32_t)o->seed;if(!s)s=1;
 for(int i=1;i<g->count;i++){
  int is_add=0,a=i-1,b=0;
  if(!strcmp(o->topo,"fork") && i>=4 && (i-1)%o->branch_every==0){is_add=1;a=i-2;b=i-1;}
  else if(!strcmp(o->topo,"random") && i>=3 && i%o->branch_every==0){is_add=1;a=1+(int)(step(&s)%(uint32_t)(i-1));b=i-1;}
  if(is_add){g->nodes[i]=(lnnr_node){.op=LNNR_ADD,.a=a,.b=b,.len=(size_t)o->width};continue;}
  size_t in=g->nodes[a].len,w=(size_t)o->width;
  if(in>SIZE_MAX/w||in*w>SIZE_MAX/sizeof(float))goto fail;
  float *weights=malloc(w*in*sizeof(float)),*bias=malloc(w*sizeof(float));if(!weights||!bias){free(weights);free(bias);goto fail;}
  mem[2*(i-1)]=weights;mem[2*(i-1)+1]=bias;
  for(size_t j=0;j<w*in;j++)weights[j]=(float)((int)(step(&s)%201)-100)*.00008f;
  for(size_t j=0;j<w;j++)bias[j]=(float)((int)(step(&s)%101)-50)*.00002f;
  g->nodes[i]=(lnnr_node){.op=LNNR_DENSE_RELU,.a=a,.len=w,.weights=weights,.bias=bias};
 }
 *allocated=mem;return 0;
 fail:for(int i=0;i<2*o->depth;i++)free(mem[i]);free(mem);return -1;
}
/* Every computed node must lie on a dependency path to the graph output. */
static int graph_all_reachable(const lnnr_graph *g){
 unsigned char seen[LNNR_MAX_NODES]={0};
 if(g->output<=0||g->output>=g->count)return -1;
 seen[g->output]=1;
 for(int i=g->count-1;i>=1;i--){
  if(!seen[i]){fprintf(stderr,"DEAD_NODE,%d\n",i);return -1;}
  const lnnr_node *v=&g->nodes[i];
  if(v->op==LNNR_DENSE_RELU){if(v->a<0||v->a>=i)return -1;seen[v->a]=1;}
  else if(v->op==LNNR_ADD){if(v->a<0||v->a>=i||v->b<0||v->b>=i)return -1;seen[v->a]=seen[v->b]=1;}
 }
 return 0;
}
/* Encode the effective mapping, not a request like --shift 0. */
static void plan_encoding(const lnnr_graph *g,const lnnr_plan *p,char *out,size_t n){
 size_t used=0;out[0]=0;
 for(int i=1;i<g->count;i++){
  int r=snprintf(out+used,n-used,"%s%zu",i==1?"":";",p->offsets[i]);
  if(r<0||(size_t)r>=n-used){out[0]=0;return;}used+=(size_t)r;
 }
}
static int same_offsets(const lnnr_graph*g,const lnnr_plan*a,const lnnr_plan*b){
 for(int i=1;i<g->count;i++)if(a->offsets[i]!=b->offsets[i])return 0;
 return 1;
}
static void freedata(float**mem,int depth){if(mem){for(int i=0;i<2*depth;i++)free(mem[i]);free(mem);}}
static void usage(void){fprintf(stderr,"Usage: lnnr_sensitivity [--topology chain|fork|random] [--depth 8] [--width 64] [--input 64] [--branch-every 4] [--seed 17] [--mode same|independent|move] [--node 1] [--shift 0] [--budget 0.25] [--pairs 12] [--calls 300] [--warmup 100] [--base-shift 0] [--samples raw.csv] [--check-only 1]\\n");}
static int args(int argc,char**argv,options*o){
 *o=(options){.depth=8,.width=64,.input=64,.branch_every=4,.node=1,.shift=0,.pairs=12,.calls=300,.warmup=100,.base_shift=0,.seed=17,.budget=.25};strcpy(o->topo,"chain");strcpy(o->mode,"move");
 for(int i=1;i<argc;i++){
  if(i+1>=argc)return -1;
  const char *k=argv[i],*v=argv[++i];int *field=NULL,lo=0,hi=1000000;
  if(!strcmp(k,"--topology")){if(strlen(v)>=sizeof(o->topo))return -1;strcpy(o->topo,v);}
  else if(!strcmp(k,"--mode")){if(strlen(v)>=sizeof(o->mode))return -1;strcpy(o->mode,v);}
  else if(!strcmp(k,"--samples"))o->samples=v;
  else if(!strcmp(k,"--check-only")){if(strcmp(v,"0")&&strcmp(v,"1"))return -1;o->check_only=atoi(v);}
  else if(!strcmp(k,"--budget")){char *end;errno=0;o->budget=strtod(v,&end);if(errno||*end||!isfinite(o->budget)||o->budget<0||o->budget>10)return -1;}
  else{
   if(!strcmp(k,"--depth")){field=&o->depth;lo=2;hi=LNNR_MAX_NODES-1;}
   else if(!strcmp(k,"--width")){field=&o->width;lo=1;hi=2048;}
   else if(!strcmp(k,"--input")){field=&o->input;lo=1;hi=2048;}
   else if(!strcmp(k,"--branch-every")){field=&o->branch_every;lo=3;hi=30;}
   else if(!strcmp(k,"--node")){field=&o->node;lo=1;hi=LNNR_MAX_NODES-1;}
   else if(!strcmp(k,"--shift")){field=&o->shift;lo=0;hi=16777216;}
   else if(!strcmp(k,"--pairs")){field=&o->pairs;lo=1;hi=100000;}
   else if(!strcmp(k,"--calls")){field=&o->calls;lo=10;hi=100000;}
   else if(!strcmp(k,"--warmup")){field=&o->warmup;lo=0;hi=100000;}
   else if(!strcmp(k,"--base-shift")){field=&o->base_shift;lo=0;hi=4096;}
   else if(!strcmp(k,"--seed")){field=&o->seed;lo=1;hi=INT_MAX;}
   else return -1;
   if(getnum(v,lo,hi,field))return -1;
  }
 }
 if(strcmp(o->topo,"chain")&&strcmp(o->topo,"fork")&&strcmp(o->topo,"random"))return -1;
 if(strcmp(o->mode,"same")&&strcmp(o->mode,"independent")&&strcmp(o->mode,"move"))return -1;
 if(o->node>o->depth||o->shift%LNNR_ALIGN||o->base_shift%LNNR_ALIGN)return -1;
 return 0;
}
static int one(const lnnr_graph*g,const lnnr_plan*p,void*arena,size_t cap,float*input,float*output,double*lat,int calls){
 for(int j=0;j<calls;j++){
  double st=nsec();if(lnnr_execute(g,p,input,output,arena,cap))return -1;
  double us=(nsec()-st)/1000.;if(lat)lat[j]=us;
  input[0]=.07f+output[0]*.00001f;
 }
 sink+=output[0];return 0;
}
int main(int argc,char**argv){
 options o;if(args(argc,argv,&o)){usage();return 2;}
 lnnr_graph*g=malloc(sizeof(*g));lnnr_plan ff,alt;float**alloc=NULL,*input=NULL,*output=NULL,*reference=NULL,*raw_memory=NULL;double *samples=NULL;FILE*raw=NULL;int rc=3;
 if(!g||build(g,&o,&alloc)||graph_all_reachable(g)||lnnr_plan_graph(g,&ff)||lnnr_plan_validate(g,&ff,SIZE_MAX))goto done;
 if(o.check_only){int adds=0;for(int i=1;i<g->count;i++)if(g->nodes[i].op==LNNR_ADD)adds++;printf("GRAPH_OK,topology=%s,depth=%d,width=%d,seed=%d,reachable_nodes=%d,add_nodes=%d\n",o.topo,o.depth,o.width,o.seed,g->count-1,adds);rc=0;goto done;}
 if(!strcmp(o.mode,"same"))alt=ff;
 else if(!strcmp(o.mode,"independent")){if(lnnr_plan_independent(g,&alt))goto done;}
 else {if(lnnr_plan_move_offset(g,&ff,o.node,(size_t)o.shift,&alt)){fprintf(stderr,"INVALID_PLAN,node=%d,shift=%d\n",o.node,o.shift);rc=4;goto done;}}
 int identical=same_offsets(g,&ff,&alt);
 char encoding[8192];plan_encoding(g,&alt,encoding,sizeof(encoding));if(!encoding[0])goto done;
 const char *plan_class=identical?"same_plan":"changed_plan";
 double budget=(double)ff.arena_bytes*(1+o.budget);
 if((double)alt.arena_bytes>budget+1e-8){fprintf(stderr,"OVER_BUDGET,base=%zu,alternative=%zu,budget=%.3f\n",ff.arena_bytes,alt.arena_bytes,budget);rc=5;goto done;}
 size_t cap=alt.arena_bytes>ff.arena_bytes?alt.arena_bytes:ff.arena_bytes;
 if(cap>SIZE_MAX-(size_t)o.base_shift-LNNR_ALIGN)goto done;
 raw_memory=aligned_alloc(LNNR_ALIGN,((cap+(size_t)o.base_shift+LNNR_ALIGN-1)/LNNR_ALIGN)*LNNR_ALIGN);
 input=calloc((size_t)o.input,sizeof(float));output=calloc((size_t)o.width,sizeof(float));reference=calloc((size_t)o.width,sizeof(float));samples=malloc((size_t)o.calls*sizeof(double));
 if(!raw_memory||!input||!output||!reference||!samples)goto done;
 void*arena=(unsigned char*)raw_memory+o.base_shift;
 for(int j=0;j<o.input;j++)input[j]=(float)(j+1)*.0001f;
 if(lnnr_reference(g,input,reference)||lnnr_execute(g,&alt,input,output,arena,cap))goto done;
 for(int j=0;j<o.width;j++)if(fabsf(output[j]-reference[j])>1e-5f){fprintf(stderr,"REFERENCE_MISMATCH\n");goto done;}
 if(o.samples){raw=fopen(o.samples,"w");if(!raw){perror("samples");goto done;}fprintf(raw,"pair,block,mode,call,latency_us\n");}
 for(int k=0;k<o.warmup;k++){if(lnnr_execute(g,&ff,input,output,arena,cap)||lnnr_execute(g,&alt,input,output,arena,cap))goto done;}
 printf("pair,block,mode,topology,depth,width,input,branch_every,seed,node,shift,base_shift,arena_base,arena_bytes,baseline_arena_bytes,ratio,used_cpu,affinity_cpu_count,p50_us,p95_us,mean_us,elapsed_s,calls,checksum,plan_class,plan_offsets\n");
 int affinity_count=-1;cpu_set_t set;if(sched_getaffinity(0,sizeof(set),&set)==0)affinity_count=CPU_COUNT(&set);
 for(int pair=0;pair<o.pairs;pair++){
  int seq[4]={0,1,1,0};if(pair&1){seq[0]=1;seq[1]=0;seq[2]=0;seq[3]=1;}
  for(int b=0;b<4;b++){
   int mode=seq[b];const lnnr_plan*p=mode?&alt:&ff;
   double st=nsec();if(one(g,p,arena,cap,input,output,samples,o.calls))goto done;
   double elapsed=(nsec()-st)*1e-9;
   /* Raw file writes take place AFTER the timed block, never per inference. */
   if(raw)for(int k=0;k<o.calls;k++)fprintf(raw,"%d,%d,%d,%d,%.9f\n",pair,b,mode,k,samples[k]);
   double mean=0;for(int k=0;k<o.calls;k++)mean+=samples[k];mean/=o.calls;
   printf("%d,%d,%s,%s,%d,%d,%d,%d,%d,%d,%d,%d,0x%" PRIxPTR ",%zu,%zu,%.6f,%d,%d,%.9f,%.9f,%.9f,%.9f,%d,%.9g,%s,%s\n",pair,b,mode?o.mode:"first_fit",o.topo,o.depth,o.width,o.input,o.branch_every,o.seed,o.node,o.shift,o.base_shift,(uintptr_t)arena,p->arena_bytes,ff.arena_bytes,(double)p->arena_bytes/ff.arena_bytes,sched_getcpu(),affinity_count,pct(samples,(size_t)o.calls,.5),pct(samples,(size_t)o.calls,.95),mean,elapsed,o.calls,(double)sink,plan_class,mode?encoding:"baseline");
  }
 }
 rc=0;
 done:if(raw)fclose(raw);free(samples);free(reference);free(output);free(input);free(raw_memory);freedata(alloc,o.depth);free(g);return rc;
}
