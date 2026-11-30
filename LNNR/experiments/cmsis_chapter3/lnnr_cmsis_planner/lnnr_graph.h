#ifndef LNNR_GRAPH_H
#define LNNR_GRAPH_H
#include "lnnr_planner.h"
#define LNNR_MAX_INPUTS 8
#define LNNR_EXTERNAL_INPUT (-1)
/* One output tensor per operation. Tensor identifiers are unique nonnegative integers. */
typedef struct {
    int output_id;
    size_t output_bytes;
    size_t input_count;
    int inputs[LNNR_MAX_INPUTS];
} LNNR_Op;
typedef struct {
    size_t count;
    int output_ids[LNNR_MAX_TENSORS]; /* planner tensor index -> tensor ID */
    size_t execution_order[LNNR_MAX_TENSORS]; /* execution position -> original op index */
    LNNR_Tensor lifetimes[LNNR_MAX_TENSORS];
} LNNR_GraphAnalysis;
/* Topological ordering, dependency checks, tensor lifetimes. Returns -1 for invalid graph. */
int lnnr_analyze_graph(const LNNR_Op *ops, size_t count, int graph_output_id,
                       LNNR_GraphAnalysis *analysis);
int lnnr_plan_graph(const LNNR_Op *ops, size_t count, int graph_output_id,
                    size_t alignment, LNNR_GraphAnalysis *analysis, LNNR_Plan *plan);
#endif
