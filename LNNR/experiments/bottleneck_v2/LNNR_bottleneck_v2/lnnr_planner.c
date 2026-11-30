#include "lnnr_planner.h"
#include <stdint.h>
#include <string.h>
#include <limits.h>

static int align_up(size_t n, size_t alignment, size_t *out) {
    if (!alignment || (alignment & (alignment - 1)) || n > SIZE_MAX - (alignment - 1)) return -1;
    *out = (n + alignment - 1) & ~(alignment - 1);
    return 0;
}
static int temporal_overlap(const LNNR_Tensor *a, const LNNR_Tensor *b) {
    return a->first_use < b->last_use && b->first_use < a->last_use;
}
static int spatial_overlap(const LNNR_Tensor *a, const LNNR_Tensor *b) {
    return a->offset < b->offset + b->bytes && b->offset < a->offset + a->bytes;
}
int lnnr_plan_first_fit(LNNR_Plan *plan, const LNNR_Tensor *tensors,
                        size_t count, size_t alignment) {
    if (!plan || !tensors || !count || count > LNNR_MAX_TENSORS ||
        !alignment || (alignment & (alignment - 1))) return -1;
    LNNR_Plan tmp = {0};
    tmp.count = count;
    tmp.alignment = alignment;
    for (size_t i = 0; i < count; ++i) {
        if (!tensors[i].bytes || tensors[i].first_use >= tensors[i].last_use ||
            (i && tensors[i].first_use < tensors[i-1].first_use)) return -1;
        tmp.tensors[i] = tensors[i];
        size_t candidate = 0;
        /* Ищем первый свободный участок памяти.
           Буферы, которые используются одновременно, не должны пересекаться. */
        for (;;) {
            size_t next = SIZE_MAX;
            int conflict = 0;
            if (candidate > SIZE_MAX - tmp.tensors[i].bytes) return -1;
            tmp.tensors[i].offset = candidate;
            for (size_t j = 0; j < i; ++j) {
                if (temporal_overlap(&tmp.tensors[i], &tmp.tensors[j]) &&
                    spatial_overlap(&tmp.tensors[i], &tmp.tensors[j])) {
                    size_t end;
                    if (tmp.tensors[j].offset > SIZE_MAX - tmp.tensors[j].bytes ||
                        align_up(tmp.tensors[j].offset + tmp.tensors[j].bytes, alignment, &end)) return -1;
                    if (end > candidate && end < next) next = end;
                    conflict = 1;
                }
            }
            if (!conflict) break;
            if (next == SIZE_MAX) return -1;
            candidate = next;
        }
        size_t end = candidate + tmp.tensors[i].bytes;
        if (end > tmp.arena_bytes) tmp.arena_bytes = end;
    }
    if (align_up(tmp.arena_bytes, alignment, &tmp.arena_bytes)) return -1;
    *plan = tmp;
    return 0;
}
int lnnr_plan_validate(const LNNR_Plan *plan) {
    if (!plan || !plan->count || plan->count > LNNR_MAX_TENSORS ||
        !plan->alignment || (plan->alignment & (plan->alignment - 1))) return -1;
    for (size_t i = 0; i < plan->count; ++i) {
        const LNNR_Tensor *a = &plan->tensors[i];
        if (!a->bytes || a->first_use >= a->last_use ||
            a->offset % plan->alignment || a->offset > plan->arena_bytes ||
            a->bytes > plan->arena_bytes - a->offset) return -1;
        for (size_t j = 0; j < i; ++j)
            if (temporal_overlap(a, &plan->tensors[j]) && spatial_overlap(a, &plan->tensors[j])) return -1;
    }
    return 0;
}
