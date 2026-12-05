#!/bin/bash
set -euo pipefail
cd "${DOOM_PROJECT:-$HOME/doom-ai-lab}"
[ -f doom_ai.py ] && [ -x venv/bin/python ] || { echo 'Existing doom-ai-lab not found'; exit 1; }
mkdir -p fixed_v4
cat > fixed_v4/fixed.c <<'C'
#include <stdint.h>
#include <stddef.h>
#include <string.h>
#define Q INT64_C(1000000)
#define N 2400
#define H 64
#define A 7
#define P (N*H+H+H*A+A)
static int32_t clip(int64_t x,int64_t lo,int64_t hi){return (int32_t)(x<lo?lo:x>hi?hi:x);}
static int64_t divround(int64_t x,int64_t d){return x>=0?(x+d/2)/d:-((-x+d/2)/d);}
int param_count(void){return P;}
void encode(const uint8_t *im,int32_t *x){
 for(int r=0;r<30;r++)for(int c=0;c<40;c++){
  int s=0;for(int a=0;a<4;a++)for(int b=0;b<4;b++)s+=im[(r*4+a)*160+c*4+b];
  x[r*40+c]=(int32_t)divround((int64_t)s*Q,16*255);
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
cat > fixed_v4/run.py <<'PY'
import argparse, ctypes as C, csv, os, sys, time, random
from pathlib import Path
import numpy as np
ROOT=Path(__file__).resolve().parent.parent
sys.path.insert(0,str(ROOT)); os.chdir(ROOT)
from doom_ai import DoomEnv
import vizdoom as vzd
D=ROOT/'fixed_v4'; Q=1_000_000; N=2400; H=64; A=7
lib=C.CDLL(str(D/('fixed.dylib' if sys.platform=='darwin' else 'fixed.so')))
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
    x=np.empty(N//2,np.int32);lib.encode(ptr(a),ptr(x));return x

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
    p[:N*H]=rng.integers(-10000,10001,size=N*H,dtype=np.int32)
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


# All rewards, TD targets and policy updates use integer fixed-point.
# Only game telemetry crosses a floating-point API boundary.
V=vzd.GameVariable
NAMES=('KILLCOUNT','FRAGCOUNT','DAMAGECOUNT','DAMAGE_TAKEN','DEATHCOUNT','POSITION_X','POSITION_Y')
def snapshot(game):
    out=[]
    for name in NAMES:
        v=game.get_game_variable(getattr(V,name))
        n,d=v.as_integer_ratio()
        out.append(rounded(n*(1024 if name.startswith('POSITION_') else 1),d))
    return out

def feedback(before,after,moving,dead):
    # max avoids counting a kill twice when both counters increase.
    kills=max(0,after[0]-before[0],after[1]-before[1])
    damage=max(0,after[2]-before[2]);taken=max(0,after[3]-before[3])
    deaths=max(int(dead),after[4]-before[4],0)
    dx=after[5]-before[5];dy=after[6]-before[6]
    blocked=bool(moving and not deaths and dx*dx+dy*dy<1024*1024)
    r=8*Q*kills+Q*min(damage,200)//20-Q*min(taken,200)//40-8*Q*deaths-Q//100
    if blocked:r-=Q//4
    return clip(r,-16*Q,16*Q),kills,damage,deaths,blocked

def stack(old,new):return np.concatenate((old,new)).astype(np.int32,copy=False)

def main():
    ap=argparse.ArgumentParser()
    ap.add_argument('mode',choices=['play','train','eval','bench','imitate'],nargs='?',default='play')
    ap.add_argument('--steps',type=int,default=None,help='default: unlimited for play; 100000 otherwise')
    ap.add_argument('--episodes',type=int,default=10)
    ap.add_argument('--seed',type=int,default=42)
    ap.add_argument('--fresh',action='store_true')
    ap.add_argument('--headless',action='store_true')
    ap.add_argument('--realtime',action='store_true')
    ap.add_argument('--epochs',type=int,default=5)
    args=ap.parse_args();rng=random.Random(args.seed)
    if args.steps is not None and args.steps<=0:ap.error('--steps must be positive')
    if args.episodes<=0 or args.epochs<=0:ap.error('positive episodes/epochs required')
    if args.fresh and args.mode in ('eval','bench'):ap.error('--fresh not valid for eval/bench')
    if args.mode=='bench':
        p,_,_=load() if (D/'latest.npz').exists() else (init(args.seed),0,[])
        x=np.full(N,Q//2,np.int32);h=np.empty(H,np.int32);y=np.empty(A,np.int32)
        for _ in range(100):lib.forward(ptr(p),ptr(x),ptr(h),ptr(y))
        n=args.steps or 100000;t=time.perf_counter_ns()
        for _ in range(n):lib.forward(ptr(p),ptr(x),ptr(h),ptr(y))
        print('C forward ns/frame:',(time.perf_counter_ns()-t)//n);return
    env=DoomEnv(visible=not args.headless and args.mode!='imitate')
    training=args.mode in ('play','train');evaluating=args.mode=='eval'
    try:
        buttons=env.game.get_available_buttons()
        if env.action_space.n!=A:raise ValueError('Expected seven-action DoomEnv')
        signature=[str(b) for b in buttons]+[str(list(a)) for a in env.actions]
        moves={vzd.Button.MOVE_FORWARD,vzd.Button.MOVE_BACKWARD,vzd.Button.MOVE_LEFT,vzd.Button.MOVE_RIGHT}
        moving=[any(bool(v) and b in moves for b,v in zip(buttons,a)) for a in env.actions]
        if not any(moving):raise ValueError('No movement actions found')
        if evaluating or (not args.fresh and (D/'latest.npz').exists()):
            p,step,old=load()
            if old!=signature:raise ValueError('Action mapping changed')
        else:p=init(args.seed);step=0
        if args.fresh and (D/'latest.npz').exists():
            import shutil
            backup=D/('backup_'+str(time.time_ns())+'.npz');shutil.copy2(D/'latest.npz',backup);print('Backup:',backup)
        if args.mode=='imitate':
            files=sorted((ROOT/'demonstrations').glob('demo_*.npz'))
            if not files:raise ValueError('No demonstrations')
            xs=[];ys=[]
            for f in files:
                with np.load(f,allow_pickle=False) as d:
                    key=next((k for k in ('observations','obs','frames') if k in d),None)
                    if key is None or 'actions' not in d:raise ValueError(f'Unsupported demonstration: {f}')
                    for o,a in zip(d[key],d['actions']):
                        a=int(a)
                        if not 0<=a<A:raise ValueError('Bad action label')
                        # Duplicate frame: no assumed episode boundaries in old recordings.
                        z=encode(o);xs.append(stack(z,z));ys.append(a)
            if not xs:raise ValueError('Empty demonstrations')
            order=list(range(len(xs)))
            for ep in range(args.epochs):
                rng.shuffle(order);correct=0
                for i in order:
                    x,a=xs[i],ys[i];y=predict(p,x);other=max((k for k in range(A) if k!=a),key=lambda k:int(y[k]));correct+=int(int(y.argmax())==a)
                    if int(y[a])<int(y[other])+Q//2:
                        learn(p,x,a,clip(int(y[other])+Q//2,-64*Q,64*Q));learn(p,x,other,clip(int(y[a])-Q//2,-64*Q,64*Q))
                print('Epoch',ep+1,'online correct',correct,'/',len(xs),flush=True)
            save(p,step,signature);return
        obs,_=env.reset(seed=args.seed);frame=encode(obs);x=stack(frame,frame);before=snapshot(env.game);was_dead=bool(env.game.is_player_dead())
        print('Telemetry:',dict(zip(NAMES,before)),flush=True)
        print('Mode:',args.mode,'checkpoint step:',step,'input:',N,'parameters:',COUNT,flush=True)
        cap=4096
        if training:
            rx=np.empty((cap,N),np.int32);rn=np.empty_like(rx);ra=np.empty(cap,np.int32);rr=np.empty(cap,np.int32);rd=np.empty(cap,np.bool_);target=p.copy()
        pos=count=episode=length=total=kills=damage=deaths=blocks=idle=stuck=random_count=local=0
        raw_total=0;ep_start=step;t0=time.perf_counter_ns();last_save=t0
        log=D/('eval.csv' if evaluating else 'training.csv');new=not log.exists()
        limit=args.steps if args.steps is not None else (None if args.mode in ('play','eval') else 100000)
        with log.open('a',newline='') as f:
            writer=csv.writer(f)
            if new:writer.writerow(['checkpoint_step','episode','length','shaped_reward_q','engine_reward_q','kills','damage','deaths','blocked','random_actions'])
            try:
                while (limit is None or local<limit) and (not evaluating or episode<args.episodes):
                    # No exploration during eval. During play start at 30%, decay to 5%.
                    eps=0 if evaluating else max(50,300-step*250//100000,200 if idle>=200 else 0,500 if stuck>=3 else 0)
                    random_action=training and rng.randrange(1000)<eps
                    a=rng.randrange(A) if random_action else int(predict(p,x).argmax());random_count+=int(random_action)
                    obs,r,done,trunc,_=env.step(a);terminal=bool(done or trunc)
                    after=snapshot(env.game)
                    dead=bool(env.game.is_player_dead())
                    rq,k,dmg,death,blocked=feedback(before,after,moving[a],dead and not was_dead)
                    nr,dr=r.as_integer_ratio();raw_total+=rounded(nr*Q,dr);total+=rq;kills+=k;damage+=dmg;deaths+=death;blocks+=int(blocked);length+=1;local+=1
                    idle=0 if k or dmg else idle+1;stuck=stuck+1 if blocked else max(0,stuck-1)
                    if terminal or death:nx=np.zeros(N,np.int32)
                    else:
                        nextframe=encode(obs);nx=stack(frame,nextframe)
                    if training:
                        rx[pos]=x;rn[pos]=nx;ra[pos]=a;rr[pos]=rq;rd[pos]=terminal or bool(death);pos=(pos+1)%cap;count=min(cap,count+1);step+=1
                        if count>=64 and step%4==0:
                            for _ in range(4):
                                i=rng.randrange(count);t=int(rr[i])
                                if not rd[i]:
                                    best=int(predict(p,rn[i]).argmax());t+=rounded(95*int(predict(target,rn[i])[best]),100)
                                learn(p,rx[i],ra[i],clip(t,-64*Q,64*Q))
                        if step%1000==0:target[:]=p
                    if terminal:
                        episode+=1;writer.writerow([step,episode,length,total,raw_total,kills,damage,deaths,blocks,random_count]);f.flush()
                        print('episode',episode,'step',step,'kills',kills,'damage',damage,'deaths',deaths,'blocked',blocks,'reward',fmt(total),'random',random_count,'/',length,flush=True)
                        length=total=raw_total=kills=damage=deaths=blocks=idle=stuck=random_count=0
                        obs,_=env.reset();frame=encode(obs);x=stack(frame,frame);before=snapshot(env.game);was_dead=bool(env.game.is_player_dead())
                    else:
                        if death:frame=encode(obs);x=stack(frame,frame)
                        else:frame=nextframe;x=nx
                        before=after;was_dead=dead
                    now=time.perf_counter_ns()
                    if training and (step%10000==0 or now-last_save>=30_000_000_000):
                        save(p,step,signature);last_save=now;print('Saved V4 step',step,flush=True)
                    if local%1000==0:print('step',step,'steps/s',local*1_000_000_000//max(1,now-t0),'epsilon/1000',eps,'episode kills',kills,'blocked',blocks,flush=True)
                    if args.realtime:time.sleep(4/35)
            finally:
                if training:save(p,step,signature);print('Saved V4 at step',step,flush=True)
    except (KeyboardInterrupt,vzd.SignalException):print('Stopped')
    finally:env.close()
if __name__=='__main__':main()

PY
cat > fixed4.sh <<'SH'
#!/bin/bash
set -e
cd "$(dirname "$0")"
exec venv/bin/python fixed_v4/run.py "$@"
SH
chmod +x fixed4.sh
if [ "$(uname -s)" = Darwin ]; then
  cc -std=c11 -O3 -march=native -dynamiclib fixed_v4/fixed.c -o fixed_v4/fixed.dylib
else
  cc -std=c11 -O3 -march=native -shared -fPIC fixed_v4/fixed.c -o fixed_v4/fixed.so
fi
venv/bin/python -m py_compile fixed_v4/run.py
printf '\nInstalled V4. Start: %s/fixed4.sh play\n' "$PWD"
