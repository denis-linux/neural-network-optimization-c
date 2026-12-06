#!/bin/bash
set -euo pipefail
ROOT=/root/lnnr-fpu-lab
mkdir -p "$ROOT"; cd "$ROOT"
cat > run.sh <<'SH'
#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
SRC=/root/llm-memory-lab/llama.cpp
MODEL=/root/llm-hybrid-lab/models/Qwen2.5-72B-Instruct-Q5_K_M-00001-of-00002.gguf
OUT="$PWD/results/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$OUT"
exec > >(tee "$OUT/summary.txt") 2>&1
export LC_ALL=C
unset OMP_WAIT_POLICY GOMP_SPINCOUNT OMP_PROC_BIND OMP_PLACES
export OPENBLAS_NUM_THREADS=1
ecc() {
 local f
 for f in /sys/devices/system/edac/mc/mc*/{ce_count,ue_count}; do
  [[ -r "$f" && "$(cat "$f")" == 0 ]] || return 1
 done
 [[ "$(awk '/HardwareCorrupted:/{print $2}' /proc/meminfo)" == 0 ]]
}
ecc || { echo 'ECC check failed'; exit 1; }
git -C "$SRC" rev-parse HEAD
uname -a
lscpu
free -h
perf list > "$OUT/events.txt"
for mode in native blas noomp; do
 b="$PWD/build-$mode"
 blas=OFF; omp=ON
 [[ "$mode" != blas ]] || blas=ON
 [[ "$mode" != noomp ]] || omp=OFF
 cmake -S "$SRC" -B "$b" -DCMAKE_BUILD_TYPE=Release -DGGML_NATIVE=ON -DGGML_BLAS="$blas" -DGGML_BLAS_VENDOR=OpenBLAS -DGGML_OPENMP="$omp" -DGGML_VULKAN=OFF -DGGML_CUDA=OFF -DLLAMA_CURL=OFF -DLLAMA_BUILD_TESTS=OFF -DLLAMA_BUILD_EXAMPLES=ON > "$OUT/build-$mode.log" 2>&1
 cmake --build "$b" --target llama-bench -j 4 >> "$OUT/build-$mode.log" 2>&1
 grep -E '^GGML_(BLAS|OPENMP|VULKAN|NATIVE):' "$b/CMakeCache.txt"
done
# Same prompt/decode length, model, batch and repetitions across all builds.
# Full-process PMU counts include model initialization; benchmark rates do not.
for t in 8 18 36; do
 for mode in native blas noomp; do
  for policy in default passive; do
   [[ "$mode" != noomp || "$policy" == default ]] || continue
   unset OMP_WAIT_POLICY GOMP_SPINCOUNT
   if [[ "$policy" == passive ]]; then export OMP_WAIT_POLICY=PASSIVE GOMP_SPINCOUNT=0; fi
   name="$mode-$t-$policy"
   echo "=== $name ==="
   ecc || exit 1
   timeout 600 perf stat -o "$OUT/$name.perf" -e cycles,instructions,context-switches,cpu-migrations,cache-misses \
    "$PWD/build-$mode/bin/llama-bench" -m "$MODEL" -ngl 0 -t "$t" -p 32 -n 8 -r 3 -b 64 -o md > "$OUT/$name.log" 2>&1 &
   pid=$!
   while kill -0 "$pid" 2>/dev/null; do
    if ! ecc; then kill "$pid" 2>/dev/null || true; wait "$pid" || true; echo 'ECC ERROR STOP'; exit 1; fi
    sleep 2
   done
   rc=0; wait "$pid" || rc=$?
   cat "$OUT/$name.log" "$OUT/$name.perf"
   echo "exit=$rc"
   ecc || exit 1
  done
 done
done
echo "=== COMPLETE $OUT ==="
SH
chmod +x run.sh
# Matched SIMD test: the same assembly is linked in user and kernel space.
# Integer bit representation of 1.0f and 2.0f; no FP code in module control unit.
cat > dot.S <<'ASM'
.text
.globl lab_dot
.type lab_dot,@function
lab_dot:
.cfi_startproc
 vxorps %ymm0,%ymm0,%ymm0
 vxorps %ymm1,%ymm1,%ymm1
 vxorps %ymm2,%ymm2,%ymm2
 vxorps %ymm3,%ymm3,%ymm3
 xor %eax,%eax
1:
 vmovups (%rdi,%rax,4),%ymm4
 vfmadd231ps (%rsi,%rax,4),%ymm4,%ymm0
 vmovups 32(%rdi,%rax,4),%ymm4
 vfmadd231ps 32(%rsi,%rax,4),%ymm4,%ymm1
 vmovups 64(%rdi,%rax,4),%ymm4
 vfmadd231ps 64(%rsi,%rax,4),%ymm4,%ymm2
 vmovups 96(%rdi,%rax,4),%ymm4
 vfmadd231ps 96(%rsi,%rax,4),%ymm4,%ymm3
 add $32,%rax
 cmp %rdx,%rax
 jb 1b
 vaddps %ymm1,%ymm0,%ymm0
 vaddps %ymm3,%ymm2,%ymm2
 vaddps %ymm2,%ymm0,%ymm0
 vextractf128 $1,%ymm0,%xmm1
 vaddps %xmm1,%xmm0,%xmm0
 vhaddps %xmm0,%xmm0,%xmm0
 vhaddps %xmm0,%xmm0,%xmm0
 vmovd %xmm0,%eax
 vzeroupper
#ifdef __KERNEL__
 RET
#else
 ret
#endif
.cfi_endproc
.size lab_dot,.-lab_dot
.section .note.GNU-stack,"",@progbits
ASM
# Kernel RET macro for return thunk, where configured.
sed -i '1i#ifdef __KERNEL__\n#include <linux/linkage.h>\n#endif' dot.S
cat > main.c <<'C'
#include <linux/module.h>
#include <linux/slab.h>
#include <linux/ktime.h>
#include <linux/sched.h>
#include <asm/fpu/api.h>
#include <asm/cpufeature.h>
extern u32 lab_dot(const u32 *,const u32 *,unsigned long);
#define N 1024
#define REPS 10000
static int __init lab_init(void)
{
 u32 *a,*b,r=0,i,j; u64 start,ns,total=0;
 if (!boot_cpu_has(X86_FEATURE_AVX2)||!boot_cpu_has(X86_FEATURE_FMA)) return -ENODEV;
 a=kmalloc_array(N,sizeof(*a),GFP_KERNEL);
 b=kmalloc_array(N,sizeof(*b),GFP_KERNEL);
 if(!a||!b){kfree(a);kfree(b);return -ENOMEM;}
 for(i=0;i<N;i++){a[i]=0x3f800000;b[i]=0x40000000;}
 /* Each FPU section is bounded to 32 short dot products.
    No allocation, logging or sleeping inside the section. */
 for(i=0;i<REPS;i+=32){
  start=ktime_get_ns();
  kernel_fpu_begin();
  for(j=i;j<REPS&&j<i+32;j++) r=lab_dot(a,b,N);
  kernel_fpu_end();
  ns=ktime_get_ns()-start;total+=ns;
  cond_resched();
 }
 kfree(a);kfree(b);
 pr_info("lnnr_fpu: n=%u reps=%u ns=%llu result_bits=%08x expected=45000000\n",N,REPS,(unsigned long long)total,r);
 return 0;
}
static void __exit lab_exit(void){}
module_init(lab_init);module_exit(lab_exit);
MODULE_LICENSE("GPL");
MODULE_DESCRIPTION("Bounded AVX2 FMA comparison experiment");
C
cat > Makefile <<'MK'
obj-m += lnnr_fpu.o
lnnr_fpu-y := main.o dot.o
MK
cat > user.c <<'C'
#define _POSIX_C_SOURCE 200809L
#include <stdint.h>
#include <stdio.h>
#include <time.h>
#include <stdlib.h>
extern uint32_t lab_dot(const uint32_t*,const uint32_t*,unsigned long);
static uint64_t ns(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return (uint64_t)t.tv_sec*1000000000+t.tv_nsec;}
int main(void){
 uint32_t a[1024],b[1024],r=0;uint64_t total=0;
 for(int i=0;i<1024;i++){a[i]=0x3f800000;b[i]=0x40000000;}
 for(int i=0;i<10000;i+=32){uint64_t s=ns();for(int j=i;j<10000&&j<i+32;j++)r=lab_dot(a,b,1024);total+=ns()-s;}
 printf("userspace n=1024 reps=10000 ns=%llu GFLOPS=%.3f result_bits=%08x expected=45000000\n",(unsigned long long)total,20480000.0/total,r);
 return r!=0x45000000;
}
C
cat > kernel-test.sh <<'SH'
#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
[[ $(uname -m) == x86_64 ]] || exit 1
grep -qw avx2 /proc/cpuinfo && grep -qw fma /proc/cpuinfo
for f in /sys/devices/system/edac/mc/mc*/{ce_count,ue_count}; do [[ -r "$f" && "$(cat "$f")" == 0 ]] || exit 1; done
gcc -O3 user.c dot.S -o user-dot
make -C "/lib/modules/$(uname -r)/build" M="$PWD" modules
echo '=== USERSPACE ==='
for i in 1 2 3 4 5; do ./user-dot; done
echo '=== KERNEL (explicit module load) ==='
if lsmod | grep -q '^lnnr_fpu '; then echo 'module already loaded'; exit 1; fi
trap 'if lsmod | grep -q "^lnnr_fpu "; then rmmod lnnr_fpu; fi' EXIT
for i in 1 2 3 4 5; do
 insmod ./lnnr_fpu.ko
 dmesg | grep 'lnnr_fpu: n=' | tail -1
 rmmod lnnr_fpu
done
SH
chmod +x kernel-test.sh
bash -n run.sh kernel-test.sh
echo "Installed $ROOT; run.sh compares LLM builds; kernel-test.sh separately loads experimental module."
