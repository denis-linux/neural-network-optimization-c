#!/usr/bin/env python3
"""Compare retrieval against exact-token baseline on same fixed manually labeled mini set."""
from pathlib import Path
import subprocess
root=Path(__file__).resolve().parents[1]
rows=[l.split('\t') for l in (root/'tests/qa.tsv').read_text().splitlines() if l and not l.startswith('#')]
print('method,total,correct,wrong_answer,refused_when_answer_exists,correct_refusals')
for name,flag in [('baseline',['--baseline']),('smart',[])]:
    correct=wrong=miss=refuse=0
    for question,want in rows:
        proc=subprocess.run([str(root/'mini_search'),*flag,'--ask',question],cwd=root,capture_output=True,text=True)
        assert proc.returncode==0,(proc.stderr,question)
        got=proc.stdout.split('[источник: ',1)[-1].split(';',1)[0].strip() if '[источник:' in proc.stdout else '-'
        if got==want:
            if want=='-':refuse+=1
            else:correct+=1
        elif got=='-':miss+=1
        else:wrong+=1
    print(f'{name},{len(rows)},{correct+refuse},{wrong},{miss},{refuse}')
