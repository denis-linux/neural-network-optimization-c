#!/usr/bin/env bash
set -euo pipefail
ROOT=${ROOT:-$HOME/lnnr-machine-word}
cd "$ROOT"
test -f core.c || { echo 'Install Machine Word V1 first'; exit 1; }
grep -qw avx2 /proc/cpuinfo || { echo 'AVX2 required'; exit 1; }
cat > sustained.c <<'C'
#define _GNU_SOURCE
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <pthread.h>
#include <sched.h>
#include <stdatomic.h>
#include <immintrin.h>
#include <unistd.h>
#define D 1024
#define N (1024*1024)
extern void features(const uint8_t*,size_t,uint32_t*,int);
static atomic_int stop;
static pthread_barrier_t gate;
static int mode;
static double now(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return t.tv_sec+t.tv_nsec*1e-9;}
struct worker {int cpu,err; uint8_t *p; uint32_t h[D]; _Atomic uint64_t count; uint64_t final;};
/* Same hash and same overlapping 1..4 grams as V1; no temporary copy. */
static inline void add(uint32_t*h,uint32_t x,unsigned len){x^=len*0x9e3779b9u;x^=x>>16;x*=0x85ebca6bu;x^=x>>13;x*=0xc2b2ae35u;x^=x>>16;h[x&(D-1)]++;}
__attribute__((noinline)) static void direct(const uint8_t*p,size_t n,uint32_t*h){memset(h,0,D*4);size_t i=0;for(;i+4<=n;i++){uint32_t x;memcpy(&x,p+i,4);add(h,x&255,1);add(h,x&65535,2);add(h,x&16777215,3);add(h,x,4);}for(;i<n;i++){uint32_t x=0;for(unsigned j=0;j<4&&i+j<n;j++){x|=(uint32_t)p[i+j]<<(8*j);add(h,x,j+1);}}}
/* Independent integer arithmetic control, not a text benchmark. */
__attribute__((noinline)) static uint64_t control(uint64_t seed){__m256i a=_mm256_set1_epi32((int)seed),b=_mm256_set1_epi32(1234567),c=_mm256_set1_epi32(89123),d=_mm256_set1_epi32(56789),k=_mm256_set1_epi32(1664525);for(int i=0;i<65536;i++){a=_mm256_add_epi32(_mm256_mullo_epi32(a,k),b);b=_mm256_xor_si256(b,c);c=_mm256_add_epi32(_mm256_mullo_epi32(c,k),d);d=_mm256_xor_si256(d,a);}uint32_t q[8];_mm256_storeu_si256((__m256i*)q,_mm256_xor_si256(a,c));return q[0];}
static void *work(void *arg){struct worker*w=arg;cpu_set_t set;CPU_ZERO(&set);CPU_SET(w->cpu,&set);w->err=pthread_setaffinity_np(pthread_self(),sizeof(set),&set);for(size_t i=0;i<N;i++)w->p[i]=(uint8_t)(i*73+19+w->cpu);uint32_t ref[D];features(w->p,N,ref,0);if(mode==4)direct(w->p,N,w->h);else if(mode!=5)features(w->p,N,w->h,mode);if(mode!=5&&memcmp(ref,w->h,sizeof ref))w->err=1;pthread_barrier_wait(&gate);uint64_t x=1;while(!atomic_load_explicit(&stop,memory_order_relaxed)&&!w->err){if(mode==5)x=control(x);else if(mode==4)direct(w->p,N,w->h);else features(w->p,N,w->h,mode);atomic_fetch_add_explicit(&w->count,1,memory_order_relaxed);}w->final=x+w->h[0];if(mode!=5&&memcmp(ref,w->h,sizeof ref))w->err=1;return NULL;}
int main(int argc,char**argv){if(argc<4)return 1;mode=atoi(argv[1]);int sec=atoi(argv[2]),nt=argc-3;if(sec<1||sec>600||nt>256)return 1;struct worker*w=calloc(nt,sizeof*w);pthread_t*th=calloc(nt,sizeof*th);if(!w||!th)return 1;pthread_barrier_init(&gate,NULL,nt+1);for(int i=0;i<nt;i++){w[i].cpu=atoi(argv[i+3]);if(w[i].cpu<0||w[i].cpu>=CPU_SETSIZE)return 1;w[i].p=malloc(N);if(!w[i].p||pthread_create(th+i,NULL,work,w+i))return 1;}pthread_barrier_wait(&gate);double start=now(),last=start;uint64_t prev=0;printf("READY workers=%d mode=%d\n",nt,mode);fflush(stdout);for(int j=0;j<sec;j++){struct timespec t={1,0};nanosleep(&t,NULL);double end=now();uint64_t sum=0;for(int i=0;i<nt;i++)sum+=atomic_load(&w[i].count);printf("SECOND %d rate=%.3f work_units=%llu\n",j+1,(sum-prev)*(mode==5?1.0:N/1e6)/(end-last),(unsigned long long)(sum-prev));fflush(stdout);last=end;prev=sum;}atomic_store(&stop,1);int err=0;uint64_t sum=0;for(int i=0;i<nt;i++){pthread_join(th[i],NULL);err|=w[i].err;sum+=atomic_load(&w[i].count);printf("WORKER cpu=%d blocks=%llu ok=%d\n",w[i].cpu,(unsigned long long)atomic_load(&w[i].count),!w[i].err);free(w[i].p);}printf("DONE elapsed=%.3f blocks=%llu ok=%d\n",now()-start,(unsigned long long)sum,!err);free(w);free(th);return !!err;}
C
${CC:-gcc} -O3 -std=c11 -Wall -Wextra -mavx2 -fno-tree-vectorize -pthread core.c sustained.c -o sustained
cat > diagnose.py <<'PY'
import os,subprocess as sp,time,statistics as st,sys,glob,re,threading,queue,datetime
from pathlib import Path
os.chdir(Path(__file__).resolve().parent)
sec=int(os.getenv('SECONDS_PER_MODE','30')); assert 1<=sec<=600
cpus=sorted(os.sched_getaffinity(0)); physical=[];seen=set()
for c in cpus:
 p=Path(f'/sys/devices/system/cpu/cpu{c}/topology');key=((p/'physical_package_id').read_text(),(p/'core_id').read_text())
 if key not in seen:seen.add(key);physical.append(c)
def safe():
 for p in Path('/proc').glob('[0-9]*/comm'):
  try:n=p.read_text().strip()
  except OSError:continue
  if n in ('llama','llama-bench','llama-cli','llama-server'):raise RuntimeError('Active LLM: '+str(p))
 for p in glob.glob('/sys/devices/system/edac/mc/mc*/[cu]e_count'):
  if int(Path(p).read_text()):raise RuntimeError('ECC nonzero: '+p)
 m=re.search(r'HardwareCorrupted:\s+(\d+)',Path('/proc/meminfo').read_text())
 if m and int(m[1]):raise RuntimeError('HardwareCorrupted')
def stat():
 r={}
 for l in Path('/proc/stat').read_text().splitlines():
  a=l.split()
  if a[0]=='cpu' or (a[0].startswith('cpu') and a[0][3:].isdigit()):
   v=list(map(int,a[1:9]));r[a[0]]=(sum(v),v[3]+v[4])
 return r
def busy(a,b,k):
 t=b[k][0]-a[k][0];return 100*(1-(b[k][1]-a[k][1])/t) if t else 0
 def_unused=0
def cgroup():
 p=Path('/sys/fs/cgroup')
 for l in Path('/proc/self/cgroup').read_text().splitlines():
  if l.startswith('0::'):p=p/l[3:].lstrip('/')
 return p
def cgstat():
 try:return dict((k,int(v)) for k,v in (l.split() for l in (cgroup()/'cpu.stat').read_text().splitlines()))
 except OSError:return {}
def ticks(pid):
 s=Path(f'/proc/{pid}/stat').read_text().rsplit(')',1)[1].split();return int(s[11])+int(s[12])
print('AFFINITY',cpus,'PHYSICAL',physical,'ONLINE',os.cpu_count(),flush=True)
print('CGROUP',cgroup(),flush=True)
p=cgroup()
while True:
 for name in ('cpu.max','cpuset.cpus.effective'):
  if (p/name).is_file():print(p/name,(p/name).read_text().strip(),flush=True)
 if p==Path('/sys/fs/cgroup') or p==p.parent:break
 p=p.parent
safe();results=[]
for name,mode,ids in [('CONTROL_ALL',5,cpus),('BYTE_ALL',0,cpus),('WORD64_ALL',2,cpus),('SIMD_ALL',3,cpus),('DIRECT_ALL',4,cpus),('DIRECT_PHYSICAL',4,physical),('DIRECT_ONE',4,physical[:1])]:
 safe();print('\n===',name,'threads=',len(ids),'===',flush=True)
 proc=sp.Popen(['./sustained',str(mode),str(sec),*map(str,ids)],stdout=sp.PIPE,text=True,bufsize=1)
 q=queue.Queue()
 def reader():
  for line in proc.stdout:q.put(line.strip())
  q.put(None)
 th=threading.Thread(target=reader,daemon=True);th.start();rates=[];loads=[];cores=[];sel=[];g0=cgstat();a=stat();t=time.monotonic();last=t;pt=ticks(proc.pid)
 try:
  while True:
   line=q.get(timeout=60)
   if line is None:break
   if line.startswith('READY'):a=stat();last=time.monotonic();pt=ticks(proc.pid)
   if line.startswith('SECOND'):
    safe();b=stat();now=time.monotonic();ct=ticks(proc.pid);pc=(ct-pt)/os.sysconf('SC_CLK_TCK')/(now-last);host=busy(a,b,'cpu');individual=[busy(a,b,'cpu'+str(c)) for c in ids];rate=float(re.search(r'rate=([\d.]+)',line)[1]);rates.append(rate);loads.append(host);cores.append(pc);sel.append(st.mean(individual));print(line+f' host_cpu={host:.1f}% process_cores={pc:.2f} selected_mean={st.mean(individual):.1f}% per_cpu='+','.join(f'{c}:{v:.0f}' for c,v in zip(ids,individual)),flush=True);a=b;last=now;pt=ct
   else:print(line,flush=True)
  if proc.wait()!=0:raise RuntimeError('benchmark failed')
 finally:
  if proc.poll() is None:proc.terminate();proc.wait()
 g1=cgstat();throttle=g1.get('nr_throttled',0)-g0.get('nr_throttled',0)
 results.append((name,len(ids),st.median(rates),st.median(loads),st.median(cores),st.median(sel),throttle))
print('\n=== SUMMARY ===\nmode threads median_rate host_CPU_pct process_cores selected_CPU_pct cgroup_throttled_delta')
for n,t,r,h,c,s,d in results:print(f'{n:18} {t:3} {r:10.3f} {h:7.2f} {c:7.2f} {s:7.2f} {d}')
print('Rate = MB/s for text modes; control = iterations/s. CPU usage is independently measured from /proc.')
PY
sed -i '/^ def_unused=0$/d' diagnose.py
cat > run_v3.sh <<'SH'
#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
python3 -u diagnose.py | tee report_v3.txt
SH
chmod +x run_v3.sh
python3 -m py_compile diagnose.py
printf 'Installed: %s/run_v3.sh\n' "$ROOT"
