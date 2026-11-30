# LNNR — Chapter 3 experiments (macOS/Linux)

Place the folder `lnnr_cmsis_planner` **beside** the official `CMSIS-NN` checkout:

```
VKR/
  CMSIS-NN/
  lnnr_cmsis_planner/
    run.sh
    CMakeLists.txt
    main.c
    lnnr_graph.c, lnnr_planner.c, lnnr_schedule.c
```

Run:

```bash
cd /Users/mas/Documents/VKR/lnnr_cmsis_planner
bash run.sh
```

The script configures CMake, builds CMSIS-NN and LNNR, runs unit tests, benchmarks the **actual CMSIS-NN float32 FC** network 128→64→32→16 in three modes, and runs a separate CPU-only graph-scheduling experiment. The full output is saved to `results/latest.txt`.

A: 3 malloc/free per inference; B: 3 persistent buffers (448 bytes); C: automatically analyzed lifetimes + First Fit arena (384 bytes). The number of allocation calls counts only calls instrumented in our benchmark. A's reported persistent activation memory is 0 but temporary peak is nonzero. All modes use identical weights, inputs and CMSIS-NN kernels.

The schedule demo enumerates topological orders for a small branching graph and checks equality of outputs. It **does not** run that branching graph through CMSIS-NN and does **not** establish a novel memory-saving improvement; both schedules may use equal memory. The scheduling implementation is an exhaustive small-graph research baseline, not a scalable heuristic.

Timing is noisy and batch-mean P95 is not individual inference P95. Run `bash run.sh` repeatedly under similar system conditions to gather evidence. Results are not guaranteed to reproduce the numerical timings in the thesis.

If the repository is elsewhere:

```bash
CMSIS_NN_DIR=/path/to/CMSIS-NN bash run.sh
```
