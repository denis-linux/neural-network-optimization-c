#define _POSIX_C_SOURCE 200809L
#include "lnnr_placement.h"
#include <stdlib.h>
#include <stdio.h>
#include <string.h>
#include <math.h>
#include <time.h>
#include <stdint.h>
#include <inttypes.h>
#include <errno.h>
static volatile double sink=0;
static float weights[4][128*128],bias[4][128];
static void graph(lnnr_graph *g,int branch){
 memset(g,0,sizeof(*g));g->count=branch?5:4;g->output=g->count-1;
 g->nodes[0]=(lnnr_node){.op=LNNR_INPUT,.len=128};
 g->nodes[1]=(lnnr_node){.op=LNNR_DENSE_RELU,.a=0,.len=64,.weights=weights[0],.bias=bias[0]};
 if(branch){g->nodes[2]=(lnnr_node){.op=LNNR_DENSE_RELU,.a=1,.len=64,.weights=weights[1],.bias=bias[1]};g->nodes[3]=(lnnr_node){.op=LNNR_DENSE_RELU,.a=1,.len=64,.weights=weights[2],.bias=bias[2]};g->nodes[4]=(lnnr_node){.op=LNNR_ADD,.a=2,.b=3,.len=64};}
 else{g->nodes[2]=(lnnr_node){.op=LNNR_DENSE_RELU,.a=1,.len=32,.weights=weights[1],.bias=bias[1]};g->nodes[3]=(lnnr_node){.op=LNNR_DENSE_RELU,.a=2,.len=16,.weights=weights[2],.bias=bias[2]};}
}
static double ns(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC_RAW,&t);return (double)t.tv_sec*1.e9+(double)t.tv_nsec;}
static int cmp(const void *a,const void *b){double x=*(const double*)a,y=*(const double*)b;return (x>y)-(x<y);}
static double percentile(double *a,size_t n,double q){qsort(a,n,sizeof(double),cmp);return a[(size_t)(q*(n-1))];}
static int parse(const char *s,int min,int max){char *e;errno=0;long a=strtol(s,&e,10);return errno||*e||a<min||a>max?-1:(int)a;}
/* Clock is called around every inference: these are per-inference latency
   samples, although successive samples within a block are correlated. */
static int block(const lnnr_graph *g,const lnnr_plan *p,void *arena,size_t cap,int count,double *v,double *elapsed){
 float in[128],out[128];for(int i=0;i<128;i++)in[i]=.01f*(float)(i+1);
 double begin=ns();
 for(int i=0;i<count;i++){
  double t=ns();if(lnnr_execute(g,p,in,out,arena,cap))return -1;v[i]=(ns()-t)/1000.;
  in[0]=.125f+out[0]*.00001f;
 }
 *elapsed=(ns()-begin)/1.e9;sink+=out[0];return 0;
}
static void usage(const char *p){fprintf(stderr,"Usage: %s mlp|branch first_fit|independent|relocate [node=1] [gap_bytes=0] [pairs=20] [calls_per_block=300]\n",p);}
int main(int argc,char **argv){
 if(argc<3||argc>7){usage(argv[0]);return 2;}
 int branch=!strcmp(argv[1],"branch");if(!branch&&strcmp(argv[1],"mlp")){usage(argv[0]);return 2;}
 int node=argc>3?parse(argv[3],1,31):1;
 int gap=argc>4?parse(argv[4],0,1048576):0;
 int pairs=argc>5?parse(argv[5],1,10000):20;
 int calls=argc>6?parse(argv[6],10,100000):300;
 if(node<0||gap<0||pairs<0||calls<0){usage(argv[0]);return 2;}
 for(int n=0;n<4;n++){for(int j=0;j<128*128;j++)weights[n][j]=(float)(((j*17+n*23)%101)-50)*.0002f;for(int j=0;j<128;j++)bias[n][j]=(float)((j+n)%7)*.003f;}
 lnnr_graph g;lnnr_plan ff,alt;graph(&g,branch);
 if(lnnr_plan_graph(&g,&ff)||lnnr_plan_validate(&g,&ff,SIZE_MAX))return 3;
 if(!strcmp(argv[2],"relocate")){
  if(node>=g.count||(size_t)gap%LNNR_ALIGN||lnnr_plan_relocate(&g,&ff,node,(size_t)gap,&alt)){fprintf(stderr,"invalid relocation\n");return 2;}
 }else if(!strcmp(argv[2],"independent")){
  if(lnnr_plan_independent(&g,&alt))return 3;
 }else if(!strcmp(argv[2],"first_fit"))alt=ff;
 else{usage(argv[0]);return 2;}
 size_t cap=alt.arena_bytes>ff.arena_bytes?alt.arena_bytes:ff.arena_bytes;
 void *arena=aligned_alloc(LNNR_ALIGN,cap);if(!arena)return 3;
 /* Both plans use the exact same base address and pre-allocated arena. */
 float in[128]={0},ref[128],actual[128];
 if(lnnr_reference(&g,in,ref)||lnnr_execute(&g,&alt,in,actual,arena,cap)){free(arena);return 3;}
 for(size_t j=0;j<g.nodes[g.output].len;j++)if(fabsf(ref[j]-actual[j])>1e-6f){fprintf(stderr,"reference mismatch\n");free(arena);return 3;}
 double *v0=malloc(sizeof(double)*(size_t)calls*2),*v1=malloc(sizeof(double)*(size_t)calls*2);
 if(!v0||!v1){free(v0);free(v1);free(arena);return 3;}
 double elapsed;
 for(int k=0;k<3;k++){if(block(&g,&ff,arena,cap,calls,v0,&elapsed)||block(&g,&alt,arena,cap,calls,v1,&elapsed))return 3;}
 printf("pair,graph,mode,node,gap_bytes,arena_bytes,base_arena_bytes,arena_addr,offsets,block_order,calls,elapsed_s,p50_us,p95_us,checksum\n");
 for(int r=0;r<pairs;r++){
  /* Each pair consists of ABBA or BAAB, alternating across pairs.
     Two blocks of each mode yield the same observation count. */
  const lnnr_plan *plan[2]={&ff,&alt};
  double elapsed_by_mode[2]={0,0};size_t used[2]={0,0};
  int seq[4]={0,1,1,0};if(r&1){seq[0]=1;seq[1]=0;seq[2]=0;seq[3]=1;}
  for(int j=0;j<4;j++){
   int m=seq[j];double *v=m?v1:v0;
   if(block(&g,plan[m],arena,cap,calls,v+used[m],&elapsed))return 3;
   used[m]+=(size_t)calls;elapsed_by_mode[m]+=elapsed;
  }
  for(int m=0;m<2;m++){
   double *v=m?v1:v0;
   double p50=percentile(v,used[m],.5),p95=percentile(v,used[m],.95);
   char ofs[768];size_t off=0;
   for(int i=1;i<g.count;i++){
    int n=snprintf(ofs+off,sizeof(ofs)-off,"%s%zu",i==1?"":";",plan[m]->offsets[i]);
    if(n<0||(size_t)n>=sizeof(ofs)-off)return 3;
    off+=(size_t)n;
   }
   printf("%d,%s,%s,%d,%d,%zu,%zu,0x%" PRIxPTR ",%s,%s,%zu,%.9f,%.6f,%.6f,%.8g\n",r,argv[1],m?argv[2]:"first_fit",node,gap,plan[m]->arena_bytes,ff.arena_bytes,(uintptr_t)arena,ofs,r&1?"BAAB":"ABBA",used[m],elapsed_by_mode[m],p50,p95,(double)sink);
  }
 }
 free(v0);free(v1);free(arena);return 0;
}
