#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p results/cross_platform
OUT="results/cross_platform/$(uname -s)_$(uname -m)_$(date +%Y%m%d_%H%M%S)"
mkdir -p "$OUT"
uname -a > "$OUT/system.txt"
( cc --version || true ) >> "$OUT/system.txt" 2>&1
( sysctl -n machdep.cpu.brand_string || grep -m1 'model name' /proc/cpuinfo || true ) >> "$OUT/system.txt" 2>&1
make clean
make CC=cc CFLAGS="-std=c11 -O2 -Wall -Wextra -Wpedantic -Iinclude -pthread" > "$OUT/build.txt" 2>&1
./lnnr test > "$OUT/test.txt" 2>&1
./lnnr_validate > "$OUT/validation.txt" 2>&1
./lnnr bench 1 0.25 5 > "$OUT/bench.csv"
./lnnr budget 0.15 3 > "$OUT/budget.csv"
echo "ГОТОВО: $OUT"
echo "Пришлите архив каталога $OUT для внесения измерений macOS в ВКР."
