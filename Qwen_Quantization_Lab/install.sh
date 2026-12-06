#!/bin/bash
set -euo pipefail
ROOT="${Q4_LAB_DIR:-$HOME/qwen-q4-lab}"
mkdir -p "$ROOT"; cd "$ROOT"
command -v cmake >/dev/null || { echo 'Install CMake: brew install cmake'; exit 1; }
command -v python3 >/dev/null || { echo 'Python 3 required'; exit 1; }
THREADS="${THREADS:-4}"
# Independent directory; never touch Integer LLM.
if [ ! -d llama.cpp/.git ]; then git clone --depth 1 --branch b5124 https://github.com/ggml-org/llama.cpp.git; fi
cmake -S llama.cpp -B llama.cpp/build -DCMAKE_BUILD_TYPE=Release -DGGML_METAL=OFF -DGGML_CUDA=OFF -DGGML_BLAS=OFF -DLLAMA_CURL=OFF -DLLAMA_BUILD_EXAMPLES=ON -DLLAMA_BUILD_TESTS=OFF
cmake --build llama.cpp/build --config Release -j "$THREADS" --target llama-quantize llama-imatrix llama-perplexity llama-server
mkdir -p models datasets results
python3 -m venv venv
venv/bin/python -m pip install 'huggingface_hub==0.30.2' 'datasets==3.6.0'
cat > run.py <<'PY'
import os,sys,json,subprocess, time, urllib.request, re, csv, hashlib, random, socket
from pathlib import Path
from huggingface_hub import hf_hub_download
from datasets import load_dataset
ROOT=Path(__file__).resolve().parent
os.chdir(ROOT)
T=os.environ.get('THREADS','4')
N=int(os.environ.get('QUESTIONS','40'))
CHUNKS=int(os.environ.get('PPL_CHUNKS','8'))
if N<1 or CHUNKS<1:raise ValueError('Positive QUESTIONS and PPL_CHUNKS required')
BIN=ROOT/'llama.cpp/build/bin'
MODEL=ROOT/'models'
RES=ROOT/'results'
def command(name,args,log):
    cmd=[str(BIN/name),*map(str,args)]
    print('RUN',name,log,flush=True)
    t=time.monotonic()
    with open(RES/log,'w') as f:
        subprocess.run(cmd,stdout=f,stderr=subprocess.STDOUT,check=True)
    return time.monotonic()-t
def download():
    # Official GGUF release supplies F16, not original FP32 training weights.
    p=Path(hf_hub_download('Qwen/Qwen2.5-0.5B-Instruct-GGUF','qwen2.5-0.5b-instruct-fp16.gguf'))
    # F32 expansion of the official FP16 file (not recovered original precision).
    dst=MODEL/'reference-f32.gguf'
    if not dst.exists():
        tmp=MODEL/'reference-f32.tmp.gguf'
        command('llama-quantize',[p,tmp,'F32',T],'convert_f32.log')
        tmp.replace(dst)
    return dst
def data():
    # Different official WikiText splits for calibration and evaluation.
    for split,name,limit in [('train','calibration.txt',160000),('test','test.txt',160000)]:
        path=ROOT/'datasets'/name
        if not path.exists():
            ds=load_dataset('Salesforce/wikitext','wikitext-2-raw-v1',split=split)
            path.write_text('\n'.join(x['text'] for x in ds if x['text'].strip())[:limit],encoding='utf-8')
    path=ROOT/'datasets/questions.json'
    if not path.exists():
        ds=load_dataset('allenai/ai2_arc','ARC-Easy',split='test')
        rows=[]
        for r in ds.shuffle(seed=42):
            labels=r['choices']['label'];answers=r['choices']['text']
            if len(labels)!=4 or r['answerKey'] not in labels:continue
            rows.append({'question':r['question'],'choices':answers,'gold':'ABCD'[labels.index(r['answerKey'])]})
            if len(rows)>=N:break
        path.write_text(json.dumps(rows,ensure_ascii=False),encoding='utf-8')
    rows=json.loads(path.read_text())
    if len(rows)<N:raise RuntimeError('Increase question file size by removing datasets/questions.json and rerun')
    return rows[:N]
def prepare(ref):
    im=MODEL/'imatrix.dat'
    if not im.exists():
        tmp=MODEL/'imatrix.tmp.dat'
        command('llama-imatrix',['-m',ref,'-f','datasets/calibration.txt','-o',tmp,'-c',512,'--chunks',8,'-t',T,'-ngl',0],'imatrix.log')
        tmp.replace(im)
    modes=[('Q4_0','Q4_0',False),('Q4_K_S','Q4_K_S',False),('Q4_K_M','Q4_K_M',False),('IQ4_NL','IQ4_NL',False),('Q4_K_S_IM','Q4_K_S',True),('Q4_K_M_IM','Q4_K_M',True),('IQ4_NL_IM','IQ4_NL',True)]
    result=[('F32_from_F16',ref)]
    for name,q,cal in modes:
        p=MODEL/(name+'.gguf')
        if not p.exists():
            tmp=MODEL/(name+'.tmp.gguf')
            command('llama-quantize',(['--imatrix',im] if cal else [])+[ref,tmp,q,T],name+'_quant.log')
            tmp.replace(p)
        result.append((name,p))
    return result
def request(port,path,body=None):
    req=urllib.request.Request('http://127.0.0.1:%d%s'%(port,path),data=None if body is None else json.dumps(body).encode(),headers={'Content-Type':'application/json'})
    with urllib.request.urlopen(req,timeout=600) as f:return json.load(f)
def evaluate(name,path,rows):
    # Load a single model at a time; compare fixed greedy answer selection.
    with socket.socket() as s:
        s.bind(('127.0.0.1',0));port=s.getsockname()[1]
    out=[]
    with open(RES/(name+'_server.log'),'w') as log:
        proc=subprocess.Popen([str(BIN/'llama-server'),'-m',str(path),'-t',T,'-ngl','0','-c','1024','--host','127.0.0.1','--port',str(port)],stdout=log,stderr=log)
        try:
            for _ in range(600):
                if proc.poll() is not None:raise RuntimeError('Server exited: '+name)
                try:
                    if request(port,'/health').get('status')=='ok':break
                except (OSError,ValueError):pass
                time.sleep(1)
            else:raise RuntimeError('Server startup failed')
            for i,r in enumerate(rows):
                q=r['question']+'\n'+'\n'.join(c+'. '+a for c,a in zip('ABCD',r['choices']))
                prompt='<|im_start|>system\nAnswer the multiple choice question. Output only A, B, C or D.<|im_end|>\n<|im_start|>user\n'+q+'<|im_end|>\n<|im_start|>assistant\n'
                t=time.monotonic()
                ans=request(port,'/completion',{'prompt':prompt,'n_predict':4,'temperature':0,'seed':42,'cache_prompt':False,'stop':['<|im_end|>','\n']})
                raw=ans['content'].strip()
                match=re.match(r'^([ABCD])(?:\b|$)',raw)
                pred=match.group(1) if match else ''
                out.append({'i':i,'gold':r['gold'],'pred':pred,'raw':raw,'ms':round((time.monotonic()-t)*1000,3)})
                if (i+1)%10==0:print(name,i+1,'/',len(rows),flush=True)
        finally:
            proc.terminate()
            try:proc.wait(timeout=15)
            except subprocess.TimeoutExpired:proc.kill();proc.wait()
    return out
def ppl(name,p):
    sec=command('llama-perplexity',['-m',p,'-f','datasets/test.txt','-c',512,'--chunks',CHUNKS,'-t',T,'-ngl',0],name+'_ppl.log')
    text=(RES/(name+'_ppl.log')).read_text(errors='replace')
    m=re.findall(r'Final estimate:\s*PPL\s*=\s*([0-9.]+)',text)
    if not m:raise RuntimeError('Cannot parse perplexity: see '+name+'_ppl.log')
    return float(m[-1]),sec
def main():
    ref=download();rows=data();models=prepare(ref)
    report=[]
    reference=None
    for name,p in models:
        perplexity,secs=ppl(name,p)
        answers=evaluate(name,p,rows)
        if reference is None:reference=answers
        r={'model':name,'file_bytes':p.stat().st_size,'ppl':perplexity,'ppl_seconds':round(secs,3),'accuracy':sum(a['pred']==a['gold'] for a in answers)/len(answers),'agreement':sum(bool(a['pred']) and a['pred']==b['pred'] for a,b in zip(answers,reference))/len(answers),'invalid':sum(not a['pred'] for a in answers),'mean_request_ms':sum(a['ms'] for a in answers)/len(answers)}
        report.append(r)
        (RES/(name+'_answers.json')).write_text(json.dumps(answers,indent=2))
        (RES/'report.json').write_text(json.dumps({'reference':'F32 expansion of official F16 GGUF','llama_commit':subprocess.check_output(['git','-C','llama.cpp','rev-parse','HEAD'],text=True).strip(),'threads':T,'questions':len(rows),'ppl_chunks':CHUNKS,'results':report},indent=2))
        print(json.dumps(r),flush=True)
    with (RES/'summary.csv').open('w',newline='') as f:
        w=csv.DictWriter(f,fieldnames=list(report[0]));w.writeheader();w.writerows(report)
    base=report[0]
    for r in report:
        print('%-16s %8.1f MiB  PPL %.4f  accuracy %.2f%%  agreement %.2f%%  mean %.1f ms'%(r['model'],r['file_bytes']/1048576,r['ppl'],100*r['accuracy'],100*r['agreement'],r['mean_request_ms']))
    print('Report:',RES/'report.json')
if __name__=='__main__':main()
PY
cat > run.sh <<'START'
#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
exec venv/bin/python run.py
START
chmod +x run.sh
venv/bin/python -m py_compile run.py
./run.sh
