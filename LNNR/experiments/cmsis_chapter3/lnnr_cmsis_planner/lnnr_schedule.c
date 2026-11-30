#include "lnnr_schedule.h"
#include <string.h>
#include <stdint.h>
typedef struct {
 const LNNR_Op *ops; size_t n,align; int output_id;
 size_t cur[LNNR_EXACT_LIMIT],best[LNNR_EXACT_LIMIT],evaluated;
 unsigned char used[LNNR_EXACT_LIMIT];
 size_t best_bytes; LNNR_Plan plan;
} Search;
static int ready(const Search *s,size_t i) {
 for(size_t k=0;k<s->ops[i].input_count;k++) {
  int id=s->ops[i].inputs[k]; if(id==LNNR_EXTERNAL_INPUT) continue;
  int found=0;
  for(size_t j=0;j<s->n;j++) if(s->ops[j].output_id==id) {
   found=1; if(!s->used[j]) return 0; break;
  }
  if(!found) return 0;
 }
 return 1;
}
static void dfs(Search *s,size_t depth) {
 if(depth==s->n) {
  LNNR_Op reordered[LNNR_EXACT_LIMIT];
  for(size_t i=0;i<s->n;i++) reordered[i]=s->ops[s->cur[i]];
  LNNR_GraphAnalysis analysis; LNNR_Plan p;
  if(lnnr_plan_graph(reordered,s->n,s->output_id,s->align,&analysis,&p)) return;
  s->evaluated++;
  if(p.arena_bytes<s->best_bytes) {
   s->best_bytes=p.arena_bytes; s->plan=p;
   memcpy(s->best,s->cur,s->n*sizeof(size_t));
  }
  return;
 }
 for(size_t i=0;i<s->n;i++) if(!s->used[i] && ready(s,i)) {
  s->used[i]=1; s->cur[depth]=i;
  dfs(s,depth+1); s->used[i]=0;
 }
}
int lnnr_optimize_schedule(const LNNR_Op *ops,size_t count,int output_id,
 size_t alignment,size_t *order,LNNR_Plan *best_plan,size_t *evaluated) {
 if(!ops || !order || !best_plan || !evaluated || !count || count>LNNR_EXACT_LIMIT ||
    !alignment || (alignment&(alignment-1))) return -1;
 LNNR_GraphAnalysis check;
 if(lnnr_analyze_graph(ops,count,output_id,&check)) return -1;
 Search s={0}; s.ops=ops;s.n=count;s.output_id=output_id;s.align=alignment;s.best_bytes=SIZE_MAX;
 dfs(&s,0);
 if(!s.evaluated) return -1;
 memcpy(order,s.best,count*sizeof(size_t));*best_plan=s.plan;*evaluated=s.evaluated;
 return 0;
}
