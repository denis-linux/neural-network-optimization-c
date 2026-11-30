#define _POSIX_C_SOURCE 200809L
#include "lnnr_placement.h"
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>
#include <stdint.h>
static float weights[4][128*128],bias[4][128];
static void graph(lnnr_graph *g,int branch){
 memset(g,0,sizeof(*g));g->count=branch?5:4;g->output=g->count-1;
 g->nodes[0]=(lnnr_node){.op=LNNR_INPUT,.len=128};
 g->nodes[1]=(lnnr_node){.op=LNNR_DENSE_RELU,.a=0,.len=64,.weights=weights[0],.bias=bias[0]};
 if(branch){g->nodes[2]=(lnnr_node){.op=LNNR_DENSE_RELU,.a=1,.len=64,.weights=weights[1],.bias=bias[1]};g->nodes[3]=(lnnr_node){.op=LNNR_DENSE_RELU,.a=1,.len=64,.weights=weights[2],.bias=bias[2]};g->nodes[4]=(lnnr_node){.op=LNNR_ADD,.a=2,.b=3,.len=64};}
 else{g->nodes[2]=(lnnr_node){.op=LNNR_DENSE_RELU,.a=1,.len=32,.weights=weights[1],.bias=bias[1]};g->nodes[3]=(lnnr_node){.op=LNNR_DENSE_RELU,.a=2,.len=16,.weights=weights[2],.bias=bias[2]};}
}
static int check(const lnnr_graph *g,const lnnr_plan *p){
 void *arena=aligned_alloc(LNNR_ALIGN,p->arena_bytes);if(!arena)return -1;
 float in[128],out[128],ref[128];
 for(int r=0;r<25;r++){
  for(int i=0;i<128;i++)in[i]=(float)sin((double)(r*13+i)*.013);
  if(lnnr_reference(g,in,ref)||lnnr_execute(g,p,in,out,arena,p->arena_bytes)){free(arena);return -1;}
  for(size_t i=0;i<g->nodes[g->output].len;i++)if(fabsf(ref[i]-out[i])>1e-6f){free(arena);return -1;}
 }
 free(arena);return 0;
}
int main(void){
 for(int n=0;n<4;n++){for(int j=0;j<128*128;j++)weights[n][j]=(float)((j*17+n)%71-35)*.0001f;for(int j=0;j<128;j++)bias[n][j]=.001f;}
 for(int branched=0;branched<2;branched++){
  lnnr_graph g;lnnr_plan ff,ind,alt,bad;graph(&g,branched);
  if(lnnr_plan_graph(&g,&ff)||lnnr_plan_validate(&g,&ff,ff.arena_bytes)||lnnr_plan_independent(&g,&ind)||check(&g,&ff)||check(&g,&ind))return 1;
  if(lnnr_plan_validate(&g,&ff,ff.arena_bytes-1)==0)return 2;
  for(int i=1;i<g.count;i++)for(int k=0;k<4;k++){
   if(lnnr_plan_relocate(&g,&ff,i,(size_t)k*LNNR_ALIGN,&alt)||check(&g,&alt))return 3;
   lnnr_plan moved; if(lnnr_plan_move_offset(&g,&ff,i,ff.offsets[i],&moved)||check(&g,&moved))return 6;
   bad=alt;bad.offsets[i]++;if(lnnr_plan_validate(&g,&bad,SIZE_MAX)==0)return 4;
  }
  bad=ind;bad.offsets[2]=bad.offsets[1];if(lnnr_plan_validate(&g,&bad,SIZE_MAX)==0)return 5;
  printf("PASS graph=%s ff=%zu independent=%zu relocated_plans=%d\n",branched?"branch":"mlp",ff.arena_bytes,ind.arena_bytes,(g.count-1)*4);
 }
 return 0;
}
