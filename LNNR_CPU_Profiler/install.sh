#!/bin/bash
set -euo pipefail
ROOT="${PROFILER_DIR:-$HOME/lnnr-cpu-profiler}"
mkdir -p "$ROOT"; cd "$ROOT"
cat > profile.sh <<'SH'
#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
BASE=/root/llm-memory-lab/llama.cpp/build/bin
MODEL="${MODEL:-/root/llm-hybrid-lab/models/Qwen2.5-72B-Instruct-Q5_K_M-00001-of-00002.gguf}"
BENCH="${BENCH:-$BASE/llama-bench}"
OUT="results/$(date +%Y%m%d-%H%M%S)"
mkdir -p "$OUT"
exec > >(tee "$OUT/summary.txt") 2>&1
command -v perf >/dev/null || { echo "Install perf for your running kernel"; exit 1; }
test -r "$MODEL" && test -x "$BENCH"
ecc() {
  local f
  for f in /sys/devices/system/edac/mc/mc*/{ce_count,ue_count}; do
    [ -r "$f" ] || return 1
    [ "$(cat "$f")" = 0 ] || return 1
  done
  [ "$(awk '/HardwareCorrupted:/{print $2}' /proc/meminfo)" = 0 ]
}
ecc || { echo 'ECC unavailable or nonzero; abort'; exit 1; }
echo "=== SYSTEM ==="
uname -a
LC_ALL=C lscpu
free -h
echo "=== PMU ==="
perf list > "$OUT/perf-list.txt"
perf stat -e cycles,instructions -- true > "$OUT/probe.txt" 2>&1 || { cat "$OUT/probe.txt"; exit 1; }
# Measure stages separately; record cold initialization overhead in counters.
run() {
 local name=$1 t=$2 pp=$3 tg=$4
 shift 4
 echo "=== $name ==="
 ecc || { echo 'ECC failure'; exit 1; }
 timeout 600 "$@" "$BENCH" -m "$MODEL" -ngl 0 -t "$t" -p "$pp" -n "$tg" -b 64 -r 2 -o md > "$OUT/$name.log" 2>&1 &
 local pid=$!
 while kill -0 "$pid" 2>/dev/null; do
   if ! ecc; then kill "$pid" 2>/dev/null || true; wait "$pid" || true; echo 'ECC failure: stopped'; exit 1; fi
   sleep 2
 done
 local rc=0
 wait "$pid" || rc=$?
 cat "$OUT/$name.log"
 echo "exit=$rc"
 ecc || exit 1
}
for spec in 'prefill 36 64 0' 'decode 8 0 16'; do
 read -r name t pp tg <<< "$spec"
 run "$name-core" "$t" "$pp" "$tg" perf stat -o "$OUT/$name-core.txt" -e cycles,instructions,cache-references,cache-misses,context-switches,cpu-migrations,page-faults
 cat "$OUT/$name-core.txt"
 run "$name-tlb" "$t" "$pp" "$tg" perf stat -o "$OUT/$name-tlb.txt" -e dTLB-loads,dTLB-load-misses,LLC-loads,LLC-load-misses
 cat "$OUT/$name-tlb.txt"
 events=()
 for dev in /sys/bus/event_source/devices/uncore_imc*; do
   [ -r "$dev/events/cas_count_read" ] || continue
   events+=("$(basename "$dev")/cas_count_read/")
   [ ! -r "$dev/events/cas_count_write" ] || events+=("$(basename "$dev")/cas_count_write/")
 done
 if (("${#events[@]}")); then
   ev=$(IFS=,; echo "${events[*]}")
   run "$name-imc" "$t" "$pp" "$tg" perf stat -a -I 1000 -o "$OUT/$name-imc.txt" -e "$ev"
   echo "IMC interval counters: $OUT/$name-imc.txt (system-wide; inspect units)"
   tail -20 "$OUT/$name-imc.txt"
 else echo 'IMC PMU events unavailable'; fi
 run "$name-hotspots" "$t" "$pp" "$tg" perf record -F 99 -e cycles -g --call-graph fp -o "$OUT/$name.data" --
 perf report --stdio --no-children -i "$OUT/$name.data" --percent-limit 1 > "$OUT/$name-hotspots.txt" 2>&1 || true
 head -65 "$OUT/$name-hotspots.txt"
done
echo "=== ECC FINAL ==="
grep . /sys/devices/system/edac/mc/mc*/{ce_count,ue_count}
echo "Report: $OUT/summary.txt"
SH
cat > fp.c <<'C'
#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <math.h>
#include <immintrin.h>
#include <stdint.h>
static double now(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return t.tv_sec+t.tv_nsec/1e9;}
__attribute__((noinline,optimize("no-tree-vectorize","fp-contract=off")))
static float scalar(const float*a,const float*b,size_t n){float s=0;for(size_t i=0;i<n;i++)s+=a[i]*b[i];return s;}
__attribute__((noinline))
static float avx(const float*a,const float*b,size_t n){__m256 s=_mm256_setzero_ps();for(size_t i=0;i<n;i+=8)s=_mm256_add_ps(s,_mm256_mul_ps(_mm256_load_ps(a+i),_mm256_load_ps(b+i)));float v[8];_mm256_storeu_ps(v,s);float r=0;for(int i=0;i<8;i++)r+=v[i];return r;}
__attribute__((noinline))
static float fma4(const float*a,const float*b,size_t n){__m256 s[4];for(int j=0;j<4;j++)s[j]=_mm256_setzero_ps();for(size_t i=0;i<n;i+=32)for(int j=0;j<4;j++)s[j]=_mm256_fmadd_ps(_mm256_load_ps(a+i+j*8),_mm256_load_ps(b+i+j*8),s[j]);float v[8];_mm256_storeu_ps(v,_mm256_add_ps(_mm256_add_ps(s[0],s[1]),_mm256_add_ps(s[2],s[3])));float r=0;for(int i=0;i<8;i++)r+=v[i];return r;}
int main(void){
 size_t sizes[]={1024,32768,1048576,16777216};
 float (*fn[])(const float*,const float*,size_t)={scalar,avx,fma4};
 const char*names[]={"scalar","avx2_mul_add","avx2_fma_4acc"};
 for(int z=0;z<4;z++){
 size_t n=sizes[z];float*a=aligned_alloc(32,n*4),*b=aligned_alloc(32,n*4);if(!a||!b)return 1;
 double ref=0;for(size_t i=0;i<n;i++){a[i]=(float)((int)(i%97)-48)/97;b[i]=(float)((int)(i%89)-44)/89;ref+=(double)a[i]*b[i];}
 int reps=(int)(33554432/n);if(reps<3)reps=3;
 for(int k=0;k<3;k++){
 volatile float sink=0;float r=fn[k](a,b,n);double start=now();
 for(int j=0;j<reps;j++){__asm__ volatile(""::"r"(a),"r"(b):"memory");sink+=fn[k](a,b,n);}
 double sec=now()-start;
 printf("%s bytes=%zu reps=%d GFLOPS=%.3f abs_error=%.9g checksum=%.9g\n",names[k],n*8,reps,2.0*n*reps/sec/1e9,fabs(r-ref),(double)sink);
 }
 free(a);free(b);
 }
}
C
cat > fp.sh <<'SH'
#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
grep -qw avx2 /proc/cpuinfo && grep -qw fma /proc/cpuinfo || { echo 'AVX2/FMA required'; exit 1; }
gcc -std=c11 -O3 -mavx2 -mfma -ffp-contract=off -Wall -Wextra fp.c -o fp
mkdir -p results
./fp | tee results/fp.txt
SH
chmod +x profile.sh fp.sh
bash -n profile.sh fp.sh
echo "Installed $ROOT"
echo "Run ./fp.sh and ./profile.sh after verifying ECC"
