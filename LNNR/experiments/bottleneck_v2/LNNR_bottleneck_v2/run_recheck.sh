#!/usr/bin/env bash
# Этот скрипт собирает проект, запускает тесты и сохраняет результаты.
set -Eeuo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CMSIS="${CMSIS_NN_DIR:-$ROOT/../CMSIS-NN}"
if [[ ! -f "$CMSIS/CMakeLists.txt" ]]; then
  echo "Не найдена папка CMSIS-NN: $CMSIS" >&2
  echo "Положи LNNR_recheck_ru рядом с CMSIS-NN." >&2
  exit 2
fi
mkdir -p "$ROOT/results"
LOG="$ROOT/results/recheck_log.txt"
exec > >(tee "$LOG") 2>&1
printf '\n=== Проверка LNNR на CMSIS-NN ===\n'
cmake -S "$ROOT" -B "$ROOT/build" -DCMAKE_BUILD_TYPE=Release -DCMSIS_NN_DIR="$CMSIS"
cmake --build "$ROOT/build" --parallel
ctest --test-dir "$ROOT/build" --output-on-failure
printf '\n=== Повторение исходного эксперимента A/B/C ===\n'
"$ROOT/build/lnnr_bench"
printf '\n=== Разные размеры сети A/B/C ===\n'
"$ROOT/build/lnnr_tradeoff" "$ROOT/results/tradeoff.csv"
printf '\n=== Диагностика размещения памяти A/B/C/D ===\n'
"$ROOT/build/lnnr_diagnostic" "$ROOT/results/diagnostic.csv"
printf '\n=== Готово. Результаты: results/recheck_log.txt, tradeoff.csv, diagnostic.csv ===\n'
