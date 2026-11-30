#ifndef LNNR_SCHEDULE_H
#define LNNR_SCHEDULE_H
#include "lnnr_graph.h"
#define LNNR_EXACT_LIMIT 8
/* Exact search over topological orders for small DAGs; minimizes First Fit arena. */
int lnnr_optimize_schedule(const LNNR_Op *ops, size_t count, int output_id,
                           size_t alignment, size_t *order, LNNR_Plan *best_plan,
                           size_t *evaluated);
#endif
