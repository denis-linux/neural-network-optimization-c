#include "lnnr_schedule.h"
#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
/* CPU reference executor for a DAG with COPY, RELU, ADD, independent of CMSIS-NN. */
static int run(const LNNR_Op *ops,size_t n,const size_t *order,const LNNR_Plan *p,
               int output_id,float *result) {
 float *arena=calloc(1,p->arena_bytes);if(!arena)return -1;
 int ids[LNNR_EXACT_LIMIT]; float *ptrs[LNNR_EXACT_LIMIT];
 for(size_t pos=0;pos<n;pos++) {
  const LNNR_Op *op=&ops[order[pos]];
  float *dst=(float*)((unsigned char*)arena+p->tensors[pos].offset);
  size_t elements=op->output_bytes/sizeof(float);
  if(op->input_count==0) {for(size_t j=0;j<elements;j++)dst[j]=(float)(op->output_id+j);}
  else {
   float *a=NULL,*b=NULL;
   for(size_t k=0;k<pos;k++) {
    if(ids[k]==op->inputs[0])a=ptrs[k];
    if(op->input_count>1 && ids[k]==op->inputs[1])b=ptrs[k];
   }
   if(!a || (op->input_count>1 && !b)) {free(arena);return -1;}
   for(size_t j=0;j<elements;j++) {
    float v=op->input_count>1?a[j]+b[j]:a[j];
    dst[j]=op->input_count==1 && op->output_id==4?fmaxf(v,0.0f):v;
   }
  }
  ids[pos]=op->output_id;ptrs[pos]=dst;
 }
 for(size_t pos=0;pos<n;pos++) if(ids[pos]==output_id) {
  memcpy(result,ptrs[pos],ops[order[pos]].output_bytes);free(arena);return 0;
 }
 free(arena);return -1;
}
int main(void) {
 const LNNR_Op ops[]={
  {.output_id=1,.output_bytes=64,.input_count=0},
  {.output_id=2,.output_bytes=64,.input_count=1,.inputs={1}},
  {.output_id=3,.output_bytes=64,.input_count=1,.inputs={1}},
  {.output_id=4,.output_bytes=64,.input_count=2,.inputs={2,3}}
 };
 const size_t n=sizeof(ops)/sizeof(ops[0]);
 LNNR_GraphAnalysis a;LNNR_Plan base,best;
 assert(!lnnr_plan_graph(ops,n,4,16,&a,&base));
 size_t order[LNNR_EXACT_LIMIT],tested=0;
 assert(!lnnr_optimize_schedule(ops,n,4,16,order,&best,&tested));
 assert(tested==2 && best.arena_bytes<=base.arena_bytes);
 size_t original[]={0,1,2,3};float x[16],y[16];
 assert(!run(ops,n,original,&base,4,x));
 assert(!run(ops,n,order,&best,4,y));
 for(size_t i=0;i<16;i++)assert(fabsf(x[i]-y[i])<1e-6f);
 printf("Graph execution verified: baseline=%zu B, best=%zu B, schedules=%zu, output_equal=yes\n",
 base.arena_bytes,best.arena_bytes,tested);
 return 0;
}
