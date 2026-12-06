#!/bin/bash
set -euo pipefail
ROOT="${HYBRID_DIR:-$HOME/llm-hybrid-lab}"
mkdir -p "$ROOT"; cd "$ROOT"
if ! command -v vulkaninfo >/dev/null || ! command -v glslc >/dev/null || ! pkg-config --exists vulkan; then
 echo 'Install dependencies (Debian/Ubuntu): sudo apt install -y build-essential cmake git curl python3 pkg-config libvulkan-dev mesa-vulkan-drivers vulkan-tools glslc'
 exit 1
fi
mkdir -p models results
vulkaninfo --summary | tee results/vulkan.txt
grep -qiE 'RADV.*POLARIS|RX 580|POLARIS10|POLARIS20' results/vulkan.txt || { echo 'RX580 Vulkan device not detected'; exit 1; }
if [ ! -d llama.cpp/.git ]; then git clone --depth 1 --branch b5124 https://github.com/ggml-org/llama.cpp.git; fi
cmake -S llama.cpp -B llama.cpp/build -DCMAKE_BUILD_TYPE=Release -DGGML_NATIVE=ON -DGGML_VULKAN=ON -DGGML_CUDA=OFF -DGGML_BLAS=OFF -DLLAMA_CURL=OFF -DLLAMA_BUILD_TESTS=OFF -DLLAMA_BUILD_EXAMPLES=ON
cmake --build llama.cpp/build -j "${BUILD_JOBS:-4}" --target llama-bench llama-cli
cat > run.py <<'PY'
import os,sys,json,time,subprocess,glob,statistics,signal
from pathlib import Path
ROOT=Path(__file__).resolve().parent
os.chdir(ROOT)
OUT=ROOT/'results'; OUT.mkdir(exist_ok=True)
BENCH=ROOT/'llama.cpp/build/bin/llama-bench'
CLI=ROOT/'llama.cpp/build/bin/llama-cli'
MODEL=Path(os.environ.get('MODEL',str(ROOT/'models/Qwen2.5-72B-Instruct-Q5_K_M-00001-of-00002.gguf'))).expanduser().resolve()
# Bind telemetry to the PCI device supplied by the user.
GPU=Path('/sys/bus/pci/devices')/os.environ.get('GPU_PCI','0000:04:00.0')
def read(p):
    try:return int(Path(p).read_text().strip())
    except (OSError,ValueError):return None
def ecc():
    return {p:read(p) for p in glob.glob('/sys/devices/system/edac/mc/mc*/[cu]e_count')}
def mem():
    d={}
    for line in Path('/proc/meminfo').read_text().splitlines():
        k,v=line.split(':',1)
        if k in ('MemAvailable','SwapFree','HardwareCorrupted'):d[k]=int(v.split()[0])*1024
    return d
def gpu():
    return {k:read(GPU/k) for k in ('mem_info_vram_total','mem_info_vram_used','mem_info_gtt_used','gpu_busy_percent')}
def run(args,name,timeout):
    before=ecc(); mb=mem(); samples=[]; start=time.monotonic()
    print('START',name,flush=True)
    with (OUT/(name+'.log')).open('w') as f:
        p=subprocess.Popen([str(x) for x in args],stdout=f,stderr=subprocess.STDOUT,start_new_session=True)
        reason=None
        try:
            while p.poll() is None:
                g=gpu(); m=mem(); samples.append(dict(seconds=round(time.monotonic()-start,2),**g,**m))
                if ecc()!=before:reason='ECC counter changed'
                if m.get('HardwareCorrupted',0)>mb.get('HardwareCorrupted',0):reason='HardwareCorrupted increased'
                if m.get('MemAvailable',10**12)<1024**3:reason='low available RAM'
                if g['mem_info_vram_total'] and g['mem_info_vram_used'] and g['mem_info_vram_used']>g['mem_info_vram_total']*.94:reason='VRAM safety threshold'
                if time.monotonic()-start>timeout:reason='timeout'
                if reason:break
                if len(samples)%10==0:print(name,'elapsed',int(time.monotonic()-start),'s GPU',g,flush=True)
                time.sleep(1)
        finally:
            if p.poll() is None:
                os.killpg(p.pid,signal.SIGTERM)
                try:p.wait(timeout=10)
                except subprocess.TimeoutExpired:os.killpg(p.pid,signal.SIGKILL);p.wait()
    r=dict(name=name,rc=p.returncode,stop_reason=reason,seconds=time.monotonic()-start,ecc_before=before,ecc_after=ecc(),samples=samples)
    raw=(OUT/(name+'.log')).read_text(errors='replace')
    print(raw[-6000:],flush=True)
    if reason and ('ECC' in reason or 'Corrupted' in reason):raise RuntimeError(reason+'; stop experiments')
    return r
def main():
    if not MODEL.is_file():raise RuntimeError('Model missing')
    g=gpu()
    if not g['mem_info_vram_total']:raise RuntimeError('amdgpu VRAM telemetry missing; verify driver and GPU_PCI')
    if any(v is None or v>0 for v in ecc().values()) or mem().get('HardwareCorrupted',0):raise RuntimeError('Existing hardware errors; verify RAM before testing')
    if not ecc():raise RuntimeError('EDAC counters unavailable')
    report=dict(model=str(MODEL),gpu=g,commit=subprocess.check_output(['git','-C','llama.cpp','rev-parse','HEAD'],text=True).strip(),runs=[])
    def save(): (OUT/'report.json').write_text(json.dumps(report,indent=2))
    t=os.environ.get('THREADS','6')
    # Conservatively limit offload using actual free VRAM and ~0.68 GB/layer estimate.
    # This is not a guaranteed bound: scratch buffers and per-layer sizes vary.
    free=g['mem_info_vram_total']-(g['mem_info_vram_used'] or 0)
    cap=max(0,min(8,int((free-2*1024**3)/750000000)))
    layers=sorted(set([0]+[x for x in (2,4,6,8,cap) if 0<x<=cap]))
    if cap<1:raise RuntimeError('Not enough spare VRAM')
    for n in layers:
        r=run([BENCH,'-m',MODEL,'-ngl',n,'-t',t,'-p','32','-n','8','-r','2','-b','64','-o','md'],'ngl_%d'%n,600)
        # Parse llama-bench markdown; preserve complete raw logs.
        for line in (OUT/('ngl_%d.log'%n)).read_text(errors='replace').splitlines():
            cols=[x.strip() for x in line.strip('|').split('|')]
            if len(cols)>=7 and cols[-2] in ('pp32','tg8'):
                try:r[cols[-2]+'_tps']=float(cols[-1].split()[0])
                except ValueError:pass
        r['gpu_layers_requested']=n
        report['runs'].append(r);save()
        if r['rc'] or r['stop_reason']:break
    valid=[r for r in report['runs'] if r['rc']==0 and 'tg8_tps' in r]
    if not valid:raise RuntimeError('No valid benchmark; inspect logs')
    best=max(valid,key=lambda r:r['tg8_tps'])
    report['best_layers']=best['gpu_layers_requested']
    # Real generation, separate from synthetic benchmark; no manual prompt needed.
    r=run([CLI,'-m',MODEL,'-ngl',str(report['best_layers']),'-t',t,'-c','512','-b','64','-n','32','--temp','0','-no-cnv','-p','<|im_start|>system\nAnswer briefly.<|im_end|>\n<|im_start|>user\nWhat is 17 times 23? Explain briefly.<|im_end|>\n<|im_start|>assistant\n'],'generation',600)
    report['generation']=r;save()
    print('SUMMARY')
    for r in report['runs']:
        print('layers',r['gpu_layers_requested'],'prefill',r.get('pp32_tps'),'decode',r.get('tg8_tps'),'exit',r['rc'])
    print('Best layers:',report['best_layers'],'Report:',OUT/'report.json')
if __name__=='__main__':main()
PY
cat > run.sh <<'START'
#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
exec python3 run.py
START
chmod +x run.sh
python3 -m py_compile run.py
# Smoke test existing 7B if supplied; separate from 72B benchmark.
if [ -n "${SMOKE_MODEL:-}" ]; then
 timeout 180 llama.cpp/build/bin/llama-bench -m "$SMOKE_MODEL" -ngl 2 -t 6 -p 16 -n 4 -r 1 -b 64 -o md 2>&1 | tee results/smoke.log
fi
if [ -z "${MODEL:-}" ]; then
 base='https://huggingface.co/bartowski/Qwen2.5-72B-Instruct-GGUF/resolve/main/Qwen2.5-72B-Instruct-Q5_K_M'
 for i in 00001 00002; do
  f="Qwen2.5-72B-Instruct-Q5_K_M-$i-of-00002.gguf"
  if [ ! -s "models/$f" ]; then
   curl -fL --retry 5 -C - "$base/$f" -o "models/$f.part"
   mv "models/$f.part" "models/$f"
  fi
 done
fi
./run.sh
