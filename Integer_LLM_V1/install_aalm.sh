#!/bin/bash
set -euo pipefail
cd "${INTEGER_LLM_DIR:-$HOME/integer-llm-v1}"
[ -x venv/bin/python ] && [ -x core ] && [ -f model.bin ] && [ -f vocab.json ] && [ -f app.py ] || { echo 'Existing Integer LLM V1 installation required'; exit 1; }
grep -q 'def semantic_play(args):' app.py || { echo 'V1.3 semantic mode required'; exit 1; }
mkdir -p aalm data/aalm
cat > aalm/hdc.c <<'C'
/* Independent C11 binary VSA implementation, using XOR binding,
 * position permutation and majority bundling (BSC).
 * Algorithmic reference: TorchHD, JMLR 24 (2023), 23-0300.
 */
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#define W 16
#define D (W*64)
static uint64_t mix(uint64_t x){
 x+=UINT64_C(0x9e3779b97f4a7c15);
 x=(x^(x>>30))*UINT64_C(0xbf58476d1ce4e5b9);
 x=(x^(x>>27))*UINT64_C(0x94d049bb133111eb);
 return x^(x>>31);
}
static uint64_t symbol(unsigned c,int w){return mix(((uint64_t)c<<32)|(unsigned)w);}
static uint64_t perm(unsigned c,int w,int pos){
 /* rotate the full 1024-bit vector by pos*13 bits */
 int shift=pos*13;
 unsigned i=(unsigned)(w+W-shift/64)%W;
 unsigned k=shift%64;
 uint64_t x=symbol(c,i);
 return k?(x<<k)|(symbol(c,(i+W-1)%W)>>(64-k)):x;
}
static void encode(const unsigned *s,int n,uint64_t *out){
 int sums[D]={0};
 for(int g=1;g<=3;g++){
  if(g>n)break;
  for(int i=0;i+g<=n;i++){
   for(int w=0;w<W;w++){
    uint64_t x=0;
    for(int p=0;p<g;p++)x^=perm(s[i+p],w,p);
    for(int b=0;b<64;b++)sums[64*w+b]+=((x>>b)&1)?1:-1;
   }
  }
 }
 for(int w=0;w<W;w++){
  out[w]=0;
  for(int b=0;b<64;b++){
   int v=sums[64*w+b];
   if(v>0 || (!v && ((mix(w)>>b)&1)))out[w]|=UINT64_C(1)<<b;
  }
 }
}
static unsigned pop(uint64_t x){unsigned n=0;while(x){x&=x-1;n++;}return n;}
static unsigned dist(const uint64_t*a,const uint64_t*b,int w){unsigned d=0;for(int i=0;i<w;i++)d+=pop(a[i]^b[i]);return d;}
int main(int argc,char**argv){
 if(argc==2&&!strcmp(argv[1],"encode")){
  int n;unsigned s[1024];uint64_t out[W];
  if(scanf("%d",&n)!=1||n<1||n>1024)return 1;
  for(int i=0;i<n;i++)if(scanf("%u",&s[i])!=1)return 1;
  encode(s,n,out);
  for(int i=0;i<W;i++)printf("%016llx%s",(unsigned long long)out[i],i==W-1?"\n":" ");
  return 0;
 }
 /* Batch compare: each candidate has a 1024-bit nested signature.
    Measure actual word comparisons. The early mode uses a lower
    bound on full Hamming distance; it never prunes a possible tie. */
 if(argc==2&&(!strcmp(argv[1],"rank")||!strcmp(argv[1],"full"))){
  int n;uint64_t q[W],*a;unsigned long long x;
  if(scanf("%d",&n)!=1||n<1||n>1000000)return 1;
  for(int w=0;w<W;w++){if(scanf("%llx",&x)!=1)return 1;q[w]=(uint64_t)x;}
  a=malloc((size_t)n*W*sizeof *a);if(!a)return 2;
  for(int i=0;i<n;i++)for(int w=0;w<W;w++){if(scanf("%llx",&x)!=1){free(a);return 1;}a[i*W+w]=(uint64_t)x;}
  unsigned best=D+1,second=D+1;int bi=-1;
  unsigned long long ops=0;
  for(int i=0;i<n;i++){
   unsigned d=0;int w=0;
   for(;w<W;w++){d+=pop(q[w]^a[i*W+w]);ops++;
    if(strcmp(argv[1],"full")&&d>second)break;
   }
   if(w<W)continue;
   if(d<best){second=best;best=d;bi=i;}
   else if(d<second)second=d;
  }
  printf("%d %u %u %llu\n",bi,best,second,ops);
  free(a);return 0;
 }
 return 1;
}
C
cc -std=c11 -O3 -Wall -Wextra aalm/hdc.c -o aalm/hdc.tmp
mv aalm/hdc.tmp aalm/hdc
cat > aalm_run.py <<'PY'
#!/usr/bin/env python3
"""AALM: approximate binary addresses, exact external labels, integer local training."""
import argparse, hashlib, json, os, re, secrets, shutil, struct, subprocess, tempfile
from pathlib import Path
import app
ROOT=Path(__file__).resolve().parent
os.chdir(ROOT)
DATA=Path('data/aalm')
DATA.mkdir(exist_ok=True,parents=True)
MODEL=DATA/'model.bin'
HDC=str(ROOT/'aalm/hdc')
def norm(q):
    return app.semantic_key(q)
def encode(q):
    q=norm(q)
    if not q:raise ValueError('empty normalized question')
    return subprocess.check_output([HDC,'encode'],input=str(len(q))+' '+' '.join(str(ord(c)) for c in q),text=True).strip()
def rank(q,signatures,full=False):
    inp=str(len(signatures))+'\n'+encode(q)+'\n'+'\n'.join(signatures)+'\n'
    return tuple(map(int,subprocess.check_output([HDC,'full' if full else 'rank'],input=inp,text=True).split()))
def guards(q,s):
    # A binary similarity score cannot establish factual equivalence.
    a,b=app.semantic_normalize(q),app.semantic_normalize(s)
    neg={'не','нет','никогда','нельзя','not','no','never'}
    return (set(a.split())&neg)==(set(b.split())&neg) and re.findall(r'\d+',q)==re.findall(r'\d+',s)
def memory():
    vocab=set(json.loads(Path('vocab.json').read_text(encoding='utf-8')))
    out={}
    p=Path('data/dialogue_v15/train.jsonl')
    if p.exists():
        for l in p.read_text(encoding='utf-8').splitlines():
            r=json.loads(l);q=r['question'];a=r['answer']
            if 0<len(q)<=256 and 0<len(a)<=159 and set(q+a)<=vocab and norm(q):
                out[q.casefold()]=(q,a,'dataset')
    for q,a in app.teacher_pairs():
        if 0<len(q)<=256 and 0<len(a)<=159 and set(q+a)<=vocab and norm(q):
            out[q.casefold()]=(q,a,'teacher')
    return list(out.values())
def index():
    rows=memory()
    if not rows:raise RuntimeError('No usable supervised examples. Teach the existing model first.')
    h=hashlib.sha256(json.dumps(rows,ensure_ascii=False).encode()).hexdigest()
    p=DATA/'index.json'
    if p.exists():
        saved=json.loads(p.read_text(encoding='utf-8'))
        if saved.get('hash')==h and saved.get('version')==1:return saved['rows']
    result=[]
    for i,(q,a,source) in enumerate(rows):
        result.append([q,a,source,encode(q)])
        if (i+1)%1000==0:print('Indexed',i+1,flush=True)
    tmp=p.with_suffix('.tmp')
    tmp.write_text(json.dumps({'version':1,'hash':h,'rows':result},ensure_ascii=False),encoding='utf-8')
    tmp.replace(p)
    print('Memory:',len(result),'records; binary addresses:',128*len(result),'bytes (excludes JSON, text and metadata)')
    return result
def pick(q,rows,threshold,margin):
    # Explicit teacher examples override corpus examples only if exact.
    exact=[r for r in rows if q.casefold()==r[0].casefold()]
    if exact:return exact[-1],1024,0
    eligible=[r for r in rows if guards(q,r[0])]
    if not eligible or not norm(q):return None,0,0
    # Group exact normalized aliases first, refusing conflicting targets.
    aliases=[r for r in eligible if norm(q)==norm(r[0])]
    if aliases:
        teachers=[r for r in aliases if r[2]=='teacher']
        pool=teachers or aliases
        if len({r[1] for r in pool})==1:return pool[0],1024,0
        return None,0,0
    i,d,second,ops=rank(q,[r[3] for r in eligible])
    similarity=1024-d
    print('HDC:',similarity,'/1024; word comparisons:',ops,'/',16*len(eligible),flush=True)
    if i<0 or similarity<threshold or second-d<margin:return None,similarity,ops
    return eligible[i],similarity,ops
def generate(q,model,top,max_tokens):
    vocab=json.loads(Path('vocab.json').read_text(encoding='utf-8'))
    mp={c:i+5 for i,c in enumerate(vocab)}
    ids=[app.BOS]+[mp.get(c,app.UNK) for c in q]+[app.SEP]
    out=app.call('generate',model,max_tokens,top,len(vocab)+5,secrets.randbits(64) or 1,input=' '.join(map(str,ids)),text=True,capture_output=True).stdout
    return ''.join(vocab[int(i)-5] for i in out.split() if 5<=int(i)<len(vocab)+5)
def init_model():
    if not MODEL.exists():
        shutil.copy2('model.bin',MODEL)
        print('Copied existing checkpoint to',MODEL)
def teach(q,a):
    vocab=set(json.loads(Path('vocab.json').read_text(encoding='utf-8')))
    if not q or not a or len(q)>256 or len(a)>159 or not set(q+a)<=vocab:
        print('Invalid length or unknown character');return False
    with open('data/corrections.jsonl','a',encoding='utf-8') as f:
        f.write(json.dumps({'question':q,'answer':a},ensure_ascii=False)+'\n')
    return True
def adapt(q,rows,args):
    vocab=json.loads(Path('vocab.json').read_text(encoding='utf-8'))
    if args.general_steps:app.call('train',MODEL,'data/train.bin',args.general_steps,128)
    teachers=app.teacher_pairs()
    if teachers:
        app.write_bin(DATA/'replay.bin',teachers,vocab)
        app.call('train',MODEL,DATA/'replay.bin',args.steps,32)
    match,_,_=pick(q,rows,args.threshold,args.margin)
    if not match:
        print('No confident association. Base model only.')
        return generate(q,MODEL,args.top_k,160)
    source,target,kind,_=match
    if not set(q+target)<=set(vocab):
        print('Unknown characters. Skipping adaptation.')
        return generate(q,MODEL,args.top_k,160)
    print('Memory cue:',source,'['+kind+']',flush=True)
    # Approximate matches never silently become durable facts.
    # Exact teacher examples may update persistent weights.
    with tempfile.TemporaryDirectory(dir=DATA) as d:
        local=Path(d)/'local.bin'
        exact=kind=='teacher' and q.casefold()==source.casefold()
        checkpoint=MODEL if exact else Path(d)/'model.bin'
        if not exact:shutil.copy2(MODEL,checkpoint)
        app.write_bin(local,[(q,target)],vocab)
        remaining=args.max_steps
        result=''
        while remaining:
            n=min(args.steps,remaining)
            app.call('train',checkpoint,local,n,32)
            remaining-=n
            result=generate(q,checkpoint,1,len(target)+1)
            if result==target:break
        print('Teacher-target reproduction:',result==target,flush=True)
        return result if args.top_k==1 else generate(q,checkpoint,args.top_k,160)
def selftest():
    qs=['привет','приветик','выключи свет','как дела']
    sig=[encode(q) for q in qs]
    assert len(sig[0].split())==16 and sig[0]==sig[1]
    assert rank(qs[0],sig)[0:3]==rank(qs[0],sig,True)[0:3]
    assert rank(qs[2],sig)[0]==2
    assert not guards('включи свет','не включи свет')
    assert not guards('число 10','число 11')
    import random
    rng=random.Random(42)
    for _ in range(25):
        query=''.join(rng.choice('абвгдежзий') for _ in range(20))
        ss=[' '.join('%016x'%rng.getrandbits(64) for _ in range(16)) for i in range(30)]
        assert rank(query,ss)[:3]==rank(query,ss,True)[:3]
    print('HDC smoke tests passed')
def bench(rows):
    import time
    signatures=[r[3] for r in rows]
    queries=[r[0] for r in rows[:min(50,len(rows))]]
    full_ops=early_ops=0;full_ns=early_ns=0
    for q in queries:
        t=time.perf_counter_ns();a=rank(q,signatures,True);full_ns+=time.perf_counter_ns()-t
        t=time.perf_counter_ns();b=rank(q,signatures);early_ns+=time.perf_counter_ns()-t
        assert a[:3]==b[:3]
        full_ops+=a[3];early_ops+=b[3]
    print('Queries:',len(queries),'full word comparisons:',full_ops,'early:',early_ops)
    print('Full end-to-end search ns:',full_ns,'Early ns:',early_ns)
    print('Ranking agreement: 100% on tested queries; not answer accuracy.')
def main():
    p=argparse.ArgumentParser()
    p.add_argument('mode',choices=['prepare','play','teach','bench','selftest','train'])
    p.add_argument('--steps',type=int,default=4096)
    p.add_argument('--max-steps',type=int,default=16384)
    p.add_argument('--general-steps',type=int,default=128)
    p.add_argument('--top-k',type=int,default=1)
    p.add_argument('--threshold',type=int,default=720)
    p.add_argument('--margin',type=int,default=40)
    a=p.parse_args()
    if a.steps<1 or a.max_steps<1 or a.general_steps<0 or not 1<=a.top_k<=512 or not 512<=a.threshold<=1024 or not 1<=a.margin<=1024:p.error('Invalid settings')
    if a.mode=='selftest':selftest();return
    init_model()
    if a.mode=='teach':
        while True:
            try:
                q=input('User: ').strip()
                if q=='/quit':break
                ans=input('AI (teacher): ').strip()
                if ans=='/quit':break
                if teach(q,ans):print('Saved.');print('AI:',adapt(q,index(),a))
            except (KeyboardInterrupt,EOFError):break
        return
    rows=index()
    if a.mode=='prepare':return
    if a.mode=='bench':bench(rows);return
    if a.mode=='train':
        vocab=json.loads(Path('vocab.json').read_text(encoding='utf-8'))
        teachers=[(q,b) for q,b,k,h in rows if k=='teacher']
        general=[(q,b) for q,b,k,h in rows if k=='dataset']
        if general:app.write_bin(DATA/'corpus.bin',general,vocab)
        if teachers:app.write_bin(DATA/'replay.bin',teachers,vocab)
        left=a.steps
        while left:
            n=min(256,left)
            t=n//2 if teachers else 0
            if n-t:app.call('train',MODEL,DATA/'corpus.bin' if general else 'data/train.bin',n-t,64)
            if t:app.call('train',MODEL,DATA/'replay.bin',t,32)
            left-=n
        return
    last=None
    print('AALM: /teach ANSWER, /quit')
    while True:
        try:
            q=input('You: ').strip()
            if q=='/quit':break
            if q.startswith('/teach '):
                if last and teach(last,q[7:].strip()):rows=index();print('AI:',adapt(last,rows,a))
                continue
            if not q or len(q)>256:continue
            last=q
            print('AI:',adapt(q,rows,a),flush=True)
        except (KeyboardInterrupt,EOFError):print('\nStopped. Completed checkpoints saved.');break
if __name__=='__main__':main()
PY
cat > aalm.sh <<'START'
#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
exec venv/bin/python aalm_run.py "$@"
START
chmod +x aalm.sh
venv/bin/python -m py_compile aalm_run.py
./aalm.sh selftest
./aalm.sh prepare
echo 'AALM installed. Original model.bin preserved.'
./aalm.sh bench
./aalm.sh play
