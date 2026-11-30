#include "lnnr.h"
#include <stdlib.h>
#include <string.h>
#include <stdint.h>
#include <math.h>

static size_t align_up(size_t x){return (x+LNNR_ALIGN-1)&~(size_t)(LNNR_ALIGN-1);}
static int valid_graph(const lnnr_graph *g){
 if(!g||g->count<2||g->count>LNNR_MAX_NODES||g->output<0||g->output>=g->count||g->nodes[0].op!=LNNR_INPUT||g->nodes[0].len==0)return 0;
 for(int i=1;i<g->count;i++){
  const lnnr_node *n=&g->nodes[i];
  if(!n->len||n->len>SIZE_MAX/sizeof(float)||n->a<0||n->a>=i)return 0;
  if(n->op==LNNR_DENSE_RELU){if(!n->weights||!n->bias)return 0;}
  else if(n->op==LNNR_ADD){if(n->b<0||n->b>=i||g->nodes[n->a].len!=n->len||g->nodes[n->b].len!=n->len)return 0;}
  else return 0;
 }
 return 1;
}
int lnnr_plan_graph(const lnnr_graph *g,lnnr_plan *p){
 if(!p||!valid_graph(g))return -1;
 memset(p,0,sizeof(*p));
 for(int i=0;i<g->count;i++)p->last_use[i]=i;
 for(int i=1;i<g->count;i++){
  const lnnr_node *n=&g->nodes[i];
  if(p->last_use[n->a]<i)p->last_use[n->a]=i;
  if(n->op==LNNR_ADD&&p->last_use[n->b]<i)p->last_use[n->b]=i;
 }
 if(p->last_use[g->output]<g->count)p->last_use[g->output]=g->count;
 // input lives outside the activation arena; no offset allocation
 size_t high=0,sum=0;
 for(int i=1;i<g->count;i++){
  size_t bytes=align_up(g->nodes[i].len*sizeof(float));
  if(sum>SIZE_MAX-bytes)return -1;
  sum+=bytes;
  size_t pos=0;
  for(;;){
   int conflict=0;
   for(int j=1;j<i;j++){
    // last use is inclusive: inputs to node i cannot be overwritten by node i
    if(p->last_use[j]>=i && pos<p->offsets[j]+align_up(g->nodes[j].len*sizeof(float)) && pos+bytes>p->offsets[j]){
     pos=p->offsets[j]+align_up(g->nodes[j].len*sizeof(float)); conflict=1;break;
    }
   }
   if(!conflict)break;
  }
  if(pos>SIZE_MAX-bytes)return -1;
  p->offsets[i]=pos;
  if(high<pos+bytes)high=pos+bytes;
 }
 p->arena_bytes=high;p->separate_bytes=sum;
 return 0;
}
static void compute(const lnnr_graph *g,int i,const float *a,const float *b,float *dst){
 const lnnr_node *n=&g->nodes[i];
 if(n->op==LNNR_ADD){for(size_t k=0;k<n->len;k++)dst[k]=a[k]+b[k];return;}
 size_t in=g->nodes[n->a].len;
 for(size_t k=0;k<n->len;k++){
  float v=n->bias[k];const float *w=n->weights+k*in;
  for(size_t j=0;j<in;j++)v+=w[j]*a[j];
  dst[k]=v>0?v:0;
 }
}
int lnnr_execute(const lnnr_graph *g,const lnnr_plan *p,const float *input,float *output,void *arena,size_t cap){
 if(!g||!p||!input||!output||!arena||cap<p->arena_bytes||!valid_graph(g))return -1;
 if(((uintptr_t)arena%LNNR_ALIGN)!=0)return -1;
 const float *ptr[LNNR_MAX_NODES]={0};ptr[0]=input;
 for(int i=1;i<g->count;i++){
  float *dst=(float*)((unsigned char*)arena+p->offsets[i]);
  compute(g,i,ptr[g->nodes[i].a],g->nodes[i].op==LNNR_ADD?ptr[g->nodes[i].b]:NULL,dst);
  ptr[i]=dst;
 }
 memcpy(output,ptr[g->output],g->nodes[g->output].len*sizeof(float));return 0;
}
int lnnr_reference(const lnnr_graph *g,const float *input,float *output){
 if(!valid_graph(g)||!input||!output)return -1;
 float *ptr[LNNR_MAX_NODES]={0};ptr[0]=(float*)input;
 for(int i=1;i<g->count;i++){
  ptr[i]=malloc(g->nodes[i].len*sizeof(float));
  if(!ptr[i]){for(int j=1;j<i;j++)free(ptr[j]);return -1;}
  compute(g,i,ptr[g->nodes[i].a],g->nodes[i].op==LNNR_ADD?ptr[g->nodes[i].b]:NULL,ptr[i]);
 }
 memcpy(output,ptr[g->output],g->nodes[g->output].len*sizeof(float));
 for(int i=1;i<g->count;i++)free(ptr[i]);
 return 0;
}

int lnnr_execute_separate(const lnnr_graph *g,const float *input,float *output,float *buffers[LNNR_MAX_NODES]){
 if(!valid_graph(g)||!input||!output||!buffers)return -1;
 const float *ptr[LNNR_MAX_NODES]={0};ptr[0]=input;
 for(int i=1;i<g->count;i++){
  if(!buffers[i])return -1;
  compute(g,i,ptr[g->nodes[i].a],g->nodes[i].op==LNNR_ADD?ptr[g->nodes[i].b]:NULL,buffers[i]);
  ptr[i]=buffers[i];
 }
 memcpy(output,ptr[g->output],g->nodes[g->output].len*sizeof(float));return 0;
}
