#!/usr/bin/env bash
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CMSIS="${CMSIS_NN_DIR:-$ROOT/../CMSIS-NN}"
BUILD="$ROOT/build"
if [[ ! -f "$CMSIS/CMakeLists.txt" ]]; then
  echo "ERROR: CMSIS-NN not found at $CMSIS" >&2
  echo "Place this folder beside CMSIS-NN, or export CMSIS_NN_DIR=/absolute/path/to/CMSIS-NN" >&2
  exit 2
fi
if ! command -v cmake >/dev/null; then echo 'ERROR: install cmake' >&2; exit 2; fi
mkdir -p "$ROOT/results"
LOG="$ROOT/results/latest.txt"
exec > >(tee "$LOG") 2>&1
printf '\n===== LNNR Chapter 3 reproducible experiments =====\n'
printf 'Date: %s\nCMSIS-NN: %s\n' "$(date)" "$CMSIS"
cmake -S "$ROOT" -B "$BUILD" -DCMAKE_BUILD_TYPE=Release -DCMSIS_NN_DIR="$CMSIS"
cmake --build "$BUILD" --parallel
printf '\n===== UNIT TESTS (planner, graph, scheduling) =====\n'
ctest --test-dir "$BUILD" --output-on-failure
printf '\n===== CHAPTER 3: CMSIS-NN REAL INFERENCE A / B / C =====\n'
"$BUILD/lnnr_bench"
printf '\n===== CHAPTER 3: GRAPH SCHEDULE RESEARCH (CPU reference) =====\n'
"$BUILD/lnnr_schedule_demo"
printf '\n===== FINISHED =====\nLog: %s\n' "$LOG"
