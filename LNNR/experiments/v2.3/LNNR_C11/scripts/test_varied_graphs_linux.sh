#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
make lnnr_sensitivity >/dev/null
run=0;valid=0;invalid=0
for topology in chain fork random;do
 for depth in 4 7 12 20;do
  for width in 16 32 64 128;do
   for seed in 11 29 47;do
    for node in 1 $((depth/2)) "$depth";do
     for shift in 0 16 64 128 256 512 1024;do
      ((run+=1))
      err=$(mktemp)
      if ./lnnr_sensitivity --topology "$topology" --depth "$depth" --width "$width" --seed "$seed" --node "$node" --shift "$shift" --mode move --budget 2 --pairs 1 --calls 10 --warmup 1 > /dev/null 2>"$err";then
       ((valid+=1))
      else
       status=$?
       if [[ "$status" == 4 || "$status" == 5 ]];then ((invalid+=1));else cat "$err" >&2; rm "$err"; exit "$status";fi
      fi
      rm "$err"
     done
    done
   done
  done
 done
done
echo "PASS varied topology tests: attempted=$run correct_executed=$valid rejected_invalid_or_overbudget=$invalid"
