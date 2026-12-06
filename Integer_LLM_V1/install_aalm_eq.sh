#!/bin/bash
set -euo pipefail
cd "${INTEGER_LLM_DIR:-$HOME/integer-llm-v1}"
[ -x venv/bin/python ] && [ -x core ] && [ -f model.bin ] || { echo 'Existing Integer LLM required'; exit 1; }
mkdir -p data/aalm_eq
cat > eq_run.py <<'PY'
#!/usr/bin/env python3
"""Controlled post-training quantization sweep; fixed-point execution unchanged."""
import argparse, csv, hashlib, json, math, os, re, struct, subprocess, time
from pathlib import Path
import app
ROOT=Path('data/aalm_eq')
ROOT.mkdir(exist_ok=True,parents=True)
# Exact layout of ILLM0001 Model in core.c: all int32.
FIELDS=[('e',8192),('pos',1024),('q',256),('k',256),('v',256),
        ('a',512),('ab',32),('b',512),('bb',16),('o',8192),('ob',512)]
N=sum(n for _,n in FIELDS)
MODES=['int32','int8','int6','int4','int3','int2','ternary','binary']
def load(p):
    b=Path(p).read_bytes()
    if len(b)!=24+N*4 or b[:8]!=b'ILLM0001':raise ValueError('Unsupported checkpoint format')
    w=struct.unpack('<%di'%N,b[24:])
    if any(abs(x)>32768 for x in w):raise ValueError('Unsupported weight range')
    return b[:24],w
def pack(codes,bits):
    out=bytearray();acc=used=0
    for c in codes:
        assert 0<=c<(1<<bits)
        acc|=c<<used;used+=bits
        while used>=8:
            out.append(acc&255);acc>>=8;used-=8
    if used:out.append(acc)
    return bytes(out)
def unpack(b,bits,n):
    out=[];acc=used=0
    for byte in b:
        acc|=byte<<used;used+=8
        while used>=bits and len(out)<n:
            out.append(acc&((1<<bits)-1));acc>>=bits;used-=bits
    if len(out)!=n:raise ValueError('Truncated packed data')
    return out
def rnddiv(x,d):
    return (x+d//2)//d if x>=0 else -((-x+d//2)//d)
def quantize(weights,mode):
    if mode=='binary':bits=1;levels=[-1,1]
    elif mode=='ternary':bits=2;levels=[-1,0,1]
    elif mode=='int2':bits=2;levels=[-3,-1,1,3]
    else:
        bits=int(mode[3:]);m=(1<<(bits-1))-1;levels=list(range(-m,m+1))
    # One integer scale per tensor. Binary uses mean absolute amplitude;
    # ternary uses mean absolute nonzero amplitude after initial selection.
    # Uniform modes use max-abs scaling. These are explicit PTQ baselines.
    mx=max(map(abs,weights))
    if mode=='binary':scale=max(1,rnddiv(sum(map(abs,weights)),len(weights))) if mx else 0
    elif mode=='ternary':
        cutoff=max(1,rnddiv(sum(map(abs,weights)),2*len(weights)))
        nz=[abs(x) for x in weights if abs(x)>=cutoff]
        scale=max(1,rnddiv(sum(nz),len(nz))) if nz else 0
    else:scale=max(1,rnddiv(mx,max(levels))) if mx else 0
    vals=[max(-32768,min(32768,k*scale)) for k in levels]
    codes=[]
    for x in weights:
        if mode=='ternary' and scale:
            k=0 if abs(x)*2<scale else (1 if x>0 else -1)
            codes.append(k+1)
        elif mode=='binary':codes.append(int(x>=0))
        else:
            codes.append(min(range(len(vals)),key=lambda i:(abs(x-vals[i]),abs(vals[i]),i)))
    return bits,scale,levels,codes
def export(header,w,mode,dest):
    if mode=='int32':
        blob=header+struct.pack('<%di'%N,*w)
        dest.write_bytes(blob)
        return N*4,len(blob),0
    # Header + per-tensor scale and bit-packed codes; reconstruct from bytes,
    # not from original weights. This is a storage experiment, not packed inference.
    packed=bytearray(b'AALMEQ01'+header)
    offset=0;decoded=[];payload=0
    for name,n in FIELDS:
        bits,scale,levels,codes=quantize(w[offset:offset+n],mode);offset+=n
        b=pack(codes,bits);payload+=len(b)
        packed.extend(struct.pack('<BII',bits,scale,len(b)));packed.extend(b)
    path=dest.with_suffix('.eq');path.write_bytes(packed)
    b=path.read_bytes();pos=32
    for name,n in FIELDS:
        bits,scale,size=struct.unpack_from('<BII',b,pos);pos+=9
        codes=unpack(b[pos:pos+size],bits,n);pos+=size
        if mode=='binary':levels=[-1,1]
        elif mode=='ternary':levels=[-1,0,1]
        elif mode=='int2':levels=[-3,-1,1,3]
        else:
            m=(1<<(bits-1))-1;levels=list(range(-m,m+1))
        decoded.extend(max(-32768,min(32768,levels[c]*scale)) for c in codes)
    assert pos==len(b) and len(decoded)==N
    dest.write_bytes(b[8:32]+struct.pack('<%di'%N,*decoded))
    return payload,len(b),sum(abs(a-b) for a,b in zip(w,decoded))//N
def readrows(path):
    b=Path(path).read_bytes()
    if b[:8]!=b'ILLMDAT1':raise ValueError('Bad dataset')
    count,=struct.unpack_from('<I',b,8);pos=12;rows=[]
    for i in range(count):
        n,start=struct.unpack_from('<II',b,pos)
        if not 1<=start<n<=4096:raise ValueError('Bad row')
        end=pos+8+2*n
        if end>len(b):raise ValueError('Truncated dataset')
        rows.append(b[pos:end]);pos=end
    if pos!=len(b):raise ValueError('Trailing bytes')
    return rows
def write_rows(path,rows):
    path.write_bytes(b'ILLMDAT1'+struct.pack('<I',len(rows))+b''.join(rows))
def split(path):
    rows=readrows(path)
    # Group by input-token prefix so a question cannot cross this split.
    groups={}
    for r in rows:
        n,start=struct.unpack_from('<II',r)
        key=r[8:8+2*start]
        groups.setdefault(key,[]).append(r)
    keys=sorted(groups,key=lambda k:hashlib.sha256(k).digest())
    if len(keys)<4:raise ValueError('Need at least four distinct questions')
    mid=len(keys)//2
    for name,ks in [('validation',keys[:mid]),('test',keys[mid:])]:
        write_rows(ROOT/(name+'.bin'),[r for k in ks for r in groups[k]])
    print('Validation questions:',mid,'Final test questions:',len(keys)-mid,flush=True)
def evaluate(model,data,steps):
    t=time.perf_counter_ns()
    s=app.call('eval',model,data,steps,64,capture_output=True,text=True).stdout
    ms=(time.perf_counter_ns()-t)//1000000
    a=int(re.search(r'accuracy_permille=(\d+)',s).group(1))
    p=int(re.search(r'target_probability_permille=(\d+)',s).group(1))
    return a,p,ms
def teacher_eval(model,pairs,vocab):
    mp={c:i+5 for i,c in enumerate(vocab)};hit=0
    for q,a in pairs:
        ids=[app.BOS]+[mp.get(c,app.UNK) for c in q]+[app.SEP]
        raw=app.call('generate',model,min(4096,len(a)+1),1,len(vocab)+5,42,input=' '.join(map(str,ids)),text=True,capture_output=True).stdout
        pred=''.join(vocab[int(i)-5] for i in raw.split() if 5<=int(i)<len(vocab)+5)
        hit+=pred==a
    return hit
def unigram_baseline(path,steps):
    # Same deterministic sampling as core eval, with training-derived
    # majority-token predictor computed separately below.
    from collections import Counter
    counts=Counter()
    for r in readrows(Path('data/train.bin')):
        n,start=struct.unpack_from('<II',r)
        ids=struct.unpack_from('<%dH'%n,r,8)
        counts.update(ids[start:])
    token=counts.most_common(1)[0][0]
    rows=readrows(path);rng=1234567;mask=(1<<64)-1
    def rnd():
        nonlocal rng
        rng^=(rng<<13)&mask;rng^=rng>>7;rng^=(rng<<17)&mask
        return (rng>>16)&0xffffffff
    hits=0
    for _ in range(steps):
        r=rows[rnd()%len(rows)];n,start=struct.unpack_from('<II',r)
        pos=start+rnd()%(n-start)
        hits+=struct.unpack_from('<H',r,8+2*pos)[0]==token
    return hits*1000//steps
def sweep(args):
    source=Path(args.model)
    header,w=load(source)
    original_hash=hashlib.sha256(source.read_bytes()).hexdigest()
    split(Path(args.data))
    vocab=json.loads(Path('vocab.json').read_text(encoding='utf-8'))
    teachers=[(q,a) for q,a in app.teacher_pairs() if set(q+a)<=set(vocab)]
    baseline=unigram_baseline(ROOT/'validation.bin',args.samples)
    print('Validation unigram baseline permille:',baseline,flush=True)
    records=[]
    for mode in MODES:
        dest=ROOT/(mode+'.bin')
        payload,storage,mae=export(header,w,mode,dest)
        acc,prob,ms=evaluate(dest,ROOT/'validation.bin',args.samples)
        exact=teacher_eval(dest,teachers,vocab)
        r={'mode':mode,'packed_payload_bytes':payload,'file_bytes':storage,'weight_mae_q16':mae,'accuracy_permille':acc,'probability_permille':prob,'teacher_exact':exact,'teacher_total':len(teachers),'eval_ms':ms}
        records.append(r);print(json.dumps(r),flush=True)
    ref=records[0]
    # Pick strongest compression whose validation accuracy retains 80%
    # of baseline improvement above unigram, and whose target probability
    # retains 70% of INT32. Exact teacher reproduction is diagnostic only.
    valid=[r for r in records[1:] if ref['accuracy_permille']>baseline and
           (r['accuracy_permille']-baseline)*100 >= args.retain*(ref['accuracy_permille']-baseline)
           and r['probability_permille']*100>=70*ref['probability_permille']]
    selected=min(valid,key=lambda r:r['file_bytes']) if valid else None
    finalists=[ref]+([selected] if selected else [])
    if selected:
        # Next more compressed failed mode is a candidate for compensation.
        lower=[r for r in records[1:] if r['file_bytes']<selected['file_bytes']]
        if lower:finalists.append(max(lower,key=lambda r:r['file_bytes']))
    for r in finalists:
        a,p,ms=evaluate(ROOT/(r['mode']+'.bin'),ROOT/'test.bin',args.samples)
        r.update(test_accuracy_permille=a,test_probability_permille=p,test_eval_ms=ms)
    with (ROOT/'results.csv').open('w',newline='') as f:
        keys=list(dict.fromkeys(k for r in records for k in r))
        writer=csv.DictWriter(f,fieldnames=keys);writer.writeheader();writer.writerows(records)
    report={'source':str(source),'source_sha256':original_hash,'dataset':args.data,'samples_per_eval':args.samples,'unigram_validation_permille':baseline,'retention_percent':args.retain,'selected':selected['mode'] if selected else None,'next_harder':finalists[-1]['mode'] if len(finalists)>2 else None,'results':records}
    (ROOT/'report.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
    assert hashlib.sha256(source.read_bytes()).hexdigest()==original_hash
    print('SELECTED:',report['selected'] or 'NONE: no compressed model passed the heuristic')
    print('NEXT HARDER:',report['next_harder'])
    print('Reports:',ROOT/'report.json',ROOT/'results.csv')
    print('All forward calculations still use original fixed-point core. Packed storage only.')
def main():
    p=argparse.ArgumentParser()
    p.add_argument('mode',choices=['sweep','play','selftest'])
    p.add_argument('--model',default='data/aalm/model.bin' if Path('data/aalm/model.bin').exists() else 'model.bin')
    p.add_argument('--data',default='data/dialogue_v15/test.bin' if Path('data/dialogue_v15/test.bin').exists() else 'data/test.bin')
    p.add_argument('--samples',type=int,default=20000)
    p.add_argument('--retain',type=int,default=80)
    p.add_argument('--quant',choices=MODES,default='int4')
    a=p.parse_args()
    if a.samples<1 or not 1<=a.retain<=100:p.error('Invalid settings')
    if a.mode=='selftest':
        import tempfile
        with tempfile.TemporaryDirectory() as d:
            h=b'ILLM0001'+struct.pack('<QQ',0,42)
            w=[(i%65537)-32768 for i in range(N)]
            for mode in MODES:
                path=Path(d)/'model.bin';export(h,w,mode,path);assert load(path)[0]==h
            for bits in (1,2,3,4,6,8):
                codes=[i%(1<<bits) for i in range(123)]
                assert unpack(pack(codes,bits),bits,len(codes))==codes
        print('Packing / checkpoint self-tests passed')
    elif a.mode=='sweep':sweep(a)
    else:
        model=ROOT/(a.quant+'.bin')
        if not model.exists():raise RuntimeError('Run sweep first')
        vocab=json.loads(Path('vocab.json').read_text(encoding='utf-8'));mp={c:i+5 for i,c in enumerate(vocab)}
        print('Frozen quantized model:',a.quant,'/quit to exit')
        while True:
            try:q=input('You: ').strip()
            except (EOFError,KeyboardInterrupt):break
            if q=='/quit':break
            ids=[app.BOS]+[mp.get(c,app.UNK) for c in q]+[app.SEP]
            raw=app.call('generate',model,160,1,len(vocab)+5,42,input=' '.join(map(str,ids)),text=True,capture_output=True).stdout
            print('AI:',''.join(vocab[int(i)-5] for i in raw.split() if 5<=int(i)<len(vocab)+5))
if __name__=='__main__':main()
PY
cat > eq.sh <<'START'
#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
exec venv/bin/python eq_run.py "$@"
START
chmod +x eq.sh
venv/bin/python -m py_compile eq_run.py
./eq.sh selftest
./eq.sh sweep --samples 20000
