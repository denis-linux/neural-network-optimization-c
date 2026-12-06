#!/bin/bash
set -euo pipefail
D=/root/lnnr-kernel-v3
mkdir -p "$D"; cd "$D"
cp /root/lnnr-fpu-lab/dot.S .
cat > api.h <<'C'
#ifndef LAB_API_H
#define LAB_API_H
#ifdef __KERNEL__
#include <linux/types.h>
#include <linux/ioctl.h>
#else
#include <linux/types.h>
#include <sys/ioctl.h>
#endif
#define N 1024
#define ROWS 2048
#define BATCH 8
#define WBYTES (ROWS*N*4UL)
#define XOFF WBYTES
#define YOFF (XOFF+N*4UL)
#define SIZE (YOFF+ROWS*4UL)
struct req { __u32 first,count,kind,reserved; __u64 w,x,y; };
#define LAB_NOP _IO('L',0)
#define LAB_MAP _IOW('L',1,struct req)
#define LAB_COPY _IOW('L',2,struct req)
#endif
C
cat > main.c <<'C'
#include <linux/module.h>
#include <linux/miscdevice.h>
#include <linux/fs.h>
#include <linux/mm.h>
#include <linux/vmalloc.h>
#include <linux/uaccess.h>
#include <linux/slab.h>
#include <linux/sched.h>
#include <asm/fpu/api.h>
#include <asm/cpufeature.h>
#include "api.h"
extern u32 lab_dot(const u32 *,const u32 *,unsigned long);
static u32 dot8(const signed char *a,const signed char *b){
 int sum=0,i; for(i=0;i<N;i++)sum+=(int)a[i]*b[i];return (u32)sum;
}
static int lab_open(struct inode *i,struct file *f){
 f->private_data=vmalloc_user(PAGE_ALIGN(SIZE));return f->private_data?0:-ENOMEM;
}
static int lab_release(struct inode *i,struct file *f){vfree(f->private_data);return 0;}
static int lab_mmap(struct file *f,struct vm_area_struct *v){
 if(v->vm_pgoff||v->vm_end-v->vm_start!=PAGE_ALIGN(SIZE))return -EINVAL;
 return remap_vmalloc_range(v,f->private_data,0);
}
static long lab_ioctl(struct file *f,unsigned int cmd,unsigned long arg){
 struct req q; u32 *w,*x,*y; unsigned int j,stride; void *tmp=NULL; long rc=0;
 if(cmd==LAB_NOP)return 0;
 if(cmd!=LAB_MAP&&cmd!=LAB_COPY)return -ENOTTY;
 if(copy_from_user(&q,(void __user *)arg,sizeof(q)))return -EFAULT;
 if(!q.count||q.count>BATCH||q.first>=ROWS||q.count>ROWS-q.first||q.kind>1)return -EINVAL;
 stride=q.kind?N:N*4;
 if(cmd==LAB_MAP){
  w=(u32 *)((char *)f->private_data+q.first*stride);
  x=(u32 *)((char *)f->private_data+XOFF);
  y=(u32 *)((char *)f->private_data+YOFF)+q.first;
 }else{
  tmp=kmalloc(q.count*stride+N*4+BATCH*4,GFP_KERNEL);
  if(!tmp)return -ENOMEM;
  w=tmp;x=(u32 *)((char *)tmp+q.count*stride);y=x+N;
  if(copy_from_user(w,u64_to_user_ptr(q.w),q.count*stride)||
     copy_from_user(x,u64_to_user_ptr(q.x),stride)){rc=-EFAULT;goto done;}
 }
 if(!q.kind){
  kernel_fpu_begin();
  for(j=0;j<q.count;j++)WRITE_ONCE(y[j],lab_dot(w+j*N,x,N));
  kernel_fpu_end();
 }else for(j=0;j<q.count;j++)WRITE_ONCE(y[j],dot8((signed char *)w+j*N,(signed char *)x));
 if(cmd==LAB_COPY&&copy_to_user(u64_to_user_ptr(q.y),y,q.count*4))rc=-EFAULT;
done:kfree(tmp);return rc;
}
static const struct file_operations ops={.owner=THIS_MODULE,.open=lab_open,.release=lab_release,.mmap=lab_mmap,.unlocked_ioctl=lab_ioctl,.llseek=no_llseek};
static struct miscdevice dev={.minor=MISC_DYNAMIC_MINOR,.name="lnnr_v3",.fops=&ops,.mode=0600};
static int __init init_lab(void){
 if(!boot_cpu_has(X86_FEATURE_AVX2)||!boot_cpu_has(X86_FEATURE_FMA))return -ENODEV;
 return misc_register(&dev);
}
static void __exit exit_lab(void){misc_deregister(&dev);}
module_init(init_lab);module_exit(exit_lab);MODULE_LICENSE("GPL");
C
cat > Makefile <<'MK'
obj-m += lnnr_v3.o
lnnr_v3-y := main.o dot.o
MK
cat > bench.c <<'C'
#define _GNU_SOURCE
#include "api.h"
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <unistd.h>
#include <fcntl.h>
#include <pthread.h>
#include <sched.h>
#include <time.h>
#include <sys/mman.h>
#include <sys/resource.h>
#include <errno.h>
extern uint32_t lab_dot(const uint32_t*,const uint32_t*,unsigned long);
static uint32_t dot8(const signed char*a,const signed char*b){int sum=0;for(int i=0;i<N;i++)sum+=(int)a[i]*b[i];return (uint32_t)sum;}
static int fd,mode,kind,threads,reps=10,cpus[18];
static unsigned char *mem;static uint32_t *ref;
static pthread_barrier_t barrier;
static long vcs[18],ics[18];static int errors[18];
static uint64_t ns(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return (uint64_t)t.tv_sec*1000000000+t.tv_nsec;}
static void *worker(void *p){
 long id=(long)p;cpu_set_t set;CPU_ZERO(&set);CPU_SET(cpus[id],&set);
 if(pthread_setaffinity_np(pthread_self(),sizeof(set),&set))errors[id]=1;
 unsigned stride=kind?N:N*4,lo=ROWS*id/threads,hi=ROWS*(id+1)/threads;
 uint32_t *y=(uint32_t *)(mem+YOFF);
 struct rusage a,b;
 pthread_barrier_wait(&barrier);
 getrusage(RUSAGE_THREAD,&a);
 for(int r=0;r<reps;r++)for(unsigned i=lo;i<hi;){
  unsigned n=hi-i;if(n>BATCH)n=BATCH;
  if(mode==0){
   for(unsigned j=i;j<i+n;j++)y[j]=kind?dot8((signed char *)mem+j*stride,(signed char *)mem+XOFF):lab_dot((uint32_t *)(mem+j*stride),(uint32_t *)(mem+XOFF),N);
  }else{
   struct req q={.first=i,.count=n,.kind=kind,.w=(uintptr_t)(mem+i*stride),.x=(uintptr_t)(mem+XOFF),.y=(uintptr_t)(y+i)};
   if(ioctl(fd,mode==1?LAB_MAP:LAB_COPY,&q)){errors[id]=1;break;}
  }
  i+=n;
 }
 getrusage(RUSAGE_THREAD,&b);vcs[id]=b.ru_nvcsw-a.ru_nvcsw;ics[id]=b.ru_nivcsw-a.ru_nivcsw;
 pthread_barrier_wait(&barrier);return NULL;
}
static void fail(const char*s){perror(s);exit(1);}
int main(int argc,char **argv){
 if(argc<5)return 1;
 mode=atoi(argv[1]);kind=atoi(argv[2]);threads=argc-4;
 if(mode<0||mode>2||kind<0||kind>1||threads<1||threads>18)return 1;
 for(int i=0;i<threads;i++){cpus[i]=atoi(argv[i+4]);if(cpus[i]<0||cpus[i]>=CPU_SETSIZE)return 1;}
 fd=open("/dev/lnnr_v3",O_RDWR);if(fd<0)fail("open");
 size_t len=(SIZE+sysconf(_SC_PAGESIZE)-1)&~(sysconf(_SC_PAGESIZE)-1);
 uint64_t t=ns();mem=mmap(NULL,len,PROT_READ|PROT_WRITE,MAP_SHARED,fd,0);uint64_t map_ns=ns()-t;
 if(mem==MAP_FAILED)fail("mmap");
 unsigned stride=kind?N:N*4;
 if(kind){
  for(unsigned i=0;i<ROWS*N;i++)mem[i]=(signed char)((int)(i%127)-63);
  for(unsigned i=0;i<N;i++)mem[XOFF+i]=(signed char)((int)(i%31)-15);
 }else{
  float *w=(float *)mem,*x=(float *)(mem+XOFF);
  for(unsigned i=0;i<ROWS*N;i++)w[i]=((int)(i%127)-63)/128.0f;
  for(unsigned i=0;i<N;i++)x[i]=((int)(i%31)-15)/32.0f;
  if(strcmp(argv[3],"-")){
   FILE*f=fopen(argv[3],"rb");if(!f)fail("weights");
   if(fread(w,4,ROWS*N,f)!=ROWS*N)return 2;
   fclose(f);
  }
 }
 ref=malloc(ROWS*4);if(!ref)return 2;
 for(unsigned i=0;i<ROWS;i++)ref[i]=kind?dot8((signed char *)mem+i*stride,(signed char *)mem+XOFF):lab_dot((uint32_t *)(mem+i*stride),(uint32_t *)(mem+XOFF),N);
 t=ns();for(int i=0;i<10000;i++)if(ioctl(fd,LAB_NOP))fail("nop");uint64_t nop=(ns()-t)/10000;
 pthread_t th[18];pthread_barrier_init(&barrier,NULL,threads+1);
 for(long i=0;i<threads;i++)if(pthread_create(&th[i],NULL,worker,(void*)i))fail("pthread");
 t=ns();pthread_barrier_wait(&barrier);pthread_barrier_wait(&barrier);uint64_t elapsed=ns()-t;
 long v=0,iv=0;for(int i=0;i<threads;i++){pthread_join(th[i],NULL);if(errors[i])return 3;v+=vcs[i];iv+=ics[i];}
 int ok=!memcmp(ref,mem+YOFF,ROWS*4);
 printf("mode=%d kind=%d threads=%d ns=%llu GOPS=%.6f mmap_ns=%llu nop_ns=%llu voluntary=%ld involuntary=%ld ok=%d\n",mode,kind,threads,(unsigned long long)elapsed,2.0*ROWS*N*reps/elapsed,(unsigned long long)map_ns,(unsigned long long)nop,v,iv,ok);
 munmap(mem,len);close(fd);free(ref);return !ok;
}
C
# User and kernel scalar INT8 use no vectorization; FP32 shares dot.S.
gcc -O3 -fno-tree-vectorize -pthread -Wall -Wextra bench.c dot.S -o bench
# Kernel normally disables SIMD; disable auto-vectorization explicitly.
echo 'ccflags-y += -fno-tree-vectorize' >> Makefile
make -C "/lib/modules/$(uname -r)/build" M="$PWD" modules
cat > run.py <<'PY'
import os,subprocess as sp,statistics as st,random,glob,re,time,csv
from pathlib import Path
os.chdir(Path(__file__).resolve().parent)
def safe():
 for p in Path('/proc').glob('[0-9]*/comm'):
  try:n=p.read_text().strip()
  except OSError:continue
  if n in ('llama','llama-bench','llama-cli','llama-server'):raise RuntimeError('Active LLM: '+str(p))
 p=glob.glob('/sys/devices/system/edac/mc/mc*/[cu]e_count')
 if not p or any(int(Path(x).read_text()) for x in p):raise RuntimeError('ECC check failed')
 if int(re.search(r'HardwareCorrupted:\s+(\d+)',Path('/proc/meminfo').read_text())[1]):raise RuntimeError('HardwareCorrupted')
def run(*a):return sp.check_output(a,text=True,stderr=sp.STDOUT,timeout=60)
def snapshot(cpus):
 ids=set(cpus)
 for c in cpus:
  for part in Path(f'/sys/devices/system/cpu/cpu{c}/topology/thread_siblings_list').read_text().strip().split(','):
   ends=part.split('-');ids.update(range(int(ends[0]),int(ends[-1])+1))
 stats={}
 for l in Path('/proc/stat').read_text().splitlines():
  a=l.split()
  if a[0].startswith('cpu') and a[0][3:].isdigit() and int(a[0][3:]) in ids:
   v=list(map(int,a[1:9]));stats[int(a[0][3:])]=[sum(v),v[3]+v[4]]
 freq={c:Path(f'/sys/devices/system/cpu/cpu{c}/cpufreq/scaling_cur_freq').read_text().strip() if Path(f'/sys/devices/system/cpu/cpu{c}/cpufreq/scaling_cur_freq').exists() else 'NA' for c in ids}
 return stats,freq
safe()
if Path('/sys/module/lnnr_v3').exists():raise SystemExit('Unload existing lnnr_v3 first')
cpus=[];seen=set()
for c in sorted(os.sched_getaffinity(0)):
 p=Path(f'/sys/devices/system/cpu/cpu{c}/topology')
 key=((p/'physical_package_id').read_text(),(p/'core_id').read_text())
 if key not in seen:seen.add(key);cpus.append(c)
cpus=cpus[:18]
rounds=int(os.getenv('ROUNDS','5'))
if not 1<=rounds<=20:raise SystemExit('ROUNDS 1..20')
weights=os.getenv('WEIGHTS','-')
if weights!='-':weights=str(Path(weights).resolve())
out=Path('results')/time.strftime('%Y%m%d-%H%M%S');out.mkdir(parents=True)
(out/'system.txt').write_text(run('lscpu')+run('uname','-a')+'\nCPUs '+str(cpus)+'\nweights '+weights)
rng=random.Random(42);rows=[]
try:
 run('insmod','./lnnr_v3.ko')
 with (out/'raw.csv').open('w',newline='') as f,(out/'telemetry.txt').open('w') as log:
  fields=['dataset','kind','threads','mode','round','ns','GOPS','mmap_ns','nop_ns','voluntary','involuntary','ok']
  w=csv.DictWriter(f,fieldnames=fields);w.writeheader()
  for dataset,kind,weight in [('synthetic',0,'-'),('synthetic',1,'-')]+([('gguf_dequant_fp32',0,weights)] if weights!='-' else []):
   for t in sorted(set(min(x,len(cpus)) for x in (1,2,4,8,12,18))):
    for r in range(rounds):
     modes=[0,1,2];rng.shuffle(modes)
     for mode in modes:
      safe();before=snapshot(cpus[:t])
      line=run('./bench',str(mode),str(kind),weight,*map(str,cpus[:t])).strip()
      after=snapshot(cpus[:t]);safe()
      d=dict(re.findall(r'(\w+)=([\d.]+)',line));d.update(dataset=dataset,round=r+1)
      if d.get('ok')!='1':raise RuntimeError(line)
      w.writerow(d);f.flush();rows.append(d)
      log.write(f'{dataset} {kind} {t} {mode} {r+1} {before} {after}\n');log.flush()
      print(dataset,line,flush=True)
finally:
 if Path('/sys/module/lnnr_v3').exists():run('rmmod','lnnr_v3')
lines=['dataset kind threads mode median_GOPS median_ns median_nop_ns median_involuntary']
for key in sorted({(x['dataset'],x['kind'],x['threads'],x['mode']) for x in rows},key=lambda k:(k[0],int(k[1]),int(k[2]),int(k[3]))):
 g=[x for x in rows if (x['dataset'],x['kind'],x['threads'],x['mode'])==key]
 lines.append(' '.join(key)+' '+' '.join(f'{st.median(float(x[k]) for x in g):.3f}' for k in ('GOPS','ns','nop_ns','involuntary')))
(out/'summary.txt').write_text('\n'.join(lines)+'\n');print('\n'.join(lines));print(out)
PY
cat > extract.py <<'PY'
# Optional real weights: dequantize a slice of Q5_K tensor with upstream GGUF Python.
import sys
from pathlib import Path
import numpy as np
from gguf import GGUFReader, GGMLQuantizationType, dequantize
r=GGUFReader(sys.argv[1])
for t in r.tensors:
 if t.tensor_type!=GGMLQuantizationType.Q5_K or len(t.shape)!=2:continue
 width,height=map(int,t.shape)
 if width<1024 or height<2048:continue
 raw=np.asarray(t.data).reshape(height,-1)[:2048]
 a=dequantize(raw,t.tensor_type)
 a=np.ascontiguousarray(a[:,:1024],dtype='<f4')
 assert a.shape==(2048,1024)
 a.tofile(sys.argv[2])
 print('Extracted',t.name,'shape',t.shape,'slice',a.shape,'type',t.tensor_type)
 break
else:raise SystemExit('No suitable Q5_K tensor in this shard')
PY
python3 -m py_compile run.py extract.py
echo "Installed $D"
