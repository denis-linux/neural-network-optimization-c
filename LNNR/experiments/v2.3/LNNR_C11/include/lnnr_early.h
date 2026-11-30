#ifndef LNNR_EARLY_H
#define LNNR_EARLY_H
#include "lnnr.h"
#include <stddef.h>
typedef struct {
  size_t block_size;
  size_t multiplications;
  size_t bound_terms;
  size_t checkpoints;
  size_t early_examples;
  int stopped_early;
  int fallback;
  int class_id;
} lnnr_early_stats;
/* Evaluates only the final DENSE_RELU; h must be the exact features supplied to
   the reference final layer. Always returns the argmax, not the logits.
   mode 0: full blocked kernel, mode 1: certified early exit.
   Guarantees assume IEEE-754 binary32, finite inputs, round-to-nearest,
   no -ffast-math, and unchanged baseline accumulation order. */
int lnnr_final_argmax(const float *h, size_t dimension,
                      const float *weights, const float *bias,
                      size_t classes, size_t block, int mode,
                      lnnr_early_stats *stats);
/* Full scalar FP32 reference; ties go to lowest class index. */
int lnnr_final_reference_argmax(const float *h, size_t dim,
                               const float *weights, const float *bias,
                               size_t classes);
#endif
