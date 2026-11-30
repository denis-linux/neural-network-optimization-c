#ifndef LNNR_EARLY_FAST_H
#define LNNR_EARLY_FAST_H
#include "lnnr_early.h"
#include <stddef.h>
typedef struct {
 size_t d,c,block,nb;
 const float *weights;
 long double *weight_l1; /* [class,block], upward-rounded */
 long double *hmax; /* [block] input workspace */
 long double *suffix; /* [class, nb+1] input workspace */
 float *partial; /* [class] */
 long double *lo,*hi; /* [class] */
 int valid_weights;
} lnnr_fast_context;
int lnnr_fast_init(lnnr_fast_context *ctx,const float *weights,size_t d,size_t c,size_t block);
void lnnr_fast_destroy(lnnr_fast_context *ctx);
/* mode 0 full blocked, mode 1 bounded early, mode 2 checks without stop. Workspace is not thread-safe.
 * In mode 1 a conservative certificate may fall back to full scalar inference.
 * Caller provides a reusable per-thread context. */
int lnnr_fast_argmax(lnnr_fast_context *ctx,const float *h,const float *bias,int mode,lnnr_early_stats *stats);
#endif
