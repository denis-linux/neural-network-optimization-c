#!/usr/bin/env bash
set -euo pipefail
D="$HOME/elm-v2-6"
mkdir -p "$D"; cd "$D"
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
static int policy=0;
static unsigned current_order=0;
static uint64_t evicted=0;
static uint32_t get(Model*m,uint64_t k,int update){
 size_t i=(size_t)(k%m->n);Entry *victim=NULL;
 for(unsigned j=0;j<16&&j<m->n;j++){
  Entry *e=m->e+(i+j)%m->n;
  if(!e->used){if(update){e->used=1;e->key=k;e->count=1;e->pad[1]=(uint8_t)current_order;return 1;}return 0;}
  if(e->key==k){if(update&&e->count<UINT32_MAX)e->count++;return e->count;}
  if(update&&policy&&e->count==1&&e->pad[1]>current_order&&(!victim||e->pad[1]>victim->pad[1]))victim=e;
 }
 if(victim){victim->key=k;victim->count=1;victim->pad[1]=(uint8_t)current_order;evicted++;return 1;}
 if(update)m->dropped++;
 return 0;
}
static void train(Model*m,const unsigned char*p,size_t n,int mode){
 for(size_t i=0;i<n;i++){
  unsigned c=p[i];if(m->uni[c]<UINT32_MAX)m->uni[c]++;
  for(unsigned j=0;j<sizeof orders/sizeof *orders;j++){
   unsigned k=orders[j];if(k>m->maxorder||k>i)break;
   if(mode==0&&k>3)break;
   current_order=k;get(m,key(p,i,k,c),1);
  }
 }
}
/* Exact same stored counts for adaptive and PPM-style backoff.
 * Context hashes are 64-bit fingerprints, not full exact keys.
 * PPM-style escape with exclusion, not a reference PPM implementation. */

/* mix is a bijection on uint64_t. Canonical group identifies precisely
 * the 256 possible preimages h ^ ((uint64_t)c<<32) ^ c.
 * Reuse the original 16-byte slots; no persistent secondary index. */
static uint64_t unmix(uint64_t x){
 x^=(x>>31)^(x>>62);
 x*=UINT64_C(0x319642b2d24d8ec3);
 x^=(x>>27)^(x>>54);
 x*=UINT64_C(0x96de1b173f119089);
 return x^(x>>30)^(x>>60);
}
static uint64_t group(uint64_t x){uint64_t b=x&255;return x^(b<<32)^b;}
static int cmp_entry(const void *a,const void *b){
 const Entry*x=a,*y=b;
 return x->key<y->key?-1:x->key>y->key?1:0;
}
static size_t index_build(Model*m){
 size_t n=0;
 for(size_t j=0;j<m->n;j++)if(m->e[j].used){
  Entry e=m->e[j];uint64_t x=unmix(e.key);
  if(mix(x)!=e.key){fprintf(stderr,"inverse failed\n");exit(5);}
  e.key=group(x);e.pad[0]=(uint8_t)x;m->e[n++]=e;
 }
 qsort(m->e,n,sizeof(Entry),cmp_entry);
 return n;
}
static void sparse_counts(const Model*m,size_t n,uint64_t h,const unsigned char*excluded,uint32_t*cnt){
 uint64_t g=group(h);size_t lo=0,hi=n;
 memset(cnt,0,V*sizeof(*cnt));
 while(lo<hi){size_t mid=lo+(hi-lo)/2;if(m->e[mid].key<g)lo=mid+1;else hi=mid;}
 for(size_t j=lo;j<n&&m->e[j].key==g;j++){
  unsigned c=m->e[j].pad[0]^(unsigned)(h&255);
  if(!excluded[c])cnt[c]=m->e[j].count;
 }
}

/* V2.3: accumulate integer totals directly from observed symbols.
 * No dense 256-counter initialization or scan for each context. */
static unsigned sparse_list(const Model*m,size_t n,uint64_t h,const unsigned char*excluded,uint8_t*symbols,uint32_t*counts,uint64_t*total){
 uint64_t g=group(h);size_t lo=0,hi=n;unsigned d=0;*total=0;
 while(lo<hi){size_t mid=lo+(hi-lo)/2;if(m->e[mid].key<g)lo=mid+1;else hi=mid;}
 for(size_t j=lo;j<n&&m->e[j].key==g;j++){
  unsigned c=m->e[j].pad[0]^(unsigned)(h&255);
  if(!excluded[c]){symbols[d]=(uint8_t)c;counts[d]=m->e[j].count;*total+=counts[d];d++;}
 }
 return d;
}
/* V2.4: group keys have their low eight bits clear.
 * Store the tag in those bits, followed by the full 32-bit count.
 * memcpy avoids unaligned typed loads and strict-aliasing violations. */
static uint64_t packed_key(const unsigned char *p,size_t j){
 uint64_t k;memcpy(&k,p+12*j,8);return k;
}
static void pack_index(Model*m,size_t n){
 unsigned char*p=(unsigned char*)m->e;
 for(size_t j=0;j<n;j++){
  Entry e=m->e[j];uint64_t k=e.key|e.pad[0];
  memcpy(p+12*j,&k,8);memcpy(p+12*j+8,&e.count,4);
 }
}
static unsigned packed_list(const Model*m,size_t n,uint64_t h,const unsigned char*excluded,uint8_t*symbols,uint32_t*counts,uint64_t*total){
 const unsigned char*p=(const unsigned char*)m->e;
 uint64_t g=group(h);size_t lo=0,hi=n;unsigned d=0;*total=0;
 while(lo<hi){size_t mid=lo+(hi-lo)/2;if((packed_key(p,mid)&~UINT64_C(255))<g)lo=mid+1;else hi=mid;}
 for(size_t j=lo;j<n;j++){
  uint64_t k=packed_key(p,j);if((k&~UINT64_C(255))!=g)break;
  unsigned c=(unsigned)((k^h)&255);
  if(!excluded[c]){symbols[d]=(uint8_t)c;memcpy(&counts[d],p+12*j+8,4);*total+=counts[d];d++;}
 }
 return d;
}
static void distribution(Model*m,const unsigned char*p,size_t i,int mode,double *prob,int opt,size_t indexed){
 uint32_t cnt[V];unsigned char excluded[V]={0};double rem=1;uint64_t total=0;
 memset(prob,0,V*sizeof(*prob));
 for(int j=(int)(sizeof orders/sizeof *orders)-1;j>=0;j--){
  unsigned k=orders[j];if(k>i||k>m->maxorder||(mode==0&&k>3))continue;
  unsigned distinct=0;total=0;
  uint64_t h=UINT64_C(0xcbf29ce484222325)^k;
  if(opt)for(unsigned q=0;q<k;q++){h^=p[i-k+q];h*=UINT64_C(1099511628211);}
  if(opt==3||opt==4){
   uint8_t symbols[V];uint32_t counts[V];
   distinct=opt==4?packed_list(m,indexed,h,excluded,symbols,counts,&total):sparse_list(m,indexed,h,excluded,symbols,counts,&total);
   if(!total)continue;
   if(mode!=2){
    double d=(double)total+V;
    for(unsigned q=0;q<V;q++)prob[q]=1.0/d;
    for(unsigned q=0;q<distinct;q++)prob[symbols[q]]=(counts[q]+1.0)/d;
    return;
   }
   double den=(double)total+distinct;
   for(unsigned q=0;q<distinct;q++){unsigned c=symbols[q];prob[c]=rem*counts[q]/den;excluded[c]=1;}
   rem*=distinct/den;
   continue;
  }
  if(opt==2)sparse_counts(m,indexed,h,excluded,cnt);
  for(unsigned c=0;c<V;c++){
   if(opt!=2)cnt[c]=excluded[c]?0:get(m,opt?mix(h^((uint64_t)c<<32)^c):key(p,i,k,c),0);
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
 if(argc!=9){fprintf(stderr,"usage: elm mode budget_kib maxorder train test policy(0/1) verify(0/1) inference_depth\n");return 2;}
 int mode=atoi(argv[1]);unsigned long budget=strtoul(argv[2],0,10)*1024UL;unsigned order=atoi(argv[3]);
 if(mode<0||mode>2||budget<65536||budget>8388608||order<1||order>128)return 2;
 policy=atoi(argv[6]);int verify=atoi(argv[7]);if(policy<0||policy>1||verify<0||verify>1)return 2;
 int variant=verify?2:1;unsigned depth=atoi(argv[8]);if(depth<1||depth>order)return 2;
 Model m={0};m.maxorder=order;m.n=(budget-sizeof m)/sizeof(Entry);m.e=calloc(m.n,sizeof(Entry));if(!m.e)return 2;
 size_t n,z;unsigned char*a=load(argv[4],&n),*b=load(argv[5],&z);if(!a||!b)return 2;
 double t=now();train(&m,a,n,mode);double ts=now()-t;free(a);
 Model idx=m;size_t indexed=0;double build=0;
 {double start=now();indexed=index_build(&idx);build=now()-start;}
 size_t training_bytes=m.n*sizeof(Entry)+sizeof m;
 size_t infer_bytes=training_bytes;double pack_s=0;Model packed=idx;
 if(variant){
  double start=now();
  if(variant==2){packed.e=malloc(m.n*sizeof(Entry));if(!packed.e)return 2;memcpy(packed.e,idx.e,indexed*sizeof(Entry));}
  pack_index(&packed,indexed);
  size_t need=indexed?12*indexed:1;
  void *shrunk=realloc(packed.e,need);
  if(shrunk){packed.e=shrunk;infer_bytes=need+sizeof m;}
  if(variant==1)m.e=packed.e;
  pack_s=now()-start;
 }
 idx.maxorder=depth;packed.maxorder=depth;
 size_t hit=0;double loss=0;double prob[V],ref[V];uint64_t digest=UINT64_C(14695981039346656037);t=now();
 for(size_t i=0;i<z;i++){distribution(variant?&packed:&idx,b,i,mode,prob,variant?4:3,indexed);
  if(variant==2){distribution(&idx,b,i,mode,ref,3,indexed);if(memcmp(prob,ref,sizeof prob)){fprintf(stderr,"probability mismatch at %zu\n",i);return 4;}}
  double sum=0;unsigned best=0;
  for(unsigned c=0;c<V;c++){sum+=prob[c];if(prob[c]>prob[best])best=c;}
  if(fabs(sum-1)>1e-8||!(prob[b[i]]>0)){fprintf(stderr,"invalid probability at %zu\n",i);return 3;}
  hit+=best==b[i];loss-=log2(prob[b[i]]);
  uint64_t bits;memcpy(&bits,&prob[b[i]],sizeof bits);digest^=bits;digest*=UINT64_C(1099511628211);
 }
 double es=now()-t;
 printf("mode=%d budget=%lu model_bytes=%zu order=%u train_bytes=%zu test_bytes=%zu train_s=%.9f test_s=%.9f accuracy=%.9f bpb=%.9f dropped=%" PRIu64 "\n",mode,budget,training_bytes,order,n,z,ts,es,(double)hit/z,loss/z,m.dropped);
 printf("variant=%d digest=%016" PRIx64 " verified=%zu build_s=%.9f indexed=%zu\n",variant,digest,variant==2?z:0,build,indexed);
 printf("infer_bytes=%zu pack_s=%.9f entry_bytes=%zu policy=%d evicted=%" PRIu64 " depth=%u\n",infer_bytes,pack_s,variant?(size_t)12:sizeof(Entry),policy,evicted,depth);
 if(variant==2)free(packed.e);
 free(b);free(m.e);return 0;
}
C
"${CC:-cc}" -O3 -std=c11 -Wall -Wextra elm.c -lm -o elm
cat > run.py <<'PY'
import os,subprocess as sp,statistics as st,random,re,csv,hashlib,time,platform,shutil
from pathlib import Path
os.chdir(Path(__file__).resolve().parent)
source=Path(os.environ.get('V1_RESULTS',str(Path.home()/'elm-v2-5/results')))
if not (source/'en.train').exists():
 candidates=sorted(p for p in source.glob('*') if (p/'summary.txt').exists() and (p/'en.train').exists())
 if not candidates:raise SystemExit('No V2.5 results; set V1_RESULTS')
 source=candidates[-1]
source=source.resolve()
names=['en','ru','code'];budgets=[64,256,1024,2048,8192]
rounds=int(os.getenv('ROUNDS','5'));assert 1<=rounds<=20
out=Path('results')/time.strftime('%Y%m%d-%H%M%S');out.mkdir(parents=True)
darwin=platform.system()=='Darwin'
prefix=['/usr/bin/time','-l'] if darwin else ['/usr/bin/time','-f','rss_kib=%M']
if not darwin and hasattr(os,'sched_getaffinity') and shutil.which('taskset'):prefix+=['taskset','-c',str(min(os.sched_getaffinity(0)))]
(out/'system.txt').write_text(platform.platform()+'\n'+sp.check_output([os.getenv('CC','cc'),'--version'],text=True)+'\nsource='+str(source)+'\nprefix='+str(prefix)+'\n')
for name in names:
 raw=(source/(name+'.train')).read_bytes()
 cut=len(raw)*9//10
 assert cut>128 and len(raw)-cut>128
 for suffix,data in [('train',raw[:cut]),('val',raw[cut:]),('test',(source/(name+'.test')).read_bytes())]:
  (out/(name+'.'+suffix)).write_bytes(data)
  print(name,suffix,len(data),hashlib.sha256(data).hexdigest(),flush=True)
rng=random.Random(42)
def run(c,b,m,p,d,split,verify=0):
 line=sp.check_output(prefix+['./elm',str(m),str(b),'128',str(out/(c+'.train')),str(out/(c+'.'+split)),str(p),str(verify),str(d)],stderr=sp.STDOUT,text=True,timeout=1800)
 result=dict(re.findall(r'(\w+)=([0-9a-f.]+)',line))
 if darwin:
  match=re.search(r'^\s*(\d+)\s+maximum resident set size',line,re.M)
  if not match:raise RuntimeError('RSS missing: '+line)
  result['rss_kib']=str(int(match[1])/1024)
 if int(result['model_bytes'])>b*1024:raise RuntimeError('budget exceeded')
 if int(result['depth'])!=d:raise RuntimeError('depth mismatch')
 return result
jobs=[(c,b,m) for c in names for b in budgets for m in range(3)]
# Select on validation only. FAST uses 1..3, other modes use 4..128.
# Both policies considered; same training partition for every candidate.
selected={};base={}
with (out/'validation.csv').open('w',newline='') as f:
 w=csv.writer(f);w.writerow(['corpus','budget_KiB','mode','policy','depth','accuracy','bpb','test_s'])
 for c,b,m in jobs:
  choices=[]
  for p in [0,1]:
   for d in ([1,2,3] if m==0 else [4,8,16,32,64,128]):
    x=run(c,b,m,p,d,'val')
    w.writerow([c,b,m,p,d,x['accuracy'],x['bpb'],x['test_s']]);f.flush()
    choices.append((p,d,x))
  depth0=3 if m==0 else 128
  # Choose training policy at full depth by task metric.
  metric=lambda x: -float(x['accuracy']) if m!=2 else float(x['bpb'])
  p,_,ref=min((a for a in choices if a[1]==depth0),key=lambda a:(metric(a[2]),a[0]))
  base[c,b,m]=(p,depth0)
  # Hold training policy fixed when comparing depth. Accuracy tolerance
  # 0.5 percentage points, probability tolerance 0.02 bits/byte.
  admissible=[a for a in choices if a[0]==p and metric(a[2])<=metric(ref)+(0.005 if m!=2 else 0.02)]
  chosen=min(admissible,key=lambda a:a[1])
  selected[c,b,m]=(p,chosen[1])
  print('SELECT',c,b,m,'policy',p,'depth',chosen[1],'baseline',depth0,flush=True)
rows=[]
fields=['corpus','round','label','mode','budget','model_bytes','order','train_bytes','test_bytes','train_s','test_s','accuracy','bpb','dropped','rss_kib','variant','digest','verified','build_s','indexed','infer_bytes','pack_s','entry_bytes','policy','evicted','depth']
checks={}
for c,b,m in jobs:
 for label,config in [('full',base[c,b,m]),('selected',selected[c,b,m])]:
  p,d=config;x=run(c,b,m,p,d,'test',1)
  if x['verified']!=x['test_bytes']:raise RuntimeError('verification incomplete')
  checks[c,b,m,label]=tuple(x[k] for k in ['digest','accuracy','bpb','dropped','indexed'])
  print('PASS',c,b,m,label,flush=True)
with (out/'raw.csv').open('w',newline='') as f:
 w=csv.DictWriter(f,fieldnames=fields);w.writeheader()
 for r in range(rounds):
  rng.shuffle(jobs)
  for c,b,m in jobs:
   labels=['full','selected'];rng.shuffle(labels)
   for label in labels:
    p,d=(base if label=='full' else selected)[c,b,m]
    x=run(c,b,m,p,d,'test')
    if tuple(x[k] for k in ['digest','accuracy','bpb','dropped','indexed'])!=checks[c,b,m,label]:raise RuntimeError('timed result mismatch')
    x.update(corpus=c,round=r+1,label=label);w.writerow(x);f.flush();rows.append(x)
    print(c,b,m,label,d,x['test_s'],flush=True)
lines=['corpus budget_KiB mode policy full_depth selected_depth full_accuracy_pct selected_accuracy_pct full_BPB selected_BPB full_Bps selected_Bps paired_speedup infer_bytes test_bytes']
for c,b,m in sorted(jobs):
 g=[x for x in rows if x['corpus']==c and int(x['budget'])==b*1024 and int(x['mode'])==m]
 a=sorted((x for x in g if x['label']=='full'),key=lambda x:x['round']);z=sorted((x for x in g if x['label']=='selected'),key=lambda x:x['round'])
 rate=lambda q:st.median(int(x['test_bytes'])/float(x['test_s']) for x in q)
 speed=st.median(float(x['test_s'])/float(y['test_s']) for x,y in zip(a,z))
 lines.append(f'{c} {b} {m} {a[0]["policy"]} {a[0]["depth"]} {z[0]["depth"]} {100*float(a[0]["accuracy"]):.5f} {100*float(z[0]["accuracy"]):.5f} {float(a[0]["bpb"]):.8f} {float(z[0]["bpb"]):.8f} {rate(a):.2f} {rate(z):.2f} {speed:.5f} {z[0]["infer_bytes"]} {z[0]["test_bytes"]}')
(out/'summary.txt').write_text('\n'.join(lines)+'\n');print('\n'.join(lines));print(out)

PY
printf 'hello world\n%.0s' {1..100} > smoke.train
printf 'hello there\n%.0s' {1..10} > smoke.test
for m in 0 1 2;do ./elm "$m" 64 128 smoke.train smoke.test 1 1 4;done
python3 -u run.py | tee report.txt
