# LNNR 2.3 — certified early class decision, Linux C11

This is a **research baseline**, NOT a claimed acceleration or new algorithm.
It extends the *unchanged* LNNR 2.2 source tree with `include/lnnr_early.h`,
`src/early.c`, `src/early_test.c`, and `src/early_bench.c`.

## Goal

Given the **already computed** feature vector `h` and a final `DENSE_RELU`
layer, return the *same class index* as the scalar FP32 reference. Classes are
selected by first-index argmax, including ties. Only the class index is
preserved; the algorithm does not return the whole logit vector.

The underlying complete inference network in the pilot is
`32 -> 96 (Dense + ReLU) -> 8 (Dense + ReLU) -> argmax`.
The first layer is a deterministic fixed feature transform. **Only the final
classifier head is trained** via multiclass perceptron updates on synthetic
labeled data. It is NOT an externally obtained trained real-world network.
A fixed new random stream generates held-out samples.

## Implemented methods

* `scalar_full`: full scalar FP32 reference, unchanged accumulation order;
* `blocked_full`: same scalar arithmetic in blocks, no early stopping;
* `early`: after each block, maintain one FP32 partial sum per class and
  enclose the unknown suffix by conservative interval bounds.

For each class `j` with known partial sum `s_j` and remaining terms,
`R_j = sum |w_ji * h_i|`, we form

    lower_j = max(0, s_j - R_j - E_j)
    upper_j = max(0, s_j + R_j + E_j)

where `E_j` contains a sequential FP32 rounding allowance using a
`gamma_(2n)` upper bound plus an absolute subnormal term. `R_j` is accumulated
upwards in long double; products of two FP32 operands are exactly expressible
in binary64. The interval is padded via `nextafterl`. If any input/partial
sum/bound is non-finite, or the bound would be unsafe, the code falls back to
the scalar reference. No fast-math is allowed.

The earliest class index `c` is accepted only when:

    lower[c] >  upper[j] for all j < c
    lower[c] >= upper[j] for all j > c

This preserves first-index tie breaking, including all-zero ReLU outputs.

**Scope of guarantee.** The implementation targets standard Linux x86-64,
IEEE-754 binary32, round-to-nearest, gradual underflow, and compilers that
respect `-ffp-contract=off -fno-fast-math -frounding-math` and do not reassociate
or silently use different kernel semantics. It is not a formal proof about
arbitrary compiler flags, fused kernels, GPU libraries, NaN payloads, or all
possible IEEE floating-point environments. The baseline contract is exactly
this scalar accumulation kernel, not general inference engines. Full float
output equality and real-number equality are NOT claimed.

## Build and test

    make clean
    make -j4
    make test
    make reverse_test
    ./lnnr_early_bench 8 5 > results/early_bench_linux.txt

Optional sanitizer test:

    cc -std=c11 -O1 -g -fsanitize=address,undefined -fno-omit-frame-pointer \
       -ffp-contract=off -fno-fast-math -frounding-math -Iinclude \
       src/early.c src/early_test.c -lm -o early_test_asan
    ./early_test_asan

## Reading the measurements

`TIMING`: only final dense layer + class selection; `WHOLE`: preprocessing
Dense/ReLU + final layer. Both exclude training and dataset construction.
In both cases the scalar full and blocked/early share inputs and weights.
Methods run interleaved in changing order. These are technical **pilot**
measurements on the available container CPU; not a target Linux CPU and not
statistical confirmation.

`OPERATIONS` reports actual FP32 multiplications in the final layer. However,
`bound_terms` are additional FP32-weight/feature product magnitudes, including
repetitive rescanning. Reducing neural MACs can therefore **increase total
work**. Early stopping rate is not the same as arithmetic savings.

## Experimental conclusion

The conservative reference implementation frequently certifies a class early
but currently rescans every remaining suffix for every class at each
checkpoint. This makes bounds orders of magnitude more expensive than the
fully computed final layer. The research question going forward is whether a
*cheap, rigorous incremental bound with comparable pruning power* can be
computed and maintained; the current design is a negative speed baseline.

## Next scientific steps

1. Implement and verify suffix bounds with one linear preprocessing pass;
   carefully account for its cost against the full dense layer.
2. Compare with block sizes / class counts and hard near-tie cases.
3. Use a genuinely pretrained neural network with separate training,
   tuning and held-out inference datasets.
4. Measure with multiple independent processes, hardware metadata,
   CPU affinity, and raw per-block samples. Use paired control measurements.
5. Compare rigorous and approximate variants; retain exact verification
   and fallback semantics.

The new module does NOT currently plug its early classifier directly into
`lnnr_execute`; it is a separately callable final-layer research path
using the same `DENSE_RELU` scalar kernel semantics. This separation keeps
LNNR 2.2 experiments unaffected.
