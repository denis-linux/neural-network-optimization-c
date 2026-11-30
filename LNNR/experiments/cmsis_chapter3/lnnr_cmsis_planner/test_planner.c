#include "lnnr_planner.h"
#include <assert.h>
#include <stdio.h>
int main(void) {
    LNNR_Plan p;
    LNNR_Tensor chain[] = {{256,0,0,2},{128,0,1,3},{64,0,2,4}};
    assert(!lnnr_plan_first_fit(&p, chain, 3, 16));
    assert(!lnnr_plan_validate(&p));
    assert(p.arena_bytes == 384);
    assert(p.tensors[0].offset == 0 && p.tensors[1].offset == 256 && p.tensors[2].offset == 0);
    LNNR_Tensor all_live[] = {{32,0,0,4},{48,0,1,4},{16,0,2,4}};
    assert(!lnnr_plan_first_fit(&p, all_live, 3, 16));
    assert(p.arena_bytes == 96 && !lnnr_plan_validate(&p));
    LNNR_Tensor chain4[] = {{256,0,0,2},{128,0,1,3},{64,0,2,4},{32,0,3,5}};
    assert(!lnnr_plan_first_fit(&p, chain4, 4, 16));
    assert(p.arena_bytes == 384 && !lnnr_plan_validate(&p));
    LNNR_Tensor invalid[] = {{64,0,2,2}};
    assert(lnnr_plan_first_fit(&p, invalid, 1, 16));
    puts("Planner tests: PASS (384 B, overlaps, reuse, invalid lifetimes)");
    return 0;
}
