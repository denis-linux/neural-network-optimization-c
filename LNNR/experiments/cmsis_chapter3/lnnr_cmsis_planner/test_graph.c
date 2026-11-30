#include "lnnr_graph.h"
#include <assert.h>
#include <stdio.h>
int main(void) {
    LNNR_GraphAnalysis g; LNNR_Plan p;
    LNNR_Op chain[]={
        {.output_id=10,.output_bytes=256,.input_count=1,.inputs={-1}},
        {.output_id=20,.output_bytes=128,.input_count=1,.inputs={10}},
        {.output_id=30,.output_bytes=64,.input_count=1,.inputs={20}}};
    assert(!lnnr_plan_graph(chain,3,30,16,&g,&p));
    assert(p.arena_bytes==384 && p.tensors[0].offset==0 && p.tensors[1].offset==256 && p.tensors[2].offset==0);
    assert(g.lifetimes[0].first_use==0 && g.lifetimes[0].last_use==2);
    /* Deliberately unordered DAG: input -> two branches -> join. */
    LNNR_Op branch[]={
        {.output_id=40,.output_bytes=32,.input_count=2,.inputs={20,30}},
        {.output_id=30,.output_bytes=64,.input_count=1,.inputs={10}},
        {.output_id=10,.output_bytes=128,.input_count=1,.inputs={-1}},
        {.output_id=20,.output_bytes=64,.input_count=1,.inputs={10}}};
    assert(!lnnr_plan_graph(branch,4,40,16,&g,&p));
    assert(!lnnr_plan_validate(&p));
    assert(g.execution_order[0]==2 && g.execution_order[3]==0);
    assert(g.lifetimes[0].last_use==3); /* tensor 10 consumed by both branches */
    assert(p.arena_bytes==256); /* 128+64+64 live at branch boundary */
    LNNR_Op cycle[]={
        {.output_id=0,.output_bytes=16,.input_count=1,.inputs={1}},
        {.output_id=1,.output_bytes=16,.input_count=1,.inputs={0}}};
    assert(lnnr_analyze_graph(cycle,2,1,&g));
    LNNR_Op missing[]={ {.output_id=0,.output_bytes=16,.input_count=1,.inputs={99}} };
    assert(lnnr_analyze_graph(missing,1,0,&g));
    LNNR_Op duplicate[]={ {.output_id=0,.output_bytes=16,.input_count=1,.inputs={-1}},
                           {.output_id=0,.output_bytes=16,.input_count=1,.inputs={-1}} };
    assert(lnnr_analyze_graph(duplicate,2,0,&g));
    puts("Graph tests: PASS (chain, unordered branch/join, cycles, missing inputs, duplicate IDs)");
    return 0;
}
