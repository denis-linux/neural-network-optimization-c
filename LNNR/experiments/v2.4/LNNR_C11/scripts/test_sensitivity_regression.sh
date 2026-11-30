#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
make lnnr_sensitivity >/dev/null
for d in 6 12 20;do
 for seed in 17 23 101;do
  result=$(./lnnr_sensitivity --topology fork --depth "$d" --width 32 --seed "$seed" --check-only 1)
  [[ "$result" == *"GRAPH_OK"* && "$result" == *"reachable_nodes=$d"* ]] || exit 1
  if ((d==6));then [[ "$result" == *'add_nodes=1'* ]] || exit 1;fi
  if ((d==12));then [[ "$result" == *'add_nodes=2'* ]] || exit 1;fi
  ./lnnr_sensitivity --topology random --depth "$d" --width 64 --seed "$seed" --check-only 1 >/dev/null
 done
done
TMP=$(mktemp -d);trap 'rm -rf "$TMP"' EXIT
./lnnr_sensitivity --topology chain --depth 6 --width 32 --input 32 --mode same --pairs 1 --calls 12 --samples "$TMP/same.csv" > "$TMP/same_summary.csv"
./lnnr_sensitivity --topology chain --depth 6 --width 32 --input 32 --mode move --node 1 --shift 0 --pairs 1 --calls 12 > "$TMP/noop.csv"
./lnnr_sensitivity --topology chain --depth 6 --width 32 --input 32 --mode move --node 1 --shift 256 --budget 4 --pairs 1 --calls 12 > "$TMP/moved.csv"
[[ $(wc -l < "$TMP/same.csv") == 49 ]]  # 4 blocks * 12 calls + header
[[ $(awk -F, 'NR==2 {print $(NF-1)}' "$TMP/noop.csv") == same_plan ]]
[[ $(awk -F, 'NR==2 {print $(NF-1)}' "$TMP/moved.csv") == changed_plan ]]
python3 - "$TMP" <<'PY'
import csv,sys,pathlib
p=pathlib.Path(sys.argv[1]);rows=list(csv.DictReader((p/'same_summary.csv').open()))
assert len(rows)==4
assert [r['mode'] for r in rows]==['first_fit','same','same','first_fit']
assert all(r['plan_class']=='same_plan' for r in rows)
assert all(len(r['plan_offsets'].split(';'))==6 for r in rows if r['mode']!='first_fit')
PY
echo 'PASS: fork output reachability, A/A and no-op controls, changed plan, deferred raw CSV'
