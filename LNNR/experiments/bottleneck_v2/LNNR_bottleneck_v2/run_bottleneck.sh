#!/usr/bin/env bash
# Собираем проект и сохраняем диагностический отчёт.
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CMSIS="${CMSIS_NN_DIR:-$ROOT/../CMSIS-NN}"
if [[ ! -f "$CMSIS/CMakeLists.txt" ]]; then
  echo "Не найдена CMSIS-NN. Помести папку проекта рядом с CMSIS-NN." >&2
  exit 2
fi
mkdir -p "$ROOT/results"
cmake -S "$ROOT" -B "$ROOT/build" -DCMAKE_BUILD_TYPE=Release -DCMSIS_NN_DIR="$CMSIS"
cmake --build "$ROOT/build" --parallel
ctest --test-dir "$ROOT/build" --output-on-failure
"$ROOT/build/lnnr_bottleneck" "$ROOT/results/bottleneck.csv" 2>&1 | tee "$ROOT/results/bottleneck_log.txt"
