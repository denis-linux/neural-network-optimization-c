#!/usr/bin/env python3
"""Exploratory paired block P95. Units are processes, NOT samples or blocks."""
import csv, pathlib, statistics, sys, random
from collections import defaultdict
p = pathlib.Path(sys.argv[1])
records=[]
for m in csv.DictReader((p/'manifest.csv').open()):
    if m['status']!='ok': continue
    rows=list(csv.DictReader((p/m['summary_csv']).open()))
    pairs=defaultdict(lambda: {0:[],1:[]})
    for r in rows:
        pairs[int(r['pair'])][0 if r['mode']=='first_fit' else 1].append(float(r['p95_us']))
    diffs=[]
    for ix,d in pairs.items():
        if len(d[0])!=2 or len(d[1])!=2: raise ValueError(f'incomplete ABBA: {m} pair {ix}')
        a=statistics.mean(d[0]);b=statistics.mean(d[1]);diffs.append(100*(b/a-1))
    records.append({**m,'process_median_effect_pct':statistics.median(diffs),'pairs_observed':len(diffs),'arena_bytes':next(float(r['arena_bytes']) for r in rows if r['mode']!='first_fit'),'baseline_arena_bytes':float(rows[0]['baseline_arena_bytes'])})
if not records: sys.exit('No valid plans found')
with (p/'process_effects.csv').open('w',newline='') as f:
    writer=csv.DictWriter(f,fieldnames=list(records[0]));writer.writeheader();writer.writerows(records)
groups=defaultdict(list)
for r in records:
    key=tuple(r[k] for k in ('topology','depth','width','seed','mode','node','shift','base_shift'))
    groups[key].append(r)
with (p/'exploratory_summary.csv').open('w',newline='') as f:
    fieldnames=['topology','depth','width','seed','mode','node','shift','base_shift','processes','median_process_effect_pct','min_process_effect_pct','max_process_effect_pct','additional_arena_pct','ci95_lo_pct','ci95_hi_pct']
    writer=csv.DictWriter(f,fieldnames=fieldnames);writer.writeheader()
    for key,items in sorted(groups.items()):
        xs=[float(x['process_median_effect_pct']) for x in items]
        additional=100*(items[0]['arena_bytes']/items[0]['baseline_arena_bytes']-1)
        rng=random.Random(17031)
        if len(xs)>=5:
            boots=sorted(statistics.median(rng.choices(xs,k=len(xs))) for _ in range(2000))
            ci_lo,ci_hi=boots[49],boots[1949]
        else:ci_lo,ci_hi='',''
        writer.writerow(dict(zip(fieldnames[:8],key),processes=len(xs),median_process_effect_pct=statistics.median(xs),min_process_effect_pct=min(xs),max_process_effect_pct=max(xs),additional_arena_pct=additional,ci95_lo_pct=ci_lo,ci95_hi_pct=ci_hi))
print(f'Analysed {len(records)} independent process runs; {len(groups)} plan/base-shift configurations')
print('CI = exploratory cluster bootstrap of process medians (only n>=5); not adjusted for multiple comparisons.')
print('Block-level P95 is not pooled-series P95. Screening findings require separate confirmation.')
