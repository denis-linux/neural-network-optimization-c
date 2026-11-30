#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
make lnnr_sensitivity lnnr_placement_test >/dev/null
./lnnr_placement_test > /dev/null
OUT="${1:-results/sensitivity_$(date -u +%Y%m%d_%H%M%S)}"
CPU="${CPU:-$(taskset -pc $$ 2>/dev/null | sed -E 's/.*: ([0-9]+).*/\1/' | grep -oE '^[0-9]+' || true)}"
PAIRS="${PAIRS:-6}"; CALLS="${CALLS:-200}"; PROCESSES="${PROCESSES:-3}"
BUDGET="${BUDGET:-0.25}"; DEPTHS="${DEPTHS:-6 12}"; WIDTHS="${WIDTHS:-32 128}"
TOPOLOGIES="${TOPOLOGIES:-chain fork random}"; SHIFTS="${SHIFTS:-0 16 32 64 128 256 384 512 768 1024}"
BASE_SHIFTS="${BASE_SHIFTS:-0 64}"; SEEDS="${SEEDS:-17 23}"
mkdir -p "$OUT"; OUT=$(realpath "$OUT")
command -v taskset >/dev/null || { echo "taskset is required" >&2; exit 2; }
[[ "$CPU" =~ ^[0-9]+$ ]] || { echo "Provide CPU=<allowed single CPU>" >&2; exit 2; }
# Verify affinity before the experiment, never silently run unpinned.
taskset -c "$CPU" true || { echo "CPU $CPU not in allowed affinity" >&2; exit 2; }
{
 echo "timestamp=$(date -u -Is)"; uname -a
 echo "compiler=$(cc --version | head -1)"
 echo "flags=-std=c11 -O2 -Wall -Wextra -Wpedantic -Iinclude -pthread"
 echo "cpu=$CPU"; echo "affinity_before=$(taskset -pc $$ 2>&1)"
 echo "governor=$(cat /sys/devices/system/cpu/cpu${CPU}/cpufreq/scaling_governor 2>/dev/null || echo unavailable)"
 echo "cpu_quota=$(cat /sys/fs/cgroup/cpu.max 2>/dev/null || echo unavailable)"
 echo "cpuset=$(cat /sys/fs/cgroup/cpuset.cpus.effective 2>/dev/null || echo unavailable)"
 echo "model=$(grep -m 1 'model name' /proc/cpuinfo || true)"
 echo "pairs=$PAIRS calls=$CALLS processes=$PROCESSES budget=$BUDGET"
 echo "depths=$DEPTHS widths=$WIDTHS topologies=$TOPOLOGIES shifts=$SHIFTS base_shifts=$BASE_SHIFTS seeds=$SEEDS"
 echo "raw_csv_writes=after_timed_block"
} > "$OUT/environment.txt"
echo 'topology,depth,width,seed,mode,node,shift,base_shift,process,status,plan_class,plan_offsets,summary_csv,raw_csv' > "$OUT/manifest.csv"
# A/A always runs; no screening on measured latency. Screening only plan validity/budget.
run_one(){
 local topology=$1 depth=$2 width=$3 seed=$4 mode=$5 node=$6 shift=$7 base_shift=$8 process=$9
 local id="${topology}_d${depth}_w${width}_s${seed}_${mode}_n${node}_o${shift}_b${base_shift}_p${process}"
 local summary="$OUT/${id}.csv" raw="$OUT/${id}_raw.csv" err="$OUT/${id}.err"
 local ret=0
 taskset -c "$CPU" ./lnnr_sensitivity --topology "$topology" --depth "$depth" --width "$width" --input "$width" --seed "$seed" --branch-every 4 --mode "$mode" --node "$node" --shift "$shift" --budget "$BUDGET" --pairs "$PAIRS" --calls "$CALLS" --warmup 100 --base-shift "$base_shift" --samples "$raw" > "$summary" 2> "$err" || ret=$?
 local status='ok'; local plan_class='';local plan_offsets=''
 if ((ret==4));then status='invalid_plan';elif ((ret==5));then status='over_budget';elif ((ret!=0));then status="error_${ret}";fi
 if [[ "$status" == ok ]];then
  plan_class=$(awk -F, 'NR==2{print $(NF-1)}' "$summary")
  plan_offsets=$(awk -F, 'NR==3{print $NF}' "$summary")
  if [[ "$plan_class" != same_plan && "$plan_class" != changed_plan ]];then echo "Missing plan classification: $id" >&2;exit 3;fi
 fi
 if [[ "$status" != ok ]];then rm -f "$summary" "$raw"; summary='';raw='';fi
 printf '%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s\n' "$topology" "$depth" "$width" "$seed" "$mode" "$node" "$shift" "$base_shift" "$process" "$status" "$plan_class" "$plan_offsets" "${summary##*/}" "${raw##*/}" >> "$OUT/manifest.csv"
 if [[ "$status" == error_* ]];then echo "Fatal error: $id ($status)" >&2;exit 3;fi
}
for topology in $TOPOLOGIES;do
 for depth in $DEPTHS;do
  for width in $WIDTHS;do
   for seed in $SEEDS;do
   for base_shift in $BASE_SHIFTS;do
    for ((process=1;process<=PROCESSES;process++));do
     run_one "$topology" "$depth" "$width" "$seed" same 1 0 "$base_shift" "$process"
    done
    for node in 1 $((depth/2)) "$depth";do
     for shift in $SHIFTS;do
      for ((process=1;process<=PROCESSES;process++));do
       run_one "$topology" "$depth" "$width" "$seed" move "$node" "$shift" "$base_shift" "$process"
      done
     done
    done
   done
   done
  done
 done
done
python3 scripts/analyze_sensitivity.py "$OUT"
echo "Output: $OUT"
echo 'No significance claimed; process is the replication unit.'
