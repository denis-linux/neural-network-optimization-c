#!/bin/bash
set -euo pipefail
cd "${INTEGER_LLM_DIR:-$HOME/integer-llm-v1}"
[ -f app.py ] && [ -x venv/bin/python ] && [ -f model.bin ] || { echo 'Install Integer LLM V1.3 first'; exit 1; }
grep -q 'def semantic_play(args):' app.py || { echo 'Install update_semantic.sh first'; exit 1; }
cat > semantic_learn.c <<'END_C'
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#define D 65536
#define MAX 2048
static int32_t w[D];
static int64_t accum[D];
static uint32_t count;
static uint32_t rng=1234567;
static uint32_t rnd(void){rng^=rng<<13;rng^=rng>>17;rng^=rng<<5;return rng;}
typedef struct {int y,n;uint16_t *f;} Row;
static int64_t score(const Row*r){int64_t s=0;for(int j=0;j<r->n;j++)s+=w[r->f[j]];return s;}
static int readrow(FILE*f,Row*r){int y,n;if(fscanf(f,"%d%d",&y,&n)!=2)return 0;if((y!=1&&y!=-1)||n<1||n>MAX)return -1;r->y=y;r->n=n;r->f=malloc(sizeof(uint16_t)*n);if(!r->f)return -1;for(int j=0;j<n;j++){unsigned k;if(fscanf(f,"%u",&k)!=1||k>=D)return -1;r->f[j]=(uint16_t)k;}return 1;}
static int load(const char*p){FILE*f=fopen(p,"rb");if(!f)return 0;char m[8];int ok=fread(m,1,8,f)==8&&!memcmp(m,"SEM14001",8)&&fread(w,sizeof w,1,f)==1&&fgetc(f)==EOF;fclose(f);return ok;}
static int save(const char*p){char t[4096];if(snprintf(t,sizeof t,"%s.tmp",p)>=(int)sizeof t)return 0;FILE*f=fopen(t,"wb");if(!f)return 0;int ok=fwrite("SEM14001",1,8,f)==8&&fwrite(w,sizeof w,1,f)==1;ok=(!fclose(f))&&ok;return ok&&rename(t,p)==0;}
int main(int argc,char**argv){
 if(argc<3)return 1;
 if(!strcmp(argv[1],"score")){if(!load(argv[2]))return 2;Row r;while(readrow(stdin,&r)==1){int64_t s=score(&r);int64_t p=500+s*25;if(p<0)p=0;if(p>1000)p=1000;printf("%lld\n",(long long)p);free(r.f);}return 0;}
 if(argc<4)return 1;
 int train=!strcmp(argv[1],"train");
 if(!train && strcmp(argv[1],"eval"))return 1;
 if(!load(argv[2])&&!train)return 2;
 FILE*f=fopen(argv[3],"r");if(!f)return 3;
 Row*r=calloc(200000,sizeof *r);if(!r)return 3;
 int n=0,z;while(n<200000&&(z=readrow(f,&r[n]))==1)n++;fclose(f);if(!n|| (n<200000&&z<0))return 4;
 int epochs=train&&argc>4?atoi(argv[4]):1;if(epochs<1||epochs>1000)return 5;
 unsigned *idx=malloc(n*sizeof *idx);if(!idx)return 3;for(int i=0;i<n;i++)idx[i]=i;
 for(int ep=0;ep<epochs;ep++){
 if(train)for(int i=n-1;i>0;i--){unsigned j=rnd()%(i+1),t=idx[i];idx[i]=idx[j];idx[j]=t;}
 int hit=0,tp=0,fp=0,tn=0,fn=0;
 for(int i=0;i<n;i++){Row*x=&r[idx[i]];int64_t s=score(x);int pred=s>=0?1:-1;hit+=pred==x->y;tp+=pred==1&&x->y==1;fp+=pred==1&&x->y==-1;tn+=pred==-1&&x->y==-1;fn+=pred==-1&&x->y==1;
 if(train&&s*x->y<=0){for(int j=0;j<x->n;j++){int32_t*v=&w[x->f[j]];int32_t a=*v+x->y;if(a>1024)a=1024;if(a< -1024)a=-1024;*v=a;}}
 }
 printf("epoch=%d rows=%d accuracy_permille=%d tp=%d fp=%d tn=%d fn=%d\n",ep+1,n,hit*1000/n,tp,fp,tn,fn);fflush(stdout);
 }
 if(train&&!save(argv[2]))return 6;
 for(int i=0;i<n;i++)free(r[i].f);free(r);free(idx);return 0;
}
END_C
cat > semantic_data.py <<'END_PY'
#!/usr/bin/env python3
"""Dataset preparation and integer pair classifier; no torch or embedding API."""
import argparse, collections, hashlib, itertools, json, os, random, re, subprocess, sys
from pathlib import Path
ROOT=Path(__file__).resolve().parent
os.chdir(ROOT)
BASE=Path('data/semantic_v14')
BASE.mkdir(parents=True,exist_ok=True)
MODEL=BASE/'matcher.bin'
def norm(s):return ' '.join(re.findall(r'\w+',s.casefold().replace('ё','е')))
def hid(s):return int.from_bytes(hashlib.blake2s(s.encode(),digest_size=2).digest(),'little')
def features(a,b):
    a,b=norm(a)[:512],norm(b)[:512]
    aw,bw=set(a.split()),set(b.split())
    def grams(s):return {s[i:i+3] for i in range(len(s)-2)}
    ag,bg=grams(a),grams(b)
    common=aw&bw
    f={'bias','len:'+str(min(len(a),len(b))*8//max(1,len(a),len(b))),
       'wordoverlap:'+str(len(common)*10//max(1,len(aw|bw))),
       'gramoverlap:'+str(len(ag&bg)*10//max(1,len(ag|bg))),
       'exact:'+str(a==b)}
    for t in common:f.add('shared:'+t)
    for t in ag&bg:f.add('gram:'+t)
    for x in sorted(aw)[:12]:
        for y in sorted(bw)[:12]:
            f.add('pair:'+'\x1f'.join(sorted((x,y))))
    return sorted({hid(x) for x in f})
def row(a,b,y):
    f=features(a,b)
    return str(y)+' '+str(len(f))+' '+' '.join(map(str,f))+'\n'
def valid(s):return isinstance(s,str) and 0<len(s)<=512 and bool(norm(s))
def prepare(limit):
    from datasets import load_dataset
    rng=random.Random(42)
    train=[];test=[]
    def add(dst,a,b,y):
        if valid(a) and valid(b) and (y==-1 or norm(a)!=norm(b)):dst.append((a,b,y))
    def fetch(name,fn):
        try:fn();print('Loaded',name,flush=True)
        except Exception as e:print('FAILED',name,type(e).__name__,str(e)[:300],file=sys.stderr)
    def para():
        for split,dst in [('train',train),('test',test)]:
            ds=load_dataset('merionum/ru_paraphraser',split=split,streaming=True)
            for r in itertools.islice(ds,limit):
                label=int(r['class'])
                add(dst,r['text_1'],r['text_2'],1 if label==1 else -1)
    def massive():
        for split,dst in [('train',train),('test',test)]:
            groups=collections.defaultdict(list)
            ds=load_dataset('AmazonScience/massive','ru-RU',split=split,streaming=True)
            for r in itertools.islice(ds,limit):groups[str(r['intent'])].append(r['utt'])
            keys=sorted(groups)
            for k in keys:
                if len(groups[k])<2:continue
                for a in groups[k]:
                    b=rng.choice(groups[k])
                    if a!=b:add(dst,a,b,1)
                    other=rng.choice([x for x in keys if x!=k])
                    add(dst,a,rng.choice(groups[other]),-1)
    def hnp():
        ds=load_dataset('deepvk/ru-HNP',split='train',streaming=True)
        for r in itertools.islice(ds,min(limit,10000)):
            a=next((r[k] for k in ('query','anchor','text','sentence') if k in r and isinstance(r[k],str)),None)
            if a is None:raise ValueError('Unrecognized anchor fields: '+str(list(r)))
            dst=test if int.from_bytes(hashlib.sha256(a.encode()).digest()[:4],'little')%10==0 else train
            for names,y in [(('positive','positives','pos'),1),(('negative','negatives','neg'),-1)]:
                v=next((r[k] for k in names if k in r),None)
                if v is None:raise ValueError('Unrecognized pair fields: '+str(list(r)))
                for b in ([v] if isinstance(v,str) else v)[:5]:add(dst,a,b,y)
    fetch('ParaPhraser',para);fetch('MASSIVE',massive);fetch('Ru-HNP',hnp)
    if not train or not test:raise RuntimeError('No usable train/test data; existing files retained')
    # Remove identical/reversed pairs and conflicting labels; never train on held-out pairs.
    def dedup(rows):
        d={};bad=set()
        for a,b,y in rows:
            k=tuple(sorted((norm(a),norm(b))))
            if k in d and d[k][2]!=y:bad.add(k)
            d[k]=(a,b,y)
        return {k:v for k,v in d.items() if k not in bad}
    te=dedup(test);tr=dedup(train)
    tr=[v for k,v in tr.items() if k not in te];te=list(te.values())
    rng.shuffle(tr);rng.shuffle(te)
    for name,rows in [('train',tr[:180000]),('test',te[:20000])]:
        if not rows or len({y for a,b,y in rows})<2:raise RuntimeError('Invalid '+name)
        p=BASE/(name+'.txt');tmp=p.with_suffix('.tmp')
        with tmp.open('w') as f:
            for a,b,y in rows:f.write(row(a,b,y))
        tmp.replace(p)
        print(name,len(rows),'positive',sum(y==1 for a,b,y in rows))
def learned_score(a,b):
    if not MODEL.exists():return None
    return int(subprocess.check_output(['./semantic_learn', 'score',str(MODEL)],input=row(a,b,1),text=True))
def main():
    p=argparse.ArgumentParser();p.add_argument('mode',choices=['prepare','train','eval','score']);p.add_argument('--limit',type=int,default=20000);p.add_argument('--epochs',type=int,default=8);p.add_argument('--a',default='');p.add_argument('--b',default='');a=p.parse_args()
    if a.mode=='prepare':prepare(a.limit)
    elif a.mode=='score':print(learned_score(a.a,a.b))
    else:subprocess.run(['./semantic_learn',a.mode,str(MODEL),str(BASE/('train.txt' if a.mode=='train' else 'test.txt')),str(a.epochs)],check=True)
if __name__=='__main__':main()
END_PY
cc -std=c11 -O3 -Wall -Wextra semantic_learn.c -o semantic_learn
venv/bin/python - <<'PY'
import tempfile, subprocess
from pathlib import Path
from semantic_data import row
with tempfile.TemporaryDirectory() as d:
    p=Path(d)/'data'; m=Path(d)/'model'
    p.write_text(row('привет','здравствуй',1)+row('привет','выключи свет',-1))
    subprocess.run(['./semantic_learn','train',str(m),str(p),'20'],check=True)
    s=subprocess.check_output(['./semantic_learn','score',str(m)],input=p.read_text(),text=True)
    a,b=map(int,s.split());assert a>b,(a,b)
print('Integer classifier smoke test passed')
PY
cat > semantic14.sh <<'SH'
#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
case "${1:-help}" in
 prepare) shift; venv/bin/python -m pip install 'datasets==3.6.0'; exec venv/bin/python semantic_data.py prepare "$@";;
 train|eval|score) exec venv/bin/python semantic_data.py "$@";;
 play) shift; exec venv/bin/python semantic14_play.py semantic "$@";;
 *) echo 'Usage: semantic14.sh prepare|train|eval|score|play';;
esac
SH
chmod +x semantic14.sh
cat > semantic14_play.py <<'PY'
# V1.3 remains unchanged. Only use learned scores as an opt-in fallback.
import app, semantic_data
original=app.semantic_pick
def pick(q,pairs,threshold,margin):
    match=original(q,pairs,threshold,margin)
    if match is not None:return match
    # Do not let the classifier override the original ambiguity or negation guard.
    neg={'не','нет','никогда','not','no','never'}
    qn=app.semantic_normalize(q)
    if not qn:return None
    ranked=[]
    for x,y in pairs:
        xn=app.semantic_normalize(x)
        if set(qn.split())&neg != set(xn.split())&neg:continue
        if app.semantic_score(q,x)>=threshold:return None
        s=semantic_data.learned_score(q,x)
        if s is not None:ranked.append((s,x,y))
    ranked.sort(reverse=True)
    if not ranked or ranked[0][0]<max(850,threshold):return None
    best=ranked[0]
    if any(y!=best[2] and best[0]-s<margin for s,x,y in ranked[1:]):return None
    print('Experimental learned match (not calibrated probability)')
    return best
app.semantic_pick=pick
if __name__=='__main__':app.main()
PY
venv/bin/python -m py_compile semantic_data.py semantic14_play.py
echo 'Installed V1.4. V1.3 and model.bin unchanged.'
./semantic14.sh prepare --limit 20000
./semantic14.sh train --epochs 8
./semantic14.sh eval
