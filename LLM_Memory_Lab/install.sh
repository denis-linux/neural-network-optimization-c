#!/usr/bin/env bash
set -euo pipefail
ROOT="${MEMLAB_DIR:-$HOME/llm-memory-lab}"
[ "$(uname -s)" = Linux ] || { echo 'Linux required'; exit 1; }
mkdir -p "$ROOT"; cd "$ROOT"
missing=0
for c in git cmake cc c++ python3 curl; do command -v "$c" >/dev/null || { echo "Missing: $c"; missing=1; }; done
if [ "$missing" = 1 ]; then
 echo 'Debian/Ubuntu: sudo apt-get install build-essential cmake git curl python3 numactl linux-perf'
 exit 1
fi
mkdir -p models results
if [ ! -d llama.cpp/.git ]; then
 git clone --depth 1 --branch b5124 https://github.com/ggml-org/llama.cpp.git
fi
cmake -S llama.cpp -B llama.cpp/build -DCMAKE_BUILD_TYPE=Release -DGGML_NATIVE=ON -DGGML_CUDA=OFF -DGGML_METAL=OFF -DGGML_BLAS=OFF -DLLAMA_CURL=OFF -DLLAMA_BUILD_TESTS=OFF -DLLAMA_BUILD_EXAMPLES=ON
cmake --build llama.cpp/build --target llama-bench -j "${BUILD_JOBS:-4}"
cat > ram.c <<'C'
#define _GNU_SOURCE
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <pthread.h>
#include <sys/mman.h>
#include <time.h>
#include <sched.h>
#include <string.h>
#include <errno.h>
#include <unistd.h>
typedef struct {uint64_t *a;size_t n;int cpu;uint64_t sum;} job;
static pthread_barrier_t barrier;
static int reps,bindcpu;
static void *worker(void *v){
 job *j=v;
 if(bindcpu){cpu_set_t s;CPU_ZERO(&s);CPU_SET(j->cpu,&s);if(pthread_setaffinity_np(pthread_self(),sizeof s,&s))abort();}
 for(size_t i=0;i<j->n;i++)j->a[i]=(uint64_t)i+1;
 pthread_barrier_wait(&barrier);
 pthread_barrier_wait(&barrier);
 uint64_t sum=0;
 for(int k=0;k<reps;k++){
  /* Compiler barrier prevents hoisting repeated read-only scans. */
  __asm__ __volatile__(""::"r"(j->a):"memory");
  for(size_t i=0;i<j->n;i++)sum+=j->a[i];
 }
 j->sum=sum;
 pthread_barrier_wait(&barrier);return NULL;
}
static double now(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return t.tv_sec+t.tv_nsec/1e9;}
int main(int argc,char **argv){
 if(argc!=6)return 2;
 int nt=atoi(argv[1]);size_t mb=strtoull(argv[2],0,10);reps=atoi(argv[3]);int huge=atoi(argv[4]);bindcpu=atoi(argv[5]);
 if(nt<1||nt>CPU_SETSIZE||mb<1||mb>16384||reps<1)return 2;
 cpu_set_t allowed;if(sched_getaffinity(0,sizeof allowed,&allowed))return 2;
 int cpus[CPU_SETSIZE],nc=0;for(int i=0;i<CPU_SETSIZE;i++)if(CPU_ISSET(i,&allowed))cpus[nc++]=i;
 if(nt>nc)return 2;
 size_t per=(mb*1048576ULL/nt/4096)*4096,bytes=per*nt;
 if(!per)return 2;
 uint64_t *a=mmap(NULL,bytes,PROT_READ|PROT_WRITE,MAP_PRIVATE|MAP_ANONYMOUS,-1,0);if(a==MAP_FAILED){perror("mmap");return 2;}
 int adv=madvise(a,bytes,huge?MADV_HUGEPAGE:MADV_NOHUGEPAGE);
 pthread_t *th=calloc(nt,sizeof *th);job *j=calloc(nt,sizeof *j);if(!th||!j)return 2;
 pthread_barrier_init(&barrier,NULL,nt+1);
 for(int i=0;i<nt;i++){j[i]=(job){a+i*per/8,per/8,cpus[i],0};if(pthread_create(&th[i],NULL,worker,&j[i]))abort();}
 pthread_barrier_wait(&barrier);
 /* Report actual anonymous huge-page allocation in this mapping. */
 unsigned long long ah=0;FILE*f=fopen("/proc/self/smaps","r");char line[512];int match=0;
 if(f){while(fgets(line,sizeof line,f)){unsigned long x,y;if(sscanf(line,"%lx-%lx",&x,&y)==2)match=(x<(unsigned long)a+bytes&&y>(unsigned long)a);else if(match&&sscanf(line,"AnonHugePages: %llu kB",&ah)==1)break;}fclose(f);}
 double t=now();pthread_barrier_wait(&barrier);pthread_barrier_wait(&barrier);double elapsed=now()-t;
 uint64_t sum=0;for(int i=0;i<nt;i++){pthread_join(th[i],NULL);sum+=j[i].sum;}
 printf("{\"threads\":%d,\"bytes\":%zu,\"reps\":%d,\"huge_requested\":%d,\"madvise_rc\":%d,\"anon_huge_kib\":%llu,\"pinned\":%d,\"seconds\":%.9f,\"read_GBps\":%.6f,\"checksum\":%llu}\n",nt,bytes,reps,huge,adv,ah,bindcpu,elapsed,bytes*(double)reps/elapsed/1e9,(unsigned long long)sum);
 munmap(a,bytes);free(th);free(j);return 0;
}
C
cc -std=c11 -O3 -march=native -pthread -Wall -Wextra ram.c -o ram
cat > run.py <<'PY'
import os,sys,json,subprocess,shutil,time,hashlib,statistics,random
from pathlib import Path
ROOT=Path(__file__).resolve().parent
os.chdir(ROOT)
OUT=ROOT/'results'
OUT.mkdir(exist_ok=True)
def cmd(args):
    p=subprocess.run(args,text=True,capture_output=True)
    return dict(rc=p.returncode,stdout=p.stdout,stderr=p.stderr)
def read(p):
    try:return Path(p).read_text().strip()
    except OSError:return None
def topology():
    allowed=sorted(os.sched_getaffinity(0))
    cores={}
    for c in allowed:
        base=Path('/sys/devices/system/cpu/cpu%d/topology'%c)
        key=(read(base/'physical_package_id'),read(base/'core_id'))
        if None in key:key=('unknown',str(c))
        cores.setdefault(key,c)
    return allowed,list(cores.values())
def main():
    allowed,physical=topology()
    threads=sorted(set([1, min(2,len(allowed)),min(4,len(allowed)),min(8,len(allowed)),min(16,len(allowed)),len(physical),len(allowed)]))
    if os.environ.get('THREAD_LIST'):threads=sorted(set(int(x) for x in os.environ['THREAD_LIST'].split(',')))
    if any(t<1 or t>len(allowed) for t in threads):raise ValueError('Invalid THREAD_LIST')
    model=Path(os.environ.get('MODEL',str(ROOT/'models/qwen2.5-7b-instruct-q4_k_m.gguf'))).expanduser().resolve()
    if not model.is_file():raise RuntimeError('Model not found: '+str(model))
    bench=ROOT/'llama.cpp/build/bin/llama-bench'
    meta={'uname':cmd(['uname','-a']),'lscpu':cmd(['lscpu']),'meminfo':read('/proc/meminfo'),'allowed_cpus':allowed,'physical_representatives':physical,'thp':read('/sys/kernel/mm/transparent_hugepage/enabled'),'numa_balancing':read('/proc/sys/kernel/numa_balancing'),'perf_event_paranoid':read('/proc/sys/kernel/perf_event_paranoid'),'commit':cmd(['git','-C','llama.cpp','rev-parse','HEAD']),'model':str(model),'model_bytes':model.stat().st_size,'numactl':cmd(['numactl','--hardware']) if shutil.which('numactl') else None}
    report={'metadata':meta,'ram':[],'llm':[],'perf':None}
    def save(): (OUT/'report.json').write_text(json.dumps(report,indent=2))
    save()
    mb=int(os.environ.get('RAM_MB','1024'))
    repeat=int(os.environ.get('RAM_REPS','5'))
    for t in threads:
        for huge in (0,1):
            samples=[]
            for rep in range(3):
                r=cmd(['./ram',str(t),str(mb),str(repeat),str(huge),'1'])
                if r['rc']:raise RuntimeError(str(r))
                samples.append(json.loads(r['stdout']))
            row=dict(threads=t,huge_requested=huge,median_GBps=statistics.median(s['read_GBps'] for s in samples),samples=samples)
            report['ram'].append(row);print('RAM',json.dumps(row),flush=True);save()
    pp=int(os.environ.get('PP','128'));tg=int(os.environ.get('TG','32'));reps=int(os.environ.get('REPS','3'))
    if min(pp,tg,reps)<1:raise ValueError('Positive benchmark sizes required')
    def run(name,t,mmap,prefix=()):
        args=[*prefix,str(bench),'-m',str(model),'-ngl','0','-t',str(t),'-p',str(pp),'-n',str(tg),'-r',str(reps),'-mmp',str(mmap),'-o','json']
        start=time.monotonic();r=cmd(args);elapsed=time.monotonic()-start
        (OUT/(name+'.stderr')).write_text(r['stderr'])
        row=dict(name=name,threads=t,mmap=mmap,command=args,wall_seconds=elapsed,rc=r['rc'])
        try:
            if r['rc']:raise ValueError('nonzero exit')
            data=json.loads(r['stdout'])
            if not isinstance(data,list):raise ValueError('unexpected JSON')
            row['tests']=data
            row['pp_tps']=next(x['avg_ts'] for x in data if x['n_prompt']==pp and x['n_gen']==0)
            row['tg_tps']=next(x['avg_ts'] for x in data if x['n_gen']==tg and x['n_prompt']==0)
        except (ValueError,KeyError,StopIteration,TypeError) as e:
            row['error']=str(e);row['stdout']=r['stdout'][:4000]
        report['llm'].append(row);save()
        print('LLM',json.dumps({k:v for k,v in row.items() if k not in ('tests','command')}),flush=True)
        return row
    # Warm file cache, not a cold-start comparison.
    with model.open('rb') as f:
        while f.read(8*1024*1024):pass
    for t in threads:run('threads_%d'%t,t,1)
    good=[r for r in report['llm'] if 'tg_tps' in r]
    if not good:raise RuntimeError('All llama-bench runs failed; inspect results/*.stderr')
    best=max(good,key=lambda r:r['tg_tps']);t=best['threads']
    run('best_mmap_repeat',t,1)
    run('best_no_mmap',t,0)
    if shutil.which('taskset') and t<=len(physical):
        run('best_physical_pin',t,1,['taskset','-c',','.join(map(str,physical[:t]))])
    nodes=sorted(Path('/sys/devices/system/node').glob('node[0-9]*'))
    if shutil.which('numactl') and len(nodes)>1:
        run('numa_interleave',t,0,['numactl','--interleave=all'])
        for node in nodes:
            cp=read(node/'cpulist')
            if cp:run('numa_local_'+node.name,t,0,['numactl','--cpunodebind='+node.name[4:],'--membind='+node.name[4:]])
    if shutil.which('perf'):
        args=['perf','stat','-x',';','-e','cycles,instructions,cache-references,cache-misses,context-switches,cpu-migrations,page-faults,dTLB-loads,dTLB-load-misses','--',str(bench),'-m',str(model),'-ngl','0','-t',str(t),'-p','0','-n',str(tg),'-r','1','-mmp','1','-o','json']
        report['perf']=cmd(args);(OUT/'perf.txt').write_text(report['perf']['stderr']);save()
    print('\n=== SUMMARY ===')
    for r in report['llm']:
        if 'tg_tps' in r:print('%-25s PP %9.2f tok/s TG %9.2f tok/s'%(r['name'],r['pp_tps'],r['tg_tps']))
        else:print(r['name'],'SKIPPED/FAILED',r.get('error'))
    bw=max(x['median_GBps'] for x in report['ram'])
    print('Peak synthetic read GB/s:',bw)
    print('Rough bandwidth reference tok/s (whole GGUF file per token):',bw*1e9/model.stat().st_size)
    print('This reference is not measured DRAM traffic or a strict bound.')
    print('Perf available:',bool(report['perf'] and report['perf']['rc']==0))
    print('Report:',OUT/'report.json')
if __name__=='__main__':main()
PY
cat > run.sh <<'START'
#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
exec python3 run.py "$@"
START
chmod +x run.sh
python3 -m py_compile run.py
./ram 1 32 2 0 1
if [ -z "${MODEL:-}" ] && [ ! -s models/qwen2.5-7b-instruct-q4_k_m.gguf ]; then
 curl -fL --retry 5 -C - 'https://huggingface.co/bartowski/Qwen2.5-7B-Instruct-GGUF/resolve/main/Qwen2.5-7B-Instruct-Q4_K_M.gguf' -o models/qwen2.5-7b-instruct-q4_k_m.gguf.part
 mv models/qwen2.5-7b-instruct-q4_k_m.gguf.part models/qwen2.5-7b-instruct-q4_k_m.gguf
fi
./run.sh
