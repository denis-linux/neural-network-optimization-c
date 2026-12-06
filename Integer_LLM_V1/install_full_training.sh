#!/bin/bash
set -euo pipefail
cd "${INTEGER_LLM_DIR:-$HOME/integer-llm-v1}"
[ -f model.bin ] && [ -f app.py ] && [ -x venv/bin/python ] || { echo 'Existing Integer LLM required'; exit 1; }
grep -q 'def semantic_play(args):' app.py || { echo 'V1.3 required'; exit 1; }
if [ ! -x semantic14.sh ]; then
  curl -fL --http1.1 --retry 5 https://raw.githubusercontent.com/denis-linux/neural-network-optimization-c/9e272ed09a84fc7655e828e18da591c01c444241/Integer_LLM_V1/install_semantic_v14.sh -o /tmp/install_semantic_v14.sh
  bash /tmp/install_semantic_v14.sh
elif [ ! -s data/semantic_v14/matcher.bin ]; then
  ./semantic14.sh prepare --limit 20000
  ./semantic14.sh train --epochs 8
  ./semantic14.sh eval
fi
venv/bin/python -m pip install 'datasets==3.6.0'
cat > dialogue15.py <<'PY'
import argparse, hashlib, itertools, json, random, shutil, subprocess
from pathlib import Path
import app
from datasets import load_dataset
ROOT=Path('data/dialogue_v15')
ROOT.mkdir(parents=True,exist_ok=True)
def extract(r):
    for q,a in [('instruction_ru','output_ru'),('instruction','output'),('question','answer'),('input','output'),('prompt','response'),('user','assistant')]:
        if isinstance(r.get(q),str) and isinstance(r.get(a),str):
            x=r[q]
            if q=='instruction' and isinstance(r.get('input'),str) and r['input'].strip():x+=' '+r['input']
            yield x,r[a]
            return
    for key in ('messages','conversations'):
        turns=r.get(key)
        if isinstance(turns,list):
            last=None
            for t in turns:
                if not isinstance(t,dict):continue
                role=t.get('role',t.get('from'))
                text=t.get('content',t.get('value'))
                if role in ('user','human'):last=text
                elif role in ('assistant','gpt') and isinstance(last,str) and isinstance(text,str):
                    yield last,text
                    last=None
            return
def prepare(limit):
    vocab=json.loads(Path('vocab.json').read_text(encoding='utf-8'))
    allowed=set(vocab)
    known={q.casefold() for q,a in app.teacher_pairs()}
    rows={}
    for name in ('LLiserginov/russian-instructions-10k','IlyaGusev/ru_turbo_alpaca_evol_instruct','ru-dataset/ru-dataset-small','GlayAI/Tiny-Russian-Dialogs','SiberiaSoft/SiberianPersonaChat'):
        accepted=0
        try:
            ds=load_dataset(name,split='train',streaming=True)
            for r in itertools.islice(ds,limit*10):
                for q,a in extract(r):
                    q,a=app.clean(q),app.clean(a)
                    if not q or not a or len(q)>256 or len(a)>160 or q.casefold() in known or not set(q+a)<=allowed:continue
                    k=q.casefold()
                    if k not in rows:
                        rows[k]=(q,a);accepted+=1
                if accepted>=limit:break
            print(name,'accepted',accepted,flush=True)
        except Exception as e:print(name,'FAILED',str(e)[:400],flush=True)
    if len(rows)<20:raise RuntimeError('Insufficient new supervised pairs. No training started.')
    train=[];test=[]
    for k,p in rows.items():
        (test if int.from_bytes(hashlib.sha256(k.encode()).digest()[:4],'little')%10==0 else train).append(p)
    if not train or not test:raise RuntimeError('Empty split')
    for split,pairs in [('train',train),('test',test)]:
        app.write_bin(ROOT/(split+'.bin'),pairs,vocab)
        (ROOT/(split+'.jsonl')).write_text(''.join(json.dumps({'question':q,'answer':a},ensure_ascii=False)+'\n' for q,a in pairs),encoding='utf-8')
        print(split,len(pairs),flush=True)
def train(steps):
    if steps<1:raise ValueError('positive steps required')
    if not (ROOT/'train.bin').exists():raise RuntimeError('prepare first')
    vocab=json.loads(Path('vocab.json').read_text(encoding='utf-8'))
    pairs=app.teacher_pairs()
    # Protect the existing successful checkpoint; train a separate candidate.
    candidate=ROOT/'candidate.bin'
    if not candidate.exists():shutil.copy2('model.bin',candidate)
    if pairs:app.write_bin(ROOT/'teacher.bin',pairs,vocab)
    left=steps
    while left:
        n=min(left,256)
        t=n//2 if pairs else 0
        old=(n-t)//4
        for count,ds in [(old,'data/train.bin'),(n-t-old,ROOT/'train.bin'),(t,ROOT/'teacher.bin')]:
            if count:app.call('train',candidate,ds,count,64 if ds!=ROOT/'teacher.bin' else 32)
        left-=n
    print('Candidate saved:',candidate,flush=True)
    app.call('eval',candidate,ROOT/'test.bin',2000,64)
def main():
    p=argparse.ArgumentParser()
    p.add_argument('mode',choices=['prepare','train','eval','play'])
    p.add_argument('--limit',type=int,default=3000)
    p.add_argument('--steps',type=int,default=100000)
    a=p.parse_args()
    if a.mode=='prepare':prepare(a.limit)
    elif a.mode=='train':train(a.steps)
    elif a.mode=='eval':app.call('eval',ROOT/'candidate.bin',ROOT/'test.bin',2000,64)
    else:
        import os, sys
        if not (ROOT/'candidate.bin').exists():raise RuntimeError('train first')
        # Redirect all model access, including temporary semantic adaptations, to a separate working directory.
        work=ROOT/'runtime'
        work.mkdir(exist_ok=True)
        for name in ('app.py','semantic_data.py','semantic14_play.py','core','semantic_learn','semantic_match','vocab.json'):
            src=Path(name).resolve();dst=work/name
            if not dst.exists():dst.symlink_to(src)
        if not (work/'data').exists():(work/'data').symlink_to(Path('data').resolve(),target_is_directory=True)
        if not (work/'model.bin').exists():shutil.copy2(ROOT/'candidate.bin',work/'model.bin')
        # app resolves __file__ to source directory, so copy Python modules instead of symlinking.
        for name in ('app.py','semantic_data.py','semantic14_play.py'):
            dst=work/name
            if dst.is_symlink():dst.unlink()
            shutil.copy2(name,dst)
        subprocess.run([sys.executable,str((work/'semantic14_play.py').resolve()),'semantic'],check=True)
if __name__=='__main__':main()
PY
cat > dialogue15.sh <<'SH'
#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
exec venv/bin/python dialogue15.py "$@"
SH
chmod +x dialogue15.sh
venv/bin/python -m py_compile dialogue15.py
./dialogue15.sh prepare --limit 3000
./dialogue15.sh train --steps 100000
echo 'Training complete. Launch: ~/integer-llm-v1/dialogue15.sh play'
./dialogue15.sh play
