#!/bin/bash
set -euo pipefail
cd "${DOOM_PROJECT:-$HOME/doom-ai-lab}"
[ -f doom_ai.py ] && [ -x venv/bin/python ] || { echo 'Existing doom-ai-lab not found'; exit 1; }
mkdir -p fixed_v3
cat > fixed_v3/fixed.c <<'C'
#include <stdint.h>
#include <stddef.h>
#include <string.h>
#define Q INT64_C(1000000)
#define N 300
#define H 64
#define A 7
#define P (N*H+H+H*A+A)
static int32_t clip(int64_t x,int64_t lo,int64_t hi){return (int32_t)(x<lo?lo:x>hi?hi:x);}
static int64_t divround(int64_t x,int64_t d){return x>=0?(x+d/2)/d:-((-x+d/2)/d);}
int param_count(void){return P;}
void encode(const uint8_t *im,int32_t *x){
 for(int r=0;r<15;r++)for(int c=0;c<20;c++){
  int s=0;for(int a=0;a<8;a++)for(int b=0;b<8;b++)s+=im[(r*8+a)*160+c*8+b];
  x[r*20+c]=(int32_t)divround((int64_t)s*Q,64*255);
 }
}
void forward(const int32_t *p,const int32_t *x,int32_t *h,int32_t *y){
 const int32_t *b=p+N*H,*w2=b+H,*b2=w2+H*A;
 for(int j=0;j<H;j++){
  int64_t s=(int64_t)b[j]*Q; for(int i=0;i<N;i++)s+=(int64_t)p[j*N+i]*x[i];
  h[j]=clip(divround(s,Q),0,4*Q);
 }
 for(int a=0;a<A;a++){
  int64_t s=(int64_t)b2[a]*Q;for(int j=0;j<H;j++)s+=(int64_t)w2[a*H+j]*h[j];
  y[a]=clip(divround(s,Q),-64*Q,64*Q);
 }
}
/* Semi-gradient TD or supervised margin correction. All gradients/updates integer.
   Huber derivative clipped to +/- Q. lr=1/256, rounded signed division. */
int32_t update(int32_t *p,const int32_t *x,int action,int32_t target){
 int32_t h[H],y[A],g[H]; forward(p,x,h,y);
 int32_t e=clip((int64_t)y[action]-target,-Q,Q);
 int32_t *b=p+N*H,*w2=b+H,*b2=w2+H*A;
 for(int j=0;j<H;j++)g[j]=(h[j]>0&&h[j]<4*Q)?(int32_t)divround((int64_t)e*w2[action*H+j],Q):0;
 for(int j=0;j<H;j++){
  int k=action*H+j;w2[k]=clip((int64_t)w2[k]-divround((int64_t)e*h[j],Q*256),-2*Q,2*Q);
 }
 b2[action]=clip((int64_t)b2[action]-divround(e,256),-16*Q,16*Q);
 for(int j=0;j<H;j++)if(g[j]){
  for(int i=0;i<N;i++) {int k=j*N+i;p[k]=clip((int64_t)p[k]-divround((int64_t)g[j]*x[i],Q*256),-2*Q,2*Q);}
  b[j]=clip((int64_t)b[j]-divround(g[j],256),-2*Q,2*Q);
 }
 return e;
}
C
cat > fixed_v3/run.py <<'PY'
import argparse, ctypes as C, csv, os, sys, time, random
from pathlib import Path
import numpy as np
ROOT=Path(__file__).resolve().parent.parent
sys.path.insert(0,str(ROOT)); os.chdir(ROOT)
from doom_ai import DoomEnv
import vizdoom as vzd
D=ROOT/'fixed_v3'; Q=1_000_000; N=300; H=64; A=7
lib=C.CDLL(str(D/'fixed.dylib'))
P=C.c_void_p; I=C.c_int32
lib.param_count.restype=C.c_int
lib.encode.argtypes=[P,P]; lib.encode.restype=None
lib.forward.argtypes=[P,P,P,P]; lib.forward.restype=None
lib.update.argtypes=[P,P,I,I]; lib.update.restype=I
ptr=lambda a:a.ctypes.data
COUNT=lib.param_count()
assert COUNT==N*H+H+H*A+A

def encode(obs):
    a=np.ascontiguousarray(obs,dtype=np.uint8)
    if a.shape!=(1,120,160): raise ValueError(f'Unsupported observation: {a.shape}')
    x=np.empty(N,np.int32);lib.encode(ptr(a),ptr(x));return x

def predict(p,x):
    h=np.empty(H,np.int32);y=np.empty(A,np.int32)
    lib.forward(ptr(p),ptr(x),ptr(h),ptr(y));return y

def learn(p,x,a,t): return int(lib.update(ptr(p),ptr(x),int(a),int(t)))
def clip(v,lo,hi):return max(lo,min(hi,v))
def rounded(n,d):return (n+d//2)//d if n>=0 else -((-n+d//2)//d)
def reward_q(r):
    # ViZDoom exposes rewards as floats; convert exactly at the API boundary.
    n,d=r.as_integer_ratio();return clip(rounded(n*Q,d),-16*Q,16*Q)
def init(seed):
    rng=np.random.default_rng(seed);p=np.zeros(COUNT,np.int32)
    p[:N*H]=rng.integers(-100000,100001,size=N*H,dtype=np.int32)
    p[N*H:N*H+H]=100000
    p[N*H+H:N*H+H+H*A]=rng.integers(-150000,150001,size=H*A,dtype=np.int32)
    return p

def load():
    with np.load(D/'latest.npz',allow_pickle=False) as f:
        p=f['weights'];step=int(f['step']);signature=f['signature'].tolist()
    if p.dtype!=np.int32 or p.shape!=(COUNT,):raise ValueError('Bad checkpoint')
    return np.ascontiguousarray(p),step,signature

def save(p,step,signature):
    tmp=D/'latest.tmp.npz';np.savez(tmp,weights=p,step=np.int64(step),signature=np.array(signature));os.replace(tmp,D/'latest.npz')

def fmt(v):
    v=int(v);return ('-' if v<0 else '')+str(abs(v)//Q)+'.'+str(abs(v)%Q).zfill(6)

def main():
    ap=argparse.ArgumentParser();ap.add_argument('mode',choices=['train','play','bench','imitate']);ap.add_argument('--steps',type=int,default=100000);ap.add_argument('--seed',type=int,default=42);ap.add_argument('--resume',action='store_true');ap.add_argument('--headless',action='store_true');ap.add_argument('--epochs',type=int,default=5);args=ap.parse_args()
    rng=random.Random(args.seed)
    if args.mode=='bench':
        p,_,_=load();x=np.full(N,Q//2,np.int32);h=np.empty(H,np.int32);y=np.empty(A,np.int32)
        for _ in range(100):lib.forward(ptr(p),ptr(x),ptr(h),ptr(y))
        t=time.perf_counter_ns()
        for _ in range(args.steps):lib.forward(ptr(p),ptr(x),ptr(h),ptr(y))
        print('C forward ns/frame:',(time.perf_counter_ns()-t)//args.steps);return
    env=DoomEnv(visible=not args.headless and args.mode!='imitate')
    try:
        if env.action_space.n!=A:raise ValueError('Expected existing seven-action DoomEnv')
        signature=[str(b) for b in env.game.get_available_buttons()]+[str(list(a)) for a in env.actions]
        if args.resume or args.mode=='play':
            p,step,old=load()
            if old!=signature:raise ValueError('Action mapping changed')
        else:p=init(args.seed);step=0
        if args.mode=='imitate':
            files=sorted((ROOT/'demonstrations').glob('demo_*.npz'))
            if not files:raise ValueError('No demonstrations')
            xs=[];ys=[]
            for f in files:
                with np.load(f,allow_pickle=False) as d:
                    for o,a in zip(d['observations'],d['actions']):
                        if not 0<=int(a)<A:raise ValueError('Bad action label')
                        xs.append(encode(o));ys.append(int(a))
            order=list(range(len(xs)))
            for ep in range(args.epochs):
                rng.shuffle(order);correct=0
                for i in order:
                    x,a=xs[i],ys[i];y=predict(p,x);other=max((k for k in range(A) if k!=a),key=lambda k:int(y[k]));correct+=int(int(y.argmax())==a)
                    if int(y[a])<int(y[other])+Q//2:
                        learn(p,x,a,clip(int(y[other])+Q//2,-64*Q,64*Q));learn(p,x,other,clip(int(y[a])-Q//2,-64*Q,64*Q))
                print('Epoch',ep+1,'correct',correct,'/',len(xs),flush=True)
            save(p,step,signature);return
        obs,_=env.reset();x=encode(obs)
        if args.mode=='play':
            while True:
                a=int(predict(p,x).argmax());obs,r,done,trunc,_=env.step(a)
                if done or trunc:obs,_=env.reset()
                x=encode(obs)
                # Display pacing only, not a neural calculation.
                time.sleep(4/35)
        cap=16384; replay_x=np.empty((cap,N),np.int32);replay_next=np.empty_like(replay_x);replay_a=np.empty(cap,np.int32);replay_r=np.empty(cap,np.int32);replay_done=np.empty(cap,np.bool_)
        target=p.copy();count=0;pos=0;episode=0;total=0;length=0;last=step;td_sum=0;updates=0;start=time.perf_counter_ns()
        log=D/'training.csv';fresh=not args.resume or not log.exists()
        with log.open('w' if fresh else 'a',newline='') as f:
            writer=csv.writer(f)
            if fresh:writer.writerow(['step','episode','reward_q','length','epsilon_permille','mean_abs_clipped_td_q'])
            try:
                for _ in range(args.steps):
                    # Linear epsilon decay: 1000 -> 100 per mille over 100k steps.
                    eps=max(100,1000-step*900//100000)
                    a=rng.randrange(A) if rng.randrange(1000)<eps else int(predict(p,x).argmax())
                    obs,r,done,trunc,_=env.step(a);terminal=bool(done or trunc);rq=reward_q(r);nx=encode(obs)
                    replay_x[pos]=x;replay_next[pos]=nx;replay_a[pos]=a;replay_r[pos]=rq;replay_done[pos]=terminal;pos=(pos+1)%cap;count=min(cap,count+1)
                    step+=1;total+=rq;length+=1
                    if count>=256 and step%4==0:
                        for _ in range(8):
                            i=rng.randrange(count);t=int(replay_r[i])
                            if not replay_done[i]:t+=rounded(99*int(predict(target,replay_next[i]).max()),100)
                            td_sum+=abs(learn(p,replay_x[i],replay_a[i],clip(t,-64*Q,64*Q)));updates+=1
                    if step%1000==0:target[:]=p
                    if terminal:
                        episode+=1;mean=td_sum//max(1,updates);writer.writerow([step,episode,total,length,eps,mean]);f.flush();print('step',step,'episode',episode,'reward',fmt(total),'length',length,'epsilon/1000',eps,'TD',fmt(mean),flush=True)
                        total=length=td_sum=updates=0;obs,_=env.reset();nx=encode(obs)
                    x=nx
                    if step%10000==0:save(p,step,signature);print('Saved step',step,flush=True)
                    if step%1000==0:print('step',step,'steps/s', (step-last)*1000000000//max(1,time.perf_counter_ns()-start),flush=True)
            finally:save(p,step,signature);print('Saved fixed_v3/latest.npz at step',step,flush=True)
    except (KeyboardInterrupt,vzd.SignalException):print('Stopped')
    finally:env.close()
if __name__=='__main__':main()
PY
cat > fixed.sh <<'SH'
#!/bin/bash
set -e
cd "$(dirname "$0")"
exec venv/bin/python fixed_v3/run.py "$@"
SH
chmod +x fixed.sh
cc -std=c11 -O3 -march=native -dynamiclib fixed_v3/fixed.c -o fixed_v3/fixed.dylib
venv/bin/python -m py_compile fixed_v3/run.py
printf '\nInstalled. Start from scratch: %s/fixed.sh train --steps 1000000\n' "$PWD"
