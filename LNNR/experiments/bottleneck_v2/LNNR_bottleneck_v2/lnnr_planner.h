#ifndef LNNR_PLANNER_H
#define LNNR_PLANNER_H
#include <stddef.h>
#include <stdint.h>
#define LNNR_MAX_TENSORS 128
/* A lifetime is [first_use, last_use), in operation-boundary units.
 * Tensors whose lifetimes touch but do not overlap may share memory.
 * For a sequential network, output of layer i lives [i, i+2),
 * since layer i+1 reads it while producing the next output. */
typedef struct {
    size_t bytes;
    size_t offset;
    uint32_t first_use;
    uint32_t last_use;
} LNNR_Tensor;
typedef struct {
    size_t arena_bytes;
    size_t alignment;
    size_t count;
    LNNR_Tensor tensors[LNNR_MAX_TENSORS];
} LNNR_Plan;
/* Returns 0 on success, -1 for invalid parameters or overflow. */
int lnnr_plan_first_fit(LNNR_Plan *plan, const LNNR_Tensor *tensors,
                        size_t count, size_t alignment);
int lnnr_plan_validate(const LNNR_Plan *plan);
#endif
