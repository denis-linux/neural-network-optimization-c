#!/bin/bash
set -euo pipefail
cd "${INTEGER_LLM_DIR:-$HOME/integer-llm-v1}"
[ -f core.c ] && [ -f eq_run.py ] && [ -f data/aalm_eq/int3.eq ] && [ -f data/aalm_eq/int32.bin ] || { echo 'Run AALM-EQ V1 sweep first'; exit 1; }
mkdir -p eq_lab data/eq_lab
cat > eq_lab_build.py <<'PY'
from pathlib import Path
import struct
from eq_run import FIELDS
s=Path('core.c').read_text()
# Read immutable scale factors from the actual packed INT3 checkpoint.
b=Path('data/aalm_eq/int3.eq').read_bytes()
assert b[:8]==b'AALMEQ01'
pos=32;scales=[]
for name,n in FIELDS:
    bits,scale,size=struct.unpack_from('<BII',b,pos);pos+=9
    assert bits==3 and size==(3*n+7)//8
    scales.append(scale);pos+=size
assert pos==len(b)
needle='static Model m,g;'
assert s.count(needle)==1
s=s.replace(needle,needle+'\nstatic int method=0; static uint64_t qrng=12345; static int changed=0;\n')
needle='// Global elementwise bounds keep integer intermediates within int64_t.'
assert s.count(needle)==1
# Put functions before learn, not inside it.
code=r'''
static uint32_t qrnd(void){qrng^=qrng<<13;qrng^=qrng>>7;qrng^=qrng<<17;return (uint32_t)(qrng>>16);}
static I level(int k,I scale){return clip((L)k*scale,S/2);}
static I project(I old,I grad,int lr,I scale){
 if(!scale)return 0;
 L delta=divq(clip(grad,2*S),lr);
 L v=clip((L)old-delta,S/2);
 int lo=-3;
 while(lo<3 && level(lo+1,scale)<=v)lo++;
 I a=level(lo,scale);
 if(lo==3 || v<=a)return a;
 I b=level(lo+1,scale);
 if(method==1)return v-a<=b-v?a:b;
 if(method==2)return qrnd()%(uint32_t)(b-a)<(uint32_t)(v-a)?b:a;
 /* Sign-step exploration: probabilistic single level move,
    with probability proportional to the magnitude of the gradient.
    Unlike stochastic rounding, this is capped at one level per update. */
 if(method==3){
  if(!grad)return old;
  int k=-3;while(k<3 && level(k,scale)!=old)k++;
  int j=k+(grad>0?-1:1);if(j< -3 || j>3)return old;
  I dest=level(j,scale);L gap=llabs((L)dest-old);
  if(!gap)return old;
  L mag=llabs(delta);
  return mag>=gap || qrnd()%(uint32_t)gap<(uint32_t)mag?dest:old;
 }
 return old;
}
'''
assert s.count('static void learn(')==1
s=s.replace('static void learn(',code+'\nstatic void learn(',1)
start=s.index('#define UP(field)')
end=s.index('#undef UP',start)
old=s[start:end]
new=r'''#define UP(field,scale) do{unsigned char *p=(unsigned char*)&m.field,*q=(unsigned char*)&g.field;for(size_t i=0;i<sizeof m.field;i+=sizeof(I)){I a,b;memcpy(&a,p+i,4);memcpy(&b,q+i,4);I z=method?project(a,b,lr,scale):clip((L)a-divq(clip(b,2*S),lr),S/2);changed+=(z!=a);memcpy(p+i,&z,4);}}while(0)
'''
new+='\n'.join('UP(%s,%d);'%(name,k) for (name,n),k in zip(FIELDS,scales))+'\n'
s=s[:start]+new+s[end:]
needle='init_exp();if(argc<3)'
assert s.count(needle)==1
s=s.replace(needle,'const char *v=getenv("EQ_METHOD");if(v)method=atoi(v);const char *seed=getenv("EQ_SEED");if(seed)qrng=strtoull(seed,NULL,10);if(!qrng)qrng=1;if(method<0||method>3)die("Bad EQ_METHOD");init_exp();if(argc<3)',1)
# Use separate sample and rounding RNG streams. Reset sample RNG to matched seed only for training.
needle='if(eval)rng=1234567;'
assert s.count(needle)==1
s=s.replace(needle,needle+'else if(seed){rng=strtoull(seed,NULL,10);if(!rng)rng=1;}',1)
s=s.replace('if(train)save(argv[2]);printf(', 'if(train){save(argv[2]);fprintf(stderr,"quantized_weight_changes=%d\\n",changed);}printf(',1)
Path('eq_lab/core.c').write_text(s)
Path('eq_lab/scales.json').write_text(__import__('json').dumps(scales))
PY
venv/bin/python eq_lab_build.py
cc -std=c11 -O3 -march=native -Wall -Wextra eq_lab/core.c -o eq_lab/core
cat > eq_lab_run.py <<'PY'
import argparse,csv,hashlib,json,os,random,struct,subprocess,time,tempfile,shutil,statistics
from pathlib import Path
import app,eq_run
ROOT=Path('data/eq_lab')
EQ=Path('data/aalm_eq')
CORE='./eq_lab/core'
SCALES=json.loads(Path('eq_lab/scales.json').read_text())
VOCAB=json.loads(Path('vocab.json').read_text())
MP={c:i+5 for i,c in enumerate(VOCAB)}
def call(*args,method=0,seed=42,inp=None):
    env=dict(os.environ,EQ_METHOD=str(method),EQ_SEED=str(seed))
    return subprocess.run([CORE,*map(str,args)],env=env,input=inp,text=True,capture_output=True,check=True)
def verify(p):
    _,w=eq_run.load(p);off=0
    for (_,n),s in zip(eq_run.FIELDS,SCALES):
        allowed={max(-32768,min(32768,k*s)) for k in range(-3,4)}
        if not set(w[off:off+n])<=allowed:raise RuntimeError('INT3 grid violated')
        off+=n
def gen(p,q):
    ids=[app.BOS]+[MP.get(c,app.UNK) for c in q]+[app.SEP]
    out=call('generate',p,64,1,len(VOCAB)+5,42,inp=' '.join(map(str,ids))).stdout
    return ''.join(VOCAB[int(i)-5] for i in out.split() if 5<=int(i)<len(VOCAB)+5)
def edit(a,b):
    if not a and not b:return 1000
    d=list(range(len(b)+1))
    for i,x in enumerate(a,1):
        e=[i]
        for j,y in enumerate(b,1):e.append(min(e[-1]+1,d[j]+1,d[j-1]+(x!=y)))
        d=e
    return 1000-1000*d[-1]//max(1,len(a),len(b))
def decode(row):
    n,start=struct.unpack_from('<II',row)
    ids=struct.unpack_from('<%dH'%n,row,8)
    if 4 in ids:return None
    def text(a):return ''.join(VOCAB[x-5] for x in a if 5<=x<len(VOCAB)+5)
    return text(ids[:start]),text(ids[start:])
def loadpairs(path):
    return [p for r in eq_run.readrows(path) for p in [decode(r)] if p and p[0] and p[1]]
def score(p,ds,samples):
    import re
    out=call('eval',p,ds,samples,64).stdout
    return tuple(int(re.search(k+r'=(\d+)',out).group(1)) for k in ('accuracy_permille','target_probability_permille'))
def signature(q):
    # Reuse AALM binary associative encoder; no labels from held-out data.
    import aalm_run
    return int(''.join(aalm_run.encode(q).split()),16)
def clean(q):return ' '.join(q.casefold().split())
def main():
    p=argparse.ArgumentParser()
    p.add_argument('--queries',type=int,default=12)
    p.add_argument('--steps',type=int,default=256)
    p.add_argument('--seeds',type=int,default=2)
    p.add_argument('--neighbors',type=int,default=4)
    p.add_argument('--lr',type=int,default=32)
    p.add_argument('--split',choices=['validation','test'],default='validation')
    a=p.parse_args()
    if min(a.queries,a.steps,a.seeds,a.neighbors,a.lr)<1:p.error('Positive settings required')
    source=EQ/'int3.bin';ref=EQ/'int32.bin'
    verify(source)
    hashes={str(x):hashlib.sha256(x.read_bytes()).hexdigest() for x in (source,ref)}
    held=loadpairs(EQ/(a.split+'.bin'))
    # Exclude every held-out input, including normalized variants, from support memory.
    forbidden={clean(q) for split in ('validation','test') for q,t in loadpairs(EQ/(split+'.bin'))}
    corpus=Path('data/dialogue_v15/train.bin')
    if not corpus.exists():corpus=Path('data/train.bin')
    bank=[(q,t) for q,t in loadpairs(corpus) if clean(q) not in forbidden]
    if not bank or not held:raise RuntimeError('Empty support or evaluation set')
    rng=random.Random(42);rng.shuffle(held)
    held=held[:a.queries]
    # Bound index cost. Sample is fixed for all modes/seeds.
    rng.shuffle(bank);bank=bank[:2000]
    print('Building HDC index:',len(bank),'support examples',flush=True)
    index=[signature(q) for q,t in bank]
    modes=[('INT32',0,'none'),('INT4',0,'none'),('INT3',0,'none'),
           ('nearest_round_random',1,'random'),('stochastic_random',2,'random'),
           ('sign_step_random',3,'random'),('nearest_round_HDC',1,'hdc'),
           ('stochastic_HDC',2,'hdc'),('sign_step_HDC',3,'hdc'),
           ('HDC_copy_control',0,'copy')]
    results=[]
    detail=[]
    for qi,(q,target) in enumerate(held):
        qs=signature(q)
        # Python 3.9 compatible popcount; tie order deterministic.
        nearest=sorted(range(len(bank)),key=lambda i:(bin(qs^index[i]).count('1'),i))[:a.neighbors]
        ref_answer=gen(ref,q)
        for si in range(a.seeds):
            seed=42+si
            random_ids=random.Random(seed+qi*1009).sample(range(len(bank)),min(a.neighbors,len(bank)))
            for name,method,kind in modes:
                if kind in ('none','copy') and si:continue
                t=time.perf_counter_ns()
                changes=0
                with tempfile.TemporaryDirectory(dir=ROOT) as td:
                    model=Path(td)/'m.bin'
                    if kind=='copy':answer=bank[nearest[0]][1]
                    elif kind=='none':
                        ck={'INT32':ref,'INT4':EQ/'int4.bin','INT3':source}[name]
                        answer=gen(ck,q)
                    else:
                        shutil.copy2(source,model)
                        ids=nearest if kind=='hdc' else random_ids
                        ds=Path(td)/'support.bin'
                        app.write_bin(ds,[bank[i] for i in ids],VOCAB)
                        out=call('train',model,ds,a.steps,a.lr,method=method,seed=seed)
                        import re
                        m=re.search(r'quantized_weight_changes=(\d+)',out.stderr)
                        changes=int(m.group(1)) if m else -1
                        verify(model)
                        answer=gen(model,q)
                elapsed=(time.perf_counter_ns()-t)/1e6
                detail.append(dict(mode=name,query=qi,seed=seed,question=q,reference=target,int32_answer=ref_answer,answer=answer,agree=int(answer==ref_answer),similarity=edit(answer,ref_answer),gold_exact=int(answer==target),gold_similarity=edit(answer,target),ms=elapsed,changes=changes))
        print('Completed query',qi+1,'/',len(held),flush=True)
    for name,_,_ in modes:
        rr=[r for r in detail if r['mode']==name]
        result=dict(mode=name,n=len(rr))
        for key in ('agree','similarity','gold_exact','gold_similarity','ms','changes'):
            result[key]=statistics.mean(r[key] for r in rr)
        results.append(result);print(json.dumps(result),flush=True)
    # Independent teacher-forced full-corpus frozen baseline.
    for name in ('int32','int4','int3'):
        print('Frozen token evaluation',name,score(EQ/(name+'.bin'),EQ/(a.split+'.bin'),20000))
    for filename,rows in [('summary.csv',results),('answers.csv',detail)]:
        with (ROOT/(a.split+'_'+filename)).open('w',newline='',encoding='utf-8') as f:
            w=csv.DictWriter(f,fieldnames=list(rows[0]));w.writeheader();w.writerows(rows)
    assert all(hashlib.sha256(Path(p).read_bytes()).hexdigest()==h for p,h in hashes.items())
    print('Original checkpoints unchanged. All adapted models verified on INT3 grid.')
    print('Reports:',ROOT/(a.split+'_summary.csv'),ROOT/(a.split+'_answers.csv'))
    print('Timing excludes shared HDC indexing/retrieval, INT3 unpacked arithmetic remains INT32.')
if __name__=='__main__':main()
PY
cat > eq_lab.sh <<'START'
#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
exec venv/bin/python eq_lab_run.py "$@"
START
chmod +x eq_lab.sh
venv/bin/python -m py_compile eq_lab_build.py eq_lab_run.py
# Quick actual forward/backward/grid smoke test before starting the study.
venv/bin/python - <<'PY'
import tempfile,shutil
from pathlib import Path
import eq_lab_run as l
with tempfile.TemporaryDirectory() as td:
    for m in (1,2,3):
        p=Path(td)/'m.bin';shutil.copy2('data/aalm_eq/int3.bin',p)
        l.call('train',p,'data/train.bin',8,32,method=m)
        l.verify(p)
print('All three quantized update modes passed grid smoke test.')
PY
./eq_lab.sh --queries 12 --steps 256 --seeds 2
