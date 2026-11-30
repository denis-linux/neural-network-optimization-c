#ifndef LNNR_PLACEMENT_H
#define LNNR_PLACEMENT_H
#include "lnnr.h"
#include <stddef.h>
/* Check graph, offsets, lifetime interference, alignment and arena bounds.
   A last use at instruction t is inclusive: a buffer consumed by t cannot be
   overwritten by the output of instruction t. */
int lnnr_plan_validate(const lnnr_graph *g, const lnnr_plan *p, size_t budget);
/* Starting from a valid plan, relocate a single node output to the end
   of the original arena, optionally with a (multiple-of-alignment) gap.
   This is a deliberately simple CONTROL, not the proposed novel algorithm. */
int lnnr_plan_relocate(const lnnr_graph *g, const lnnr_plan *base,
                       int node, size_t gap, lnnr_plan *out);
/* Make a safe non-reusing plan with distinct aligned slices. */
int lnnr_plan_independent(const lnnr_graph *g, lnnr_plan *out);
int lnnr_plan_move_offset(const lnnr_graph *g, const lnnr_plan *base, int node, size_t new_offset, lnnr_plan *out);
#endif
