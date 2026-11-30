#include "lnnr_graph.h"
#include <string.h>
#include <stdint.h>
static int find_output(const LNNR_Op *ops, size_t n, int id) {
    for (size_t i=0;i<n;++i) if (ops[i].output_id==id) return (int)i;
    return -1;
}
int lnnr_analyze_graph(const LNNR_Op *ops, size_t count, int graph_output_id,
                       LNNR_GraphAnalysis *a) {
    if (!ops || !a || !count || count>LNNR_MAX_TENSORS || graph_output_id<0) return -1;
    LNNR_GraphAnalysis tmp={0}; tmp.count=count;
    unsigned indegree[LNNR_MAX_TENSORS]={0};
    unsigned char emitted[LNNR_MAX_TENSORS]={0};
    for (size_t i=0;i<count;++i) {
        if (ops[i].output_id<0 || !ops[i].output_bytes ||
            ops[i].input_count>LNNR_MAX_INPUTS) return -1;
        for(size_t j=0;j<i;++j) if(ops[j].output_id==ops[i].output_id) return -1;
    }
    if(find_output(ops,count,graph_output_id)<0) return -1;
    for (size_t i=0;i<count;++i) {
        for(size_t k=0;k<ops[i].input_count;++k) {
            int id=ops[i].inputs[k];
            if(id==LNNR_EXTERNAL_INPUT) continue;
            int src=find_output(ops,count,id);
            if(src<0 || (size_t)src==i) return -1;
            /* Duplicate input edges are permitted and count as separate edges. */
            ++indegree[i];
        }
    }
    for(size_t pos=0;pos<count;++pos) {
        int chosen=-1;
        for(size_t i=0;i<count;++i) if(!emitted[i] && !indegree[i]) {chosen=(int)i;break;}
        if(chosen<0) return -1; /* cycle */
        emitted[chosen]=1;
        tmp.execution_order[pos]=(size_t)chosen;
        for(size_t j=0;j<count;++j) if(!emitted[j])
            for(size_t k=0;k<ops[j].input_count;++k)
                if(ops[j].inputs[k]==ops[chosen].output_id) --indegree[j];
    }
    /* Planner input is in creation order, not source declaration order. */
    for(size_t pos=0;pos<count;++pos) {
        const LNNR_Op *op=&ops[tmp.execution_order[pos]];
        tmp.output_ids[pos]=op->output_id;
        tmp.lifetimes[pos].bytes=op->output_bytes;
        tmp.lifetimes[pos].first_use=(uint32_t)pos;
        tmp.lifetimes[pos].last_use=(uint32_t)(pos+1);
    }
    for(size_t pos=0;pos<count;++pos) {
        const LNNR_Op *op=&ops[tmp.execution_order[pos]];
        for(size_t k=0;k<op->input_count;++k) {
            int id=op->inputs[k];
            if(id==LNNR_EXTERNAL_INPUT) continue;
            for(size_t producer=0;producer<count;++producer) if(tmp.output_ids[producer]==id) {
                if(producer>=pos) return -1;
                tmp.lifetimes[producer].last_use=(uint32_t)(pos+1);
                break;
            }
        }
    }
    for(size_t pos=0;pos<count;++pos) {
        if(tmp.output_ids[pos]==graph_output_id) {
            /* Output must remain readable after the last operation. */
            tmp.lifetimes[pos].last_use=(uint32_t)(count+1);
        } else if(tmp.lifetimes[pos].last_use==(uint32_t)(pos+1)) {
            /* Reject disconnected dead tensors in this first prototype. */
            return -1;
        }
    }
    *a=tmp;
    return 0;
}
int lnnr_plan_graph(const LNNR_Op *ops,size_t count,int output_id,size_t alignment,
                    LNNR_GraphAnalysis *a,LNNR_Plan *plan) {
    if(!a || !plan || lnnr_analyze_graph(ops,count,output_id,a)) return -1;
    return lnnr_plan_first_fit(plan,a->lifetimes,count,alignment) || lnnr_plan_validate(plan) ? -1:0;
}
