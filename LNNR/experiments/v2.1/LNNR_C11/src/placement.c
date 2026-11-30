#include "lnnr_placement.h"
#include <stdint.h>
#include <string.h>
#include <limits.h>
static int add_safe(size_t a,size_t b,size_t *r){if(a>SIZE_MAX-b)return -1;*r=a+b;return 0;}
static int align_safe(size_t x,size_t *r){size_t a=LNNR_ALIGN;if(!a||(a&(a-1))||x>SIZE_MAX-(a-1))return -1;*r=(x+a-1)&~(a-1);return 0;}
static int overlap(size_t a,size_t al,size_t b,size_t bl){return a<b+bl&&b<a+al;}
int lnnr_plan_validate(const lnnr_graph *g,const lnnr_plan *p,size_t budget){
 lnnr_plan derived; if(!p||lnnr_plan_graph(g,&derived))return -1;
 if(!p->arena_bytes||p->arena_bytes>budget)return -1;
 if(p->separate_bytes!=derived.separate_bytes)return -1;
 size_t peak=0;
 for(int i=0;i<g->count;i++)if(p->last_use[i]!=derived.last_use[i])return -1;
 for(int i=1;i<g->count;i++){
  size_t raw,sz,end;
  if(g->nodes[i].len>SIZE_MAX/sizeof(float))return -1;
  raw=g->nodes[i].len*sizeof(float);
  if(align_safe(raw,&sz)||p->offsets[i]%LNNR_ALIGN||add_safe(p->offsets[i],sz,&end)||end>p->arena_bytes)return -1;
  if(end>peak)peak=end;
  for(int j=1;j<i;j++){
   size_t rawj,szj;
   if(g->nodes[j].len>SIZE_MAX/sizeof(float))return -1;
   rawj=g->nodes[j].len*sizeof(float);
   if(align_safe(rawj,&szj))return -1;
   if(p->last_use[j]>=i&&overlap(p->offsets[i],sz,p->offsets[j],szj))return -1;
  }
 }
 /* Do not accept misleading arena size smaller than any slice. */
 return peak<=p->arena_bytes?0:-1;
}
int lnnr_plan_relocate(const lnnr_graph *g,const lnnr_plan *base,int node,size_t gap,lnnr_plan *out){
 size_t start,bytes,end;lnnr_plan q;
 if(!out||!g||!base||node<=0||node>=g->count||gap%LNNR_ALIGN||lnnr_plan_validate(g,base,SIZE_MAX))return -1;
 q=*base;
 if(add_safe(base->arena_bytes,gap,&start)||align_safe(start,&start)||g->nodes[node].len>SIZE_MAX/sizeof(float)||align_safe(g->nodes[node].len*sizeof(float),&bytes)||add_safe(start,bytes,&end))return -1;
 q.offsets[node]=start;q.arena_bytes=end;
 if(lnnr_plan_validate(g,&q,SIZE_MAX))return -1;
 *out=q;return 0;
}
int lnnr_plan_independent(const lnnr_graph *g,lnnr_plan *out){
 lnnr_plan q;size_t cursor=0;
 if(!out||lnnr_plan_graph(g,&q))return -1;
 for(int i=1;i<g->count;i++){
  size_t bytes,end;
  if(g->nodes[i].len>SIZE_MAX/sizeof(float)||align_safe(g->nodes[i].len*sizeof(float),&bytes)||align_safe(cursor,&cursor)||add_safe(cursor,bytes,&end))return -1;
  q.offsets[i]=cursor;cursor=end;
 }
 q.arena_bytes=cursor;
 if(lnnr_plan_validate(g,&q,SIZE_MAX))return -1;
 *out=q;return 0;
}
/* Unlike relocate(), permit moves into existing free gaps, bounded by arena budget. */
int lnnr_plan_move_offset(const lnnr_graph *g,const lnnr_plan *base,int node,size_t offset,lnnr_plan *out){
 lnnr_plan q;size_t bytes,end;
 if(!out||!g||!base||node<=0||node>=g->count||offset%LNNR_ALIGN||lnnr_plan_validate(g,base,SIZE_MAX))return -1;
 if(g->nodes[node].len>SIZE_MAX/sizeof(float)||align_safe(g->nodes[node].len*sizeof(float),&bytes)||add_safe(offset,bytes,&end))return -1;
 q=*base;q.offsets[node]=offset;
 if(end>q.arena_bytes)q.arena_bytes=end;
 /* Recompute actual peak in case the moved buffer used to set the peak. */
 size_t peak=0;
 for(int i=1;i<g->count;i++){
  size_t sz,stop;if(align_safe(g->nodes[i].len*sizeof(float),&sz)||add_safe(q.offsets[i],sz,&stop))return -1;
  if(stop>peak)peak=stop;
 }
 q.arena_bytes=peak;
 if(lnnr_plan_validate(g,&q,SIZE_MAX))return -1;
 *out=q;return 0;
}
