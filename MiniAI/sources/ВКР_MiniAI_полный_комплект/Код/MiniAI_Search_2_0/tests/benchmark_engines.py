#!/usr/bin/env python3
"""Short reproducible end-to-end (question parsing + lookup) comparison.
Does NOT include index construction or file I/O; separately disclose these costs.
"""
from pathlib import Path
import json
import re
import statistics
import subprocess
import tempfile
import time

root = Path(__file__).resolve().parents[1]
binpath = root / 'mini_search'
source = (root/'data'/'knowledge.tsv').read_text(encoding='utf-8')
price = next(x for x in source.splitlines() if x.startswith('plan_price\t'))
_, terms, response = price.split('\t')
rows = [x for x in source.splitlines() if x and not x.startswith('#')]


def bench(data, questions, repeats=400):
    with tempfile.TemporaryDirectory() as temp:
        d = Path(temp)/'data.tsv'; d.write_text('\n'.join(data)+'\n',encoding='utf-8')
        q = Path(temp)/'questions.txt'; q.write_text('\n'.join(questions)+'\n',encoding='utf-8')
        samples={}
        for engine in ('full','stop'):
            times=[]; stats=[]
            for _ in range(3):
                p=subprocess.run([str(binpath),'--data',str(d),'--engine',engine,
                    '--benchmark',str(q),str(repeats)],cwd=root,text=True,capture_output=True,check=True)
                matched=re.search(r'us_per_query=([0-9.]+)',p.stdout)
                vals=re.search(r'candidates=(\d+) verified=(\d+) early=(\d+)',p.stdout)
                assert matched and vals, p.stdout
                times.append(float(matched.group(1)))
                stats.append(tuple(map(int,vals.groups())))
            samples[engine]={'median_us_per_question':round(statistics.median(times),4),
                             'samples_us':times, 'stats_last':dict(zip(['candidates','verified','early'],stats[-1]))}
        return samples

cases={
 'base_small':(rows,['сколько стоит мой тариф','сколько интернета у меня','как сменить тариф']),
 'repeated_same_answer':(rows+[f'copy{i}\t{terms}\t{response}' for i in range(350)],['тариф цена','сколько стоит тариф']),
 'conflicting_answer':(rows+[f'copy{i}\t{terms}\t{response}' for i in range(349)]+[f'other\t{terms}\tТариф «Комфорт» стоит 450 рублей в год.'],['тариф цена','сколько стоит тариф']),
}
result={name:bench(*args) for name,args in cases.items()}
result['disclaimer']='3 pilot process repeats; in-memory queries, index built once; not Android or energy measurements; no significance testing.'
p = root/'results'/'ANSWER_STOP_BENCHMARK.json'
p.parent.mkdir(parents=True,exist_ok=True)
p.write_text(json.dumps(result,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
print(json.dumps(result,ensure_ascii=False,indent=2))
