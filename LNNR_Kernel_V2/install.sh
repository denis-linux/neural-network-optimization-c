#!/bin/bash
set -euo pipefail
ROOT=/root/lnnr-kernel-v2
mkdir -p "$ROOT"; cd "$ROOT"
cp /root/lnnr-fpu-lab/dot.S .
cat > main.c <<'C'
#include <linux/module.h>
#include <linux/vmalloc.h>
#include <linux/ktime.h>
#include <linux/sched.h>
#include <asm/fpu/api.h>
#include <asm/cpufeature.h>
extern u32 lab_dot(const u32 *,const u32 *,unsigned long);
static unsigned int kib=8,reps=1,tag=0;
module_param(kib,uint,0444);
module_param(reps,uint,0444);
module_param(tag,uint,0444);
static int __init test_init(void){
 unsigned long n,i,j,k,pass,chunk=1024; u32 *a,*b,r; u64 start,elapsed,sum=0;
 if(kib!=8&&kib!=256&&kib!=8192&&kib!=131072)return -EINVAL;
 if(!reps||reps>32768||((u64)kib*1024*reps)>268435456ULL)return -EINVAL;
 if(!boot_cpu_has(X86_FEATURE_AVX2)||!boot_cpu_has(X86_FEATURE_FMA))return -ENODEV;
 n=(unsigned long)kib*1024/8;
 a=vmalloc(n*sizeof(*a));b=vmalloc(n*sizeof(*b));
 if(!a||!b){vfree(a);vfree(b);return -ENOMEM;}
 for(i=0;i<n;i++){a[i]=0x3f800000;b[i]=0x40000000;}
 /* Warm all input pages using the same dot routine. */
 for(i=0;i<n;i+=chunk){
  kernel_fpu_begin();r=lab_dot(a+i,b+i,chunk);kernel_fpu_end();
  if(r!=0x45000000){vfree(a);vfree(b);return -EIO;}
  cond_resched();
 }
 start=ktime_get_ns();
 /* At most 32 dot products (256 KiB) per non-preemptible region. */
 for(i=0;i<(unsigned long)reps*(n/chunk);i+=32){
  kernel_fpu_begin();
  for(j=i;j<i+32&&j<(unsigned long)reps*(n/chunk);j++){
   k=(j%(n/chunk))*chunk;
   r=lab_dot(a+k,b+k,chunk);sum+=r;
  }
  kernel_fpu_end();
  cond_resched();
 }
 elapsed=ktime_get_ns()-start;
 pass=(sum==(u64)reps*(n/chunk)*0x45000000ULL);
 pr_info("lnnr_v2 tag=%u kib=%u reps=%u ns=%llu checksum=%llu ok=%lu\n",tag,kib,reps,(unsigned long long)elapsed,(unsigned long long)sum,pass);
 vfree(a);vfree(b);
 return pass?0:-EIO;
}
static void __exit test_exit(void){}
module_init(test_init);module_exit(test_exit);
MODULE_LICENSE("GPL");
C
cat > Makefile <<'MK'
obj-m += lnnr_v2.o
lnnr_v2-y := main.o dot.o
MK
cat > user.c <<'C'
#define _POSIX_C_SOURCE 200809L
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <sched.h>
extern uint32_t lab_dot(const uint32_t*,const uint32_t*,unsigned long);
static uint64_t ns(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return (uint64_t)t.tv_sec*1000000000+t.tv_nsec;}
int main(int argc,char**argv){
 if(argc!=3)return 1;
 unsigned long kib=strtoul(argv[1],0,10),reps=strtoul(argv[2],0,10);
 if((kib!=8&&kib!=256&&kib!=8192&&kib!=131072)||!reps||reps>32768||(uint64_t)kib*1024*reps>268435456ULL)return 1;
 unsigned long n=kib*1024/8,blocks=n/1024,total=blocks*reps;
 uint32_t *a=malloc(n*4),*b=malloc(n*4);
 if(!a||!b)return 1;
 for(unsigned long i=0;i<n;i++){a[i]=0x3f800000;b[i]=0x40000000;}
 for(unsigned long i=0;i<n;i+=1024)if(lab_dot(a+i,b+i,1024)!=0x45000000)return 2;
 uint64_t sum=0,start=ns();
 for(unsigned long i=0;i<total;i+=32)
  for(unsigned long j=i;j<i+32&&j<total;j++){
   unsigned long k=(j%blocks)*1024;
   sum+=lab_dot(a+k,b+k,1024);
  }
 uint64_t elapsed=ns()-start;
 int ok=sum==(uint64_t)total*0x45000000ULL;
 printf("ns=%llu checksum=%llu ok=%d\n",(unsigned long long)elapsed,(unsigned long long)sum,ok);
 free(a);free(b);return !ok;
}
C
gcc -O3 -Wall -Wextra user.c dot.S -o user-dot
make -C "/lib/modules/$(uname -r)/build" M="$PWD" modules
cat > run.py <<'PY'
import os,subprocess as sp,random,re,statistics as st,csv,time,glob
from pathlib import Path
os.chdir(Path(__file__).resolve().parent)
if os.geteuid()!=0:raise SystemExit("Run with sudo")
cpu=int(os.getenv("CPU","2")); rounds=int(os.getenv("ROUNDS","10"))
if not 1<=rounds<=30:raise SystemExit("ROUNDS must be 1..30")
if cpu not in os.sched_getaffinity(0):raise SystemExit("CPU not available")
def check(*args):
 return sp.check_output(args,text=True,stderr=sp.STDOUT,timeout=60)
def safe():
 for p in Path('/proc').glob('[0-9]*/comm'):
  try: name=p.read_text().strip()
  except OSError:continue
  if name in ('llama','llama-bench','llama-cli','llama-server'):raise RuntimeError('Active LLM: '+str(p))
 paths=glob.glob('/sys/devices/system/edac/mc/mc*/[cu]e_count')
 if not paths or any(int(Path(p).read_text()) for p in paths):raise RuntimeError('ECC check failed')
 if int(re.search(r'HardwareCorrupted:\s+(\d+)',Path('/proc/meminfo').read_text())[1]):raise RuntimeError('HardwareCorrupted nonzero')
safe()
if Path('/sys/module/lnnr_v2').exists():raise SystemExit('Unload lnnr_v2 first')
print('CPU',cpu,'SMT siblings',Path(f'/sys/devices/system/cpu/cpu{cpu}/topology/thread_siblings_list').read_text().strip(),flush=True)
rng=random.Random(42)
out=Path('results')/time.strftime('%Y%m%d-%H%M%S');out.mkdir(parents=True)
(out/'system.txt').write_text(check('lscpu')+check('uname','-a'))
modes=['USER','PINNED','RT','KERNEL']
rows=[]
def one(mode,kib,reps,tag):
 args=['./user-dot',str(kib),str(reps)]
 if mode=='PINNED':args=['taskset','-c',str(cpu)]+args
 if mode=='RT':args=['taskset','-c',str(cpu),'chrt','-r','1']+args
 if mode=='KERNEL':
  try:
   check('taskset','-c',str(cpu),'insmod','./lnnr_v2.ko',f'kib={kib}',f'reps={reps}',f'tag={tag}')
   log=check('dmesg')
   lines=[l for l in log.splitlines() if f'lnnr_v2 tag={tag} ' in l]
   if not lines:raise RuntimeError('Kernel result missing')
   result=lines[-1]
  finally:
   if Path('/sys/module/lnnr_v2').exists():check('rmmod','lnnr_v2')
 else:result=check(*args)
 m=re.search(r'ns=(\d+) checksum=(\d+) ok=1\b',result)
 if not m:raise RuntimeError('Wrong result: '+result)
 ns=int(m[1]); expected=(kib*1024//8192)*reps*0x45000000
 if int(m[2])!=expected:raise RuntimeError('Checksum mismatch')
 return ns
# 256 MiB logical reads per trial; no large nonpreemptible region.
tag=int(time.time())%1000000000
with (out/'raw.csv').open('w',newline='') as f:
 w=csv.writer(f);w.writerow(['kib','round','mode','ns','gflops'])
 for kib in (8,256,8192,131072):
  reps=262144//kib
  for r in range(rounds):
   order=modes.copy();rng.shuffle(order)
   for mode in order:
    safe();tag+=1
    ns=one(mode,kib,reps,tag)
    safe()
    rate=(kib*1024//4)*reps/ns
    row=(kib,r+1,mode,ns,rate)
    rows.append(row);w.writerow(row);f.flush()
    print(f'{kib:6} KiB {r+1:2} {mode:7} {rate:8.3f} GFLOPS',flush=True)
lines=['KiB MODE median_GFLOPS min_GFLOPS max_GFLOPS median_ns stdev_GFLOPS kernel/pinned']
for kib in (8,256,8192,131072):
 groups={m:[r for r in rows if r[0]==kib and r[2]==m] for m in modes}
 med={m:st.median(r[4] for r in g) for m,g in groups.items()}
 for m,g in groups.items():
  v=[r[4] for r in g]
  lines.append(f'{kib:6} {m:7} {med[m]:10.3f} {min(v):10.3f} {max(v):10.3f} {st.median(r[3] for r in g):12.0f} {st.pstdev(v):10.3f} {med["KERNEL"]/med["PINNED"]:.4f}' )
result='\n'.join(lines)
(out/'summary.txt').write_text(result+'\n')
print(result);print('Report:',out)
PY
python3 -m py_compile run.py
echo "Installed $ROOT"
echo "Run: sudo python3 $ROOT/run.py"
