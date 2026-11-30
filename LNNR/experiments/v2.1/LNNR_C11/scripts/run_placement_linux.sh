#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
make lnnr_placement_test lnnr_placement_bench
./lnnr_placement_test
out="${1:-results/placement_$(date -u +%Y%m%d_%H%M%S)}"
mkdir -p "$out"
{
 echo "timestamp_utc=$(date -u -Is)"
 uname -a
 cc --version | head -1
 echo "CFLAGS=-std=c11 -O2 -Wall -Wextra -Wpedantic"
 echo "taskset=$(command -v taskset || echo unavailable)"
 echo "cpu_affinity=$(taskset -pc $$ 2>/dev/null || echo unavailable)"
 echo "governor=$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null || echo unavailable)"
 grep -m 1 'model name' /proc/cpuinfo || true
} > "$out/environment.txt"
# Each external invocation is a separate process. Repetitions within each
# process are paired ABBA/BAAB and are not independent process repetitions.
for graph in mlp branch; do
 for variant in independent relocate; do
  for process in 1 2 3 4 5; do
   ./lnnr_placement_bench "$graph" "$variant" 1 0 20 300 > "$out/${graph}_${variant}_process${process}.csv"
  done
 done
done
echo "Results saved in $out"
echo "These short runs are a protocol smoke test; do not claim statistical significance."
