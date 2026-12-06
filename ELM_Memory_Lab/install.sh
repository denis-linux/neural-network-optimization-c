#!/usr/bin/env bash
set -euo pipefail
D="$HOME/elm-memory-lab"
mkdir -p "$D/data"; cd "$D"
command -v python3 >/dev/null || { echo 'Python 3 required'; exit 1; }
command -v "${CC:-cc}" >/dev/null || { echo 'C compiler required (macOS: xcode-select --install)'; exit 1; }
cat > elm.c <<'C'
#define _POSIX_C_SOURCE 200809L
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <math.h>
#include <inttypes.h>
#define MAXCTX 128
#define V 256
typedef struct {uint64_t key; uint32_t count; uint8_t used; uint8_t pad[3];} Entry;
typedef struct {Entry *e; size_t n; uint64_t dropped; unsigned maxorder; uint32_t uni[V];} Model;
static const unsigned orders[]={1,2,3,4,8,16,32,64,128};
static uint64_t mix(uint64_t x){x^=x>>30;x*=UINT64_C(0xbf58476d1ce4e5b9);x^=x>>27;x*=UINT64_C(0x94d049bb133111eb);return x^(x>>31);}
static uint64_t key(const unsigned char *p,size_t n,unsigned k,unsigned c){
 uint64_t h=UINT64_C(0xcbf29ce484222325)^k;
 for(unsigned j=0;j<k;j++){h^=p[n-k+j];h*=UINT64_C(1099511628211);}
 return mix(h^((uint64_t)c<<32)^c);
}
static uint32_t get(Model*m,uint64_t k,int update){
 size_t i=(size_t)(k%m->n);
 for(unsigned j=0;j<16&&j<m->n;j++){
  Entry *e=m->e+(i+j)%m->n;
  if(!e->used){if(update){e->used=1;e->key=k;e->count=1;return 1;}return 0;}
  if(e->key==k){if(update&&e->count<UINT32_MAX)e->count++;return e->count;}
 }
 if(update)m->dropped++;
 return 0;
}
static void train(Model*m,const unsigned char*p,size_t n,int mode){
 for(size_t i=0;i<n;i++){
  unsigned c=p[i];if(m->uni[c]<UINT32_MAX)m->uni[c]++;
  for(unsigned j=0;j<sizeof orders/sizeof *orders;j++){
   unsigned k=orders[j];if(k>m->maxorder||k>i)break;
   if(mode==0&&k>3)break;
   get(m,key(p,i,k,c),1);
  }
 }
}
/* Exact same stored counts for adaptive and PPM-style backoff.
 * Context hashes are 64-bit fingerprints, not full exact keys.
 * PPM-style escape with exclusion, not a reference PPM implementation. */
static void distribution(Model*m,const unsigned char*p,size_t i,int mode,double *prob){
 uint32_t cnt[V];unsigned char excluded[V]={0};double rem=1;uint64_t total=0;
 memset(prob,0,V*sizeof(*prob));
 for(int j=(int)(sizeof orders/sizeof *orders)-1;j>=0;j--){
  unsigned k=orders[j];if(k>i||k>m->maxorder||(mode==0&&k>3))continue;
  unsigned distinct=0;total=0;
  for(unsigned c=0;c<V;c++){
   cnt[c]=excluded[c]?0:get(m,key(p,i,k,c),0);
   if(cnt[c]){total+=cnt[c];distinct++;}
  }
  if(!total)continue;
  if(mode!=2){
   double d=(double)total+V;
   for(unsigned c=0;c<V;c++)prob[c]=(cnt[c]+1.0)/d;
   return;
  }
  double den=(double)total+distinct;
  for(unsigned c=0;c<V;c++)if(cnt[c]){prob[c]=rem*cnt[c]/den;excluded[c]=1;}
  rem*=distinct/den;
 }
 total=0;unsigned left=0;
 for(unsigned c=0;c<V;c++)if(!excluded[c]){total+=(uint64_t)m->uni[c]+1;left++;}
 if(left){for(unsigned c=0;c<V;c++)if(!excluded[c])prob[c]=rem*(m->uni[c]+1.0)/total;}
 else {double sum=0;for(unsigned c=0;c<V;c++)sum+=prob[c];for(unsigned c=0;c<V;c++)prob[c]/=sum;}
}
static double now(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return t.tv_sec+t.tv_nsec/1e9;}
static unsigned char *load(const char*path,size_t*n){FILE*f=fopen(path,"rb");if(!f)return NULL;if(fseek(f,0,SEEK_END)){fclose(f);return NULL;}long z=ftell(f);if(z<1||z>100000000){fclose(f);return NULL;}rewind(f);*n=z;unsigned char*b=malloc(*n);if(!b||fread(b,1,*n,f)!=*n){free(b);fclose(f);return NULL;}fclose(f);return b;}
int main(int argc,char**argv){
 if(argc!=6){fprintf(stderr,"usage: elm mode budget_kib maxorder train test\n");return 2;}
 int mode=atoi(argv[1]);unsigned long budget=strtoul(argv[2],0,10)*1024UL;unsigned order=atoi(argv[3]);
 if(mode<0||mode>2||budget<65536||budget>8388608||order<1||order>128)return 2;
 Model m={0};m.maxorder=order;m.n=(budget-sizeof m)/sizeof(Entry);m.e=calloc(m.n,sizeof(Entry));if(!m.e)return 2;
 size_t n,z;unsigned char*a=load(argv[4],&n),*b=load(argv[5],&z);if(!a||!b)return 2;
 double t=now();train(&m,a,n,mode);double ts=now()-t;free(a);
 size_t hit=0;double loss=0;double prob[V];t=now();
 for(size_t i=0;i<z;i++){distribution(&m,b,i,mode,prob);double sum=0;unsigned best=0;
  for(unsigned c=0;c<V;c++){sum+=prob[c];if(prob[c]>prob[best])best=c;}
  if(fabs(sum-1)>1e-8||!(prob[b[i]]>0)){fprintf(stderr,"invalid probability at %zu\n",i);return 3;}
  hit+=best==b[i];loss-=log2(prob[b[i]]);
 }
 double es=now()-t;
 printf("mode=%d budget=%lu model_bytes=%zu order=%u train_bytes=%zu test_bytes=%zu train_s=%.9f test_s=%.9f accuracy=%.9f bpb=%.9f dropped=%" PRIu64 "\n",mode,budget,m.n*sizeof(Entry)+sizeof m,order,n,z,ts,es,(double)hit/z,loss/z,m.dropped);
 free(b);free(m.e);return 0;
}
C
"${CC:-cc}" -O3 -std=c11 -Wall -Wextra elm.c -lm -o elm
cat > prepare.py <<'PY'
from pathlib import Path
import urllib.request,hashlib
# Public domain English/Russian literature, public open source C code.
sources={
'en':'https://raw.githubusercontent.com/karpathy/char-rnn/master/data/tinyshakespeare/input.txt',
'ru':'https://www.gutenberg.org/cache/epub/2600/pg2600.txt',
'code':'https://raw.githubusercontent.com/torvalds/linux/v6.12/kernel/sched/core.c'
}
# Russian corpus must actually contain Cyrillic; use a separate public-domain source.
sources['ru']='https://www.gutenberg.org/cache/epub/30774/pg30774.txt'
for name,url in sources.items():
 p=Path('data')/(name+'.txt')
 if not p.exists():
  with urllib.request.urlopen(url,timeout=60) as f:raw=f.read()
 else:raw=p.read_bytes()
 text=raw.decode('utf-8-sig')
 if name=='ru' and sum('А'<=c<='я' for c in text)<len(text)*0.15:
  raise SystemExit('Russian source is not Cyrillic; supply data/ru.txt in UTF-8 and rerun prepare.py')
 if len(text)<10000:raise SystemExit('Corpus too small: '+name)
 # Limit all corpora to comparable size later; cut at line boundaries.
 p.write_text(text,encoding='utf-8')
 print(name,url,len(text.encode()),hashlib.sha256(text.encode()).hexdigest())
PY
cat > run.py <<'PY'
import os,subprocess as sp,statistics as st,random,re,csv,hashlib,time,platform,shutil
from pathlib import Path
os.chdir(Path(__file__).resolve().parent)
rounds=int(os.getenv('ROUNDS','5')); limit=int(os.getenv('TRAIN_BYTES','100000'))
assert 1<=rounds<=20 and 1000<=limit<=1000000
names=['en','ru','code'];budgets=[64,256,1024,2048,8192]
# Equal byte counts (UTF-8 boundaries preserved by starting at line boundaries).
corpora={}
for name in names:
 p=Path('data')/(name+'.txt')
 if not p.exists():raise SystemExit('Missing '+str(p)+'; run prepare.py or supply UTF-8 corpus')
 raw=p.read_bytes();raw.decode('utf-8')
 corpora[name]=raw
n=min(limit,min(int(len(x)*.8) for x in corpora.values()))
z=min(n//10,min(len(x)-n for x in corpora.values()))
if z<100:raise SystemExit('Corpus too small')
out=Path('results')/time.strftime('%Y%m%d-%H%M%S');out.mkdir(parents=True)
darwin=platform.system()=='Darwin'
if darwin:
 info=sp.check_output(['sysctl','hw.model','hw.physicalcpu','hw.logicalcpu','hw.memsize','machdep.cpu.brand_string'],text=True)
else:
 info=sp.check_output(['lscpu'],text=True) if shutil.which('lscpu') else platform.platform()
(out/'system.txt').write_text(info+'\n'+sp.check_output(['uname','-a'],text=True)+'\ncompiler: '+sp.check_output([os.getenv('CC','cc'),'--version'],text=True))
for name,raw in corpora.items():
 # Use byte sequence directly; fixed lengths can split UTF-8 codepoints.
 # Test segment is disjoint; no state carries across split.
 (out/(name+'.train')).write_bytes(raw[:n]);(out/(name+'.test')).write_bytes(raw[n:n+z])
 print(name,n,z,hashlib.sha256(raw[:n]).hexdigest(),hashlib.sha256(raw[n:n+z]).hexdigest(),flush=True)
rng=random.Random(42);rows=[]
prefix=['/usr/bin/time','-l'] if darwin else ['/usr/bin/time','-f','rss_kib=%M']
if not darwin and hasattr(os,'sched_getaffinity') and shutil.which('taskset'):
 prefix+=['taskset','-c',str(min(os.sched_getaffinity(0)))]
print('platform',platform.system(),'single process; affinity',prefix,flush=True)
fields=['corpus','round','mode','budget','model_bytes','order','train_bytes','test_bytes','train_s','test_s','accuracy','bpb','dropped','rss_kib']
with (out/'raw.csv').open('w',newline='') as f:
 w=csv.DictWriter(f,fieldnames=fields);w.writeheader()
 for r in range(rounds):
  jobs=[(c,b,m) for c in names for b in budgets for m in range(3)];rng.shuffle(jobs)
  for c,b,m in jobs:
   line=sp.check_output(prefix+['./elm',str(m),str(b),'128',str(out/(c+'.train')),str(out/(c+'.test'))],stderr=sp.STDOUT,text=True,timeout=1800)
   d=dict(re.findall(r'(\w+)=([\d.]+)',line));d.update(corpus=c,round=r+1)
   if darwin:
    match=re.search(r'^\s*(\d+)\s+maximum resident set size',line,re.M)
    if not match:raise RuntimeError('macOS time RSS missing: '+line)
    d['rss_kib']=str(int(match[1])/1024)
   if int(d['model_bytes'])>b*1024:raise RuntimeError('budget exceeded')
   w.writerow(d);f.flush();rows.append(d);print(c,line.strip().replace('\n',' '),flush=True)
lines=['corpus mode budget_KiB model_bytes accuracy_pct BPB train_MBps test_MBps RSS_KiB dropped']
for c in names:
 for b in budgets:
  for m in range(3):
   g=[x for x in rows if x['corpus']==c and int(x['budget'])==b*1024 and int(x['mode'])==m]
   med=lambda k:st.median(float(x[k]) for x in g)
   lines.append(f'{c} {m} {b} {med("model_bytes"):.0f} {100*med("accuracy"):.4f} {med("bpb"):.6f} {med("train_bytes")/med("train_s")/1e6:.6f} {med("test_bytes")/med("test_s")/1e6:.6f} {med("rss_kib"):.0f} {med("dropped"):.0f}')
(out/'summary.txt').write_text('\n'.join(lines)+'\n');print('\n'.join(lines));print(out)
PY
cat > run.sh <<'SH'
#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
python3 -u run.py | tee report.txt
SH
chmod +x run.sh
printf 'hello world\n%.0s' {1..100} > smoke.train
printf 'hello there\n%.0s' {1..10} > smoke.test
for mode in 0 1 2;do ./elm "$mode" 64 128 smoke.train smoke.test;done
echo "Installed $D"
