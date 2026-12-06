#!/bin/bash
set -euo pipefail
cd "${INTEGER_LLM_DIR:-$HOME/integer-llm-v1}"
[ -x venv/bin/python ] && [ -f model.bin ] && [ -f app.py ] && [ -f data/train.bin ] || { echo 'Existing trained Integer LLM V1 required'; exit 1; }
venv/bin/python - <<'PY'
from pathlib import Path
import shutil
p=Path('app.py')
s=p.read_text(encoding='utf-8')
if 'def replay_train(' in s:
    print('Replay update already installed')
    raise SystemExit(0)
assert 'def main():' in s and 'def teacher(args):' in s
code=r'''
def teacher_pairs():
    path=Path('data/corrections.jsonl')
    if not path.exists(): return []
    latest={}
    for line in path.read_text(encoding='utf-8').splitlines():
        if line.strip():
            r=json.loads(line)
            q=r['question'].strip()
            a=r['answer'].strip()
            if q and a: latest[q.casefold()]=(q,a)
    return list(latest.values())

def generate_answer(q,top=1,max_tokens=160):
    vocab=json.loads(Path('vocab.json').read_text(encoding='utf-8'))
    mp={c:i+5 for i,c in enumerate(vocab)}
    ids=[BOS]+[mp.get(c,UNK) for c in q]+[SEP]
    out=call('generate','model.bin',max_tokens,top,len(vocab)+5,secrets.randbits(64) or 1,input=' '.join(map(str,ids)),text=True,capture_output=True).stdout
    return ''.join(vocab[int(i)-5] for i in out.split() if 5<=int(i)<len(vocab)+5)

def replay_train(steps,lr=64,teacher_percent=50):
    if steps<1 or lr<1 or not 0<=teacher_percent<=100: raise ValueError('Invalid training settings')
    pairs=teacher_pairs()
    vocab=json.loads(Path('vocab.json').read_text(encoding='utf-8'))
    if pairs: write_bin('data/replay_teacher.bin',pairs,vocab)
    left=steps
    carry=0
    while left:
        n=min(left,4096)
        total=n*teacher_percent+carry if pairs else 0
        t,carry=divmod(total,100)
        if n-t: train(n-t,lr)
        if t: train(t,lr,'data/replay_teacher.bin')
        left-=n

def verify_teacher():
    pairs=teacher_pairs()
    hits=0
    for q,a in pairs:
        actual=generate_answer(q,1,min(513,len(a)+1))
        ok=actual==a
        hits+=ok
        print('User:',q,'\nExpected:',a,'\nActual:',actual,'\nExact:',ok,flush=True)
    print('Exact matches:',hits,'/',len(pairs),flush=True)
    return bool(pairs) and hits==len(pairs)

def fit_teacher(steps,lr=32):
    pairs=teacher_pairs()
    if not pairs: raise ValueError('No teacher examples yet')
    if steps<1 or lr<1: raise ValueError('Invalid training settings')
    vocab=json.loads(Path('vocab.json').read_text(encoding='utf-8'))
    missing=set(''.join(q+a for q,a in pairs))-set(vocab)
    if missing: raise ValueError('Unknown characters in teacher data: '+repr(sorted(missing)))
    write_bin('data/replay_teacher.bin',pairs,vocab)
    left=steps
    while left:
        n=min(left,4096)
        train(n,lr,'data/replay_teacher.bin')
        left-=n
        if verify_teacher(): break

'''
s=s.replace('def main():',code+'\ndef main():',1)
s=s.replace("a.add_argument('--lr-divisor',type=int,default=64)","a.add_argument('--lr-divisor',type=int,default=64);a.add_argument('--teacher-percent',type=int,default=50)",1)
s=s.replace("    a=sub.add_parser('eval');","    a=sub.add_parser('fit-teacher');a.add_argument('--steps',type=int,default=100000);a.add_argument('--lr-divisor',type=int,default=32)\n    sub.add_parser('check-teacher')\n    a=sub.add_parser('eval');",1)
s=s.replace("a.add_argument('--correction-steps',type=int,default=128)","a.add_argument('--correction-steps',type=int,default=128);a.add_argument('--teacher-percent',type=int,default=50)",1)
s=s.replace("elif a.mode=='train':train(a.steps,a.lr_divisor)","elif a.mode=='train':replay_train(a.steps,a.lr_divisor,a.teacher_percent)\n    elif a.mode=='fit-teacher':fit_teacher(a.steps,a.lr_divisor)\n    elif a.mode=='check-teacher':verify_teacher()",1)
s=s.replace("if args.online:train(args.online,128)","if args.online:replay_train(args.online,64,args.teacher_percent)",1)
s=s.replace("train(args.correction_steps,128,'data/corrections.bin');train(args.correction_steps,128)","replay_train(args.correction_steps*2,64,args.teacher_percent)",1)
s=s.replace("train(args.steps,128,'data/teacher.bin')","train(args.steps,32,'data/teacher.bin')",1)
s=s.replace("train(max(1,args.steps//2),128,'data/corrections.bin')","replay_train(max(1,args.steps//2),64,50)\n        print('Current prediction:',generate_answer(q,1,min(513,len(a)+1)))",1)
compile(s,str(p),'exec')
shutil.copy2(p,'app.py.pre-replay.bak')
shutil.copy2('model.bin','model.pre-replay.bin')
tmp=p.with_suffix('.tmp')
tmp.write_text(s,encoding='utf-8')
tmp.replace(p)
print('Installed. Existing checkpoint and vocabulary retained.')
PY
./start.sh fit-teacher --help
./start.sh check-teacher
