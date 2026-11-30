#include "lnnr.h"
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <math.h>
#include <string.h>
#include <stdalign.h>

static uint32_t rng=0x1234abddu;
static uint32_t next(void){rng^=rng<<13;rng^=rng>>17;rng^=rng<<5;return rng;}
static int overlaps(size_t a,size_t al,size_t b,size_t bl){return a<b+bl&&b<a+al;}
static size_t up(size_t n){return (n+LNNR_ALIGN-1)&~(size_t)(LNNR_ALIGN-1);}
static int check(const lnnr_graph *g,const lnnr_plan *p){
 if(p->arena_bytes>p->separate_bytes)return 0;
 for(int i=1;i<g->count;i++){
  size_t si=up(g->nodes[i].len*sizeof(float));
  if(p->offsets[i]%LNNR_ALIGN||p->offsets[i]+si>p->arena_bytes)return 0;
  for(int j=1;j<i;j++){
   size_t sj=up(g->nodes[j].len*sizeof(float));
   if(p->last_use[j]>=i && overlaps(p->offsets[i],si,p->offsets[j],sj))return 0;
  }
 }
 return 1;
}
int main(void){
 static float weights[LNNR_MAX_NODES][16*16],bias[LNNR_MAX_NODES][16];
 size_t cases=0;double errmax=0;int reused=0;
 for(int seed=0;seed<500;seed++){
  lnnr_graph g={0};g.count=5+(int)(next()%22);g.output=g.count-1;
  g.nodes[0]=(lnnr_node){.op=LNNR_INPUT,.len=16};
  for(int i=1;i<g.count;i++){
   for(int j=0;j<256;j++)weights[i][j]=(float)((int)(next()%2001)-1000)*0.00001f;
   for(int j=0;j<16;j++)bias[i][j]=(float)((int)(next()%201)-100)*0.001f;
   int a=(int)(next()%(uint32_t)i);
   if(i>1 && next()%3==0){int b=(int)(next()%(uint32_t)i);g.nodes[i]=(lnnr_node){.op=LNNR_ADD,.a=a,.b=b,.len=16};}
   else g.nodes[i]=(lnnr_node){.op=LNNR_DENSE_RELU,.a=a,.len=16,.weights=weights[i],.bias=bias[i]};
  }
  lnnr_plan p={0};if(lnnr_plan_graph(&g,&p)||!check(&g,&p)){fprintf(stderr,"planner violation seed=%d\n",seed);return 1;}
  if(p.arena_bytes<p.separate_bytes)reused++;
  void *arena=aligned_alloc(LNNR_ALIGN,p.arena_bytes);if(!arena)return 2;
  for(int v=0;v<10;v++){
   float in[16],ref[16],out[16];for(int j=0;j<16;j++)in[j]=(float)((int)(next()%2001)-1000)*0.001f;
   if(lnnr_reference(&g,in,ref)||lnnr_execute(&g,&p,in,out,arena,p.arena_bytes))return 2;
   for(int j=0;j<16;j++){
    double e=fabs((double)ref[j]-(double)out[j]);if(e>errmax)errmax=e;
    if(e>1e-5||!isfinite(out[j])){fprintf(stderr,"output differs seed=%d vector=%d node=%d error=%g\n",seed,v,j,e);return 1;}
   }
   cases++;
  }
  free(arena);
 }
 printf("random_DAG_graphs=500 vectors=%zu checksum_match=PASS max_abs_err=%.9g graphs_reusing_memory=%d\n",cases,errmax,reused);
 return 0;
}
