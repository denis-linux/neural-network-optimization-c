#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CMSIS_NN_DIR="${CMSIS_NN_DIR:-$ROOT/../CMSIS-NN}"
mkdir -p "$ROOT/results"
cmake -S "$ROOT" -B "$ROOT/build" -DCMAKE_BUILD_TYPE=Release -DCMSIS_NN_DIR="$CMSIS_NN_DIR"
cmake --build "$ROOT/build" --parallel
ctest --test-dir "$ROOT/build" --output-on-failure
"$ROOT/build/lnnr_tradeoff" "$ROOT/results/tradeoff.csv" | tee "$ROOT/results/tradeoff.txt"
echo "Results: $ROOT/results/tradeoff.csv"
