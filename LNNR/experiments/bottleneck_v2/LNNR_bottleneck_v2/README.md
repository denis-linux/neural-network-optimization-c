# LNNR: automatic First Fit memory planner + CMSIS-NN benchmark

This version replaces the **manually chosen arena offsets** in mode C with a deterministic First Fit memory planner. It keeps the three-way CMSIS-NN benchmark from the preceding project.

- A: `malloc/free` for three activation buffers on every inference (448 B peak requested).
- B: three preallocated activation buffers (448 B).
- C: one preallocated arena, whose offsets are **computed at startup** from tensor sizes and lifetimes (384 B for 128→64→32→16).

The official CMSIS-NN library is linked without modifications. All three modes use the same float32 fully-connected functions, input, weights, and biases. The filter dimension setup has been corrected to `filter_dims.n = input_features` and `filter_dims.c = output_features`.

## macOS build

Extract `lnnr_cmsis_planner` next to `CMSIS-NN` in `/Users/mas/Documents/VKR`:

```bash
cd /Users/mas/Documents/VKR
cmake -S lnnr_cmsis_planner -B lnnr_cmsis_planner/build \
  -DCMAKE_BUILD_TYPE=Release -DCMSIS_NN_DIR="$PWD/CMSIS-NN"
cmake --build lnnr_cmsis_planner/build -j
ctest --test-dir lnnr_cmsis_planner/build --output-on-failure
./lnnr_cmsis_planner/build/lnnr_bench
```

## Planner interface

- `lnnr_planner.h`, `lnnr_planner.c`: First Fit placement and independent validation.
- `test_planner.c`: checks expected 384 B placement, concurrent lifetimes, four-buffer reuse, invalid lifetime rejection.
- `main.c`: integrates the planner into the existing CMSIS-NN executor and prints the computed placement.

Each tensor is described by its byte size and a half-open lifetime `[first_use, last_use)`. For sequential layers, output `i` is live during its production operation `i` and consumption operation `i+1`, represented as `[i, i+2)`. At the start of operation 2, output 0 is dead, so output 2 can reuse its memory. Overlapping lifetimes must not share bytes. Arena offsets are aligned to 16 bytes.

Expected planner result:

```
output layer 1: bytes=256 offset=0 lifetime=[0,2)
output layer 2: bytes=128 offset=256 lifetime=[1,3)
output layer 3: bytes=64 offset=0 lifetime=[2,4)
arena=384 bytes
```

## Scope and limitations

This is a **working automatic allocator for already-described tensor lifetimes**, not yet a complete arbitrary neural network graph analyzer. Lifetime metadata is derived in `main.c` from the known sequential network. Next phase: represent general graph dependencies, derive first/last use automatically, handle persistent outputs, scratch buffers and in-place operation constraints.

Timing notes: 100 warmups; 20 batches × 1000 inferences; median and P95 are of batch-average latency, not individual inferences. The memory byte figures exclude weights, inputs, allocator metadata, and scratch buffers. The A baseline intentionally allocates all three buffers simultaneously. Repeat benchmarks on the target platform before claiming robust speedups.

## Version 2: graph analyzer (2026-11-05)

`lnnr_graph.h/.c` introduces `LNNR_Op` and `lnnr_analyze_graph`:
- Builds a deterministic topological order from tensor dependencies (declaration order need not be topological).
- Rejects missing dependencies, duplicate tensor IDs, cycles and unused intermediate outputs.
- Derives half-open lifetimes `[producer_position, last_consumer_position + 1)`; the designated graph output stays alive until `operation_count + 1`.
- Passes automatically derived intervals to `lnnr_plan_first_fit` via `lnnr_plan_graph`.
- Graph tests cover a chain, unordered branch/join graph, cycles, missing inputs and duplicate IDs.

The benchmark still **executes only the three-layer sequential FC network** with CMSIS-NN. Branch/join graphs are tested for planning, not executed by the FC benchmark. Input, weights and biases remain outside the Arena. First Fit is heuristic, not globally optimal. The plan is computed once in setup, outside the timed inference loop. The printed P95 is the P95 of batch-average times, not individual inference latency.
