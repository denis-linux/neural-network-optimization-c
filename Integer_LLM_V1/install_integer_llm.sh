#!/bin/bash
set -euo pipefail
ROOT="${INTEGER_LLM_DIR:-$HOME/integer-llm-v1}"
PYTHON="${PYTHON:-python3}"
command -v cc >/dev/null || { echo 'Install compiler: xcode-select --install (macOS)'; exit 1; }
command -v "$PYTHON" >/dev/null || { echo 'Python 3 required for dataset preparation'; exit 1; }
mkdir -p "$ROOT/data"
cd "$ROOT"
if [ -e core.c ] || [ -e model.bin ]; then echo "Already installed: $ROOT. Existing files not overwritten."; exit 1; fi
cat > core.c <<'END_C'
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <inttypes.h>
#include <time.h>
#define S INT64_C(65536)
#define V 512
#define D 16
#define F 32
#define C 64
#define PAD 0
#define BOS 1
#define SEP 2
#define EOS 3
#define UNK 4
#define LIM (4*S)
typedef int32_t I;
typedef int64_t L;
typedef struct { I e[V][D],pos[C][D],q[D][D],k[D][D],v[D][D],a[F][D],ab[F],b[D][F],bb[D],o[V][D],ob[V]; } Model;
static Model m,g; static uint64_t rng=42,steps=0; static I ex[1025];
static uint32_t rnd(void){rng^=rng<<13;rng^=rng>>7;rng^=rng<<17;return (uint32_t)(rng>>16);}
static I clip(L x,L lim){return (I)(x>lim?lim:x< -lim?-lim:x);}
static I divq(L x,L d){return (I)(x>=0?(x+d/2)/d:-((-x+d/2)/d));}
static I mul(I a,I b){return divq((L)a*b,S);}
static void add(I *a,L x){*a=clip((L)*a+x,32*S);}
static I dot(const I*a,const I*b,int n){L s=0;for(int j=0;j<n;j++)s+=(L)a[j]*b[j];return divq(s,S);}
static void init_exp(void){L z=INT64_C(1)<<30;for(int i=0;i<=1024;i++){ex[i]=(I)((z+8192)/16384);z=(z*64520+S/2)/S;}}
static void soft(const I*x,I*p,int n){I mx=x[0];for(int i=1;i<n;i++)if(x[i]>mx)mx=x[i];L sum=0;for(int i=0;i<n;i++){L k=((L)mx-x[i])*64/S;p[i]=k>1024?0:ex[k];sum+=p[i];}for(int i=0;i<n;i++)p[i]=divq((L)p[i]*S,sum);}
static void linear(const I*w,const I*x,I*y,int a,int b,const I*bias){for(int i=0;i<a;i++)y[i]=dot(w+i*b,x,b)+(bias?bias[i]:0);}
static void back(const I*w,const I*x,const I*dy,I*dx,I*dw,int a,int b,I*db){for(int i=0;i<a;i++){if(db)add(db+i,dy[i]);for(int j=0;j<b;j++){add(dw+i*b+j,mul(dy[i],x[j]));add(dx+j,mul(w[i*b+j],dy[i]));}}}
typedef struct {int n,id[C];I x[C][D],q[D],k[C][D],v[C][D],score[C],p[C],h[D],z[F],r[F],y[D],logit[V],prob[V];} State;
static void forward(State*s,const int*ids,int n){memset(s,0,sizeof *s);s->n=n;for(int i=0;i<n;i++){s->id[i]=ids[i];for(int j=0;j<D;j++)s->x[i][j]=m.e[ids[i]][j]+m.pos[C-n+i][j];linear(&m.k[0][0],s->x[i],s->k[i],D,D,NULL);linear(&m.v[0][0],s->x[i],s->v[i],D,D,NULL);}linear(&m.q[0][0],s->x[n-1],s->q,D,D,NULL);for(int i=0;i<n;i++)s->score[i]=dot(s->q,s->k[i],D)/4;soft(s->score,s->p,n);for(int j=0;j<D;j++){L a=0;for(int i=0;i<n;i++)a+=(L)s->p[i]*s->v[i][j];s->h[j]=s->x[n-1][j]+divq(a,S);}linear(&m.a[0][0],s->h,s->z,F,D,m.ab);for(int i=0;i<F;i++)s->r[i]=s->z[i]>0?s->z[i]:0;linear(&m.b[0][0],s->r,s->y,D,F,m.bb);for(int j=0;j<D;j++)s->y[j]+=s->h[j];linear(&m.o[0][0],s->y,s->logit,V,D,m.ob);soft(s->logit,s->prob,V);}
static int argmax(const I*x,int n){int a=0;for(int i=1;i<n;i++)if(x[i]>x[a])a=i;return a;}
static void learn(State*s,int target,int lr){memset(&g,0,sizeof g);I dl[V],dy[D]={0},dr[F]={0},dh[D]={0},dq[D]={0},dx[C][D]={{0}},dp[C];for(int i=0;i<V;i++)dl[i]=s->prob[i]-(i==target?(I)S:0);back(&m.o[0][0],s->y,dl,dy,&g.o[0][0],V,D,g.ob);memcpy(dh,dy,sizeof dh);back(&m.b[0][0],s->r,dy,dr,&g.b[0][0],D,F,g.bb);for(int i=0;i<F;i++)if(s->z[i]<=0)dr[i]=0;back(&m.a[0][0],s->h,dr,dh,&g.a[0][0],F,D,g.ab);memcpy(dx[s->n-1],dh,sizeof dh);L avg=0;for(int i=0;i<s->n;i++){dp[i]=dot(dh,s->v[i],D);avg+=(L)dp[i]*s->p[i];}I mean=divq(avg,S);for(int i=0;i<s->n;i++){I ds=mul(s->p[i],dp[i]-mean)/4,dk[D],dv[D];for(int j=0;j<D;j++){dk[j]=mul(ds,s->q[j]);dv[j]=mul(s->p[i],dh[j]);add(dq+j,mul(ds,s->k[i][j]));}back(&m.k[0][0],s->x[i],dk,dx[i],&g.k[0][0],D,D,NULL);back(&m.v[0][0],s->x[i],dv,dx[i],&g.v[0][0],D,D,NULL);}back(&m.q[0][0],s->x[s->n-1],dq,dx[s->n-1],&g.q[0][0],D,D,NULL);for(int i=0;i<s->n;i++)for(int j=0;j<D;j++){add(&g.e[s->id[i]][j],dx[i][j]);add(&g.pos[C-s->n+i][j],dx[i][j]);}
// Global elementwise bounds keep integer intermediates within int64_t.
#define UP(field) do{unsigned char *p=(unsigned char*)&m.field,*q=(unsigned char*)&g.field;for(size_t i=0;i<sizeof m.field;i+=sizeof(I)){I a,b;memcpy(&a,p+i,4);memcpy(&b,q+i,4);a=clip((L)a-divq(clip(b,2*S),lr),S/2);memcpy(p+i,&a,4);}}while(0)
UP(e);UP(pos);UP(q);UP(k);UP(v);UP(a);UP(ab);UP(b);UP(bb);UP(o);UP(ob);
#undef UP
steps++;}
static void initialize(void){unsigned char*p=(unsigned char*)&m;for(size_t i=0;i<sizeof m;i+=4){I x=(I)(rnd()%8193)-4096;memcpy(p+i,&x,4);}memset(m.ab,0,sizeof m.ab);memset(m.bb,0,sizeof m.bb);memset(m.ob,0,sizeof m.ob);}
static void die(const char*s){fprintf(stderr,"%s\n",s);exit(1);}
static void save(const char*path){char tmp[4096];if(snprintf(tmp,sizeof tmp,"%s.tmp",path)>=(int)sizeof tmp)die("path too long");FILE*f=fopen(tmp,"wb");if(!f)die("save open failed");if(fwrite("ILLM0001",1,8,f)!=8||fwrite(&steps,8,1,f)!=1||fwrite(&rng,8,1,f)!=1||fwrite(&m,sizeof m,1,f)!=1||fflush(f)||fclose(f)||rename(tmp,path))die("checkpoint save failed");}
static void load(const char*path,int create){FILE*f=fopen(path,"rb");if(!f){if(!create)die("No checkpoint; run train first");initialize();return;}char magic[8];if(fread(magic,1,8,f)!=8||memcmp(magic,"ILLM0001",8)||fread(&steps,8,1,f)!=1||fread(&rng,8,1,f)!=1||fread(&m,sizeof m,1,f)!=1||!rng||fgetc(f)!=EOF)die("Invalid checkpoint");fclose(f);unsigned char*p=(unsigned char*)&m;for(size_t i=0;i<sizeof m;i+=4){I x;memcpy(&x,p+i,4);if(x> S/2||x< -S/2)die("Checkpoint weight out of bounds");}}
typedef struct{uint32_t n,start;uint16_t*id;} Row;
static Row*data(const char*path,uint32_t*count){FILE*f=fopen(path,"rb");if(!f)die("Cannot open dataset");char magic[8];if(fread(magic,1,8,f)!=8||memcmp(magic,"ILLMDAT1",8)||fread(count,4,1,f)!=1||!*count||*count>1000000)die("Invalid dataset");Row*r=calloc(*count,sizeof *r);if(!r)die("oom");for(uint32_t i=0;i<*count;i++){if(fread(&r[i].n,4,1,f)!=1||fread(&r[i].start,4,1,f)!=1||r[i].n>4096||r[i].start<1||r[i].start>=r[i].n)die("Invalid record");r[i].id=malloc(2*r[i].n);if(!r[i].id||fread(r[i].id,2,r[i].n,f)!=r[i].n)die("Invalid record tokens");for(uint32_t j=0;j<r[i].n;j++)if(r[i].id[j]>=V)die("Invalid token");}fclose(f);return r;}
static void example(State*s,Row*r,uint32_t pos){int ids[C];int n=pos>C?C:(int)pos;for(int i=0;i<n;i++)ids[i]=r->id[pos-n+i];forward(s,ids,n);}
static uint64_t number(const char*s,uint64_t max){char*end;unsigned long long v=strtoull(s,&end,10);if(!*s||*end||v>max)die("Invalid numeric argument");return v;}
static int sample(State*s,int top,int vocab){int idx[V],n=0;for(int i=EOS;i<vocab;i++)if(i!=UNK){int j=n;while(j>0&&s->logit[idx[j-1]]<s->logit[i]){idx[j]=idx[j-1];j--;}idx[j]=i;n++;}if(top==1)return idx[0];if(top>n)top=n;L sum=0;I w[V];for(int j=0;j<top;j++){L d=((L)s->logit[idx[0]]-s->logit[idx[j]])*64/S;w[j]=d>1024?0:ex[d];sum+=w[j];}L t=rnd()%(uint32_t)sum;for(int j=0;j<top;j++){if(t<w[j])return idx[j];t-=w[j];}return idx[top-1];}
int main(int argc,char**argv){init_exp();if(argc<3)die("usage: core train|eval|generate checkpoint ...");State*s=malloc(sizeof *s);if(!s)die("oom");int train=!strcmp(argv[1],"train"),eval=!strcmp(argv[1],"eval");load(argv[2],train);if(train||eval){if(argc!=6)die("train/eval checkpoint data steps lr_divisor");uint32_t count;Row*r=data(argv[3],&count);uint64_t total=number(argv[4],1000000000);int lr=(int)number(argv[5],1000000);if(!lr||!total)die("positive steps and lr required");uint64_t hit=0,prob=0;clock_t t=clock();if(eval)rng=1234567;for(uint64_t i=0;i<total;i++){Row*a=&r[rnd()%count];uint32_t pos=a->start+rnd()%(a->n-a->start);example(s,a,pos);int target=a->id[pos];hit+=argmax(s->logit,V)==target;prob+=s->prob[target];if(train)learn(s,target,lr);if(train&&(i+1)%1000==0){uint64_t elapsed=(uint64_t)(clock()-t);fprintf(stderr,"step=%"PRIu64" accuracy_permille=%"PRIu64" target_probability_permille=%"PRIu64" cpu_updates/s=%"PRIu64"\n",steps,hit*1000/(i+1),prob*1000/((i+1)*S),(i+1)*(uint64_t)CLOCKS_PER_SEC/(elapsed?elapsed:1));}if(train&&(i+1)%10000==0)save(argv[2]);}if(train)save(argv[2]);printf("%s steps=%"PRIu64" accuracy_permille=%"PRIu64" target_probability_permille=%"PRIu64"\n",argv[1],steps,hit*1000/total,prob*1000/(total*S));for(uint32_t i=0;i<count;i++)free(r[i].id);free(r);}else if(!strcmp(argv[1],"generate")){if(argc!=7)die("generate checkpoint max_tokens top_k vocab seed");int max=(int)number(argv[3],4096),top=(int)number(argv[4],V),vocab=(int)number(argv[5],V);rng=number(argv[6],UINT64_MAX);if(!rng)rng=1;if(top<1||vocab<6)die("bad sampling settings");int ids[C],n=0,id;while(scanf("%d",&id)==1){if(id<0||id>=vocab)die("bad input token");if(n==C){memmove(ids,ids+1,(C-1)*sizeof(int));n--;}ids[n++]=id;}if(!n)ids[n++]=BOS;for(int i=0;i<max;i++){forward(s,ids,n);id=sample(s,top,vocab);if(id==EOS)break;printf("%d ",id);if(n==C){memmove(ids,ids+1,(C-1)*sizeof(int));n--;}ids[n++]=id;}puts("");}else die("unknown mode");free(s);return 0;}
END_C
cat > app.py <<'END_PY'
#!/usr/bin/env python3
import argparse, collections, hashlib, json, os, random, secrets, struct, subprocess, sys
from pathlib import Path
ROOT=Path(__file__).resolve().parent
os.chdir(ROOT)
V=512
BOS,SEP,EOS,UNK=1,2,3,4

def clean(x): return ' '.join(x.split()) if isinstance(x,str) else ''
def corpus(limit):
    pairs=[]
    for name in ('ru','en'):
        if name=='ru':
            import zstandard as zstd, io
            with open('data/ru.jsonl.zst','rb') as f, zstd.ZstdDecompressor().stream_reader(f) as reader:
                rows=[json.loads(line) for line in io.TextIOWrapper(reader,encoding='utf-8') if line.strip()]
        else:
            with open('data/en.json',encoding='utf-8') as f: rows=json.load(f)
        random.Random(42).shuffle(rows)
        n=0
        for row in rows:
            q=clean(row.get('instruction')); extra=clean(row.get('input')); a=clean(row.get('output'))
            if extra:q+='\n'+extra
            if not q or not a or len(q)>256 or len(a)>512:continue
            pairs.append((q,a));n+=1
            if n>=limit:break
        print(name, 'accepted', n,flush=True)
        if not n:raise RuntimeError('Empty corpus: '+name)
    return pairs

def write_bin(path,pairs,vocab):
    mapping={c:i+5 for i,c in enumerate(vocab)}
    def enc(s):return [mapping.get(c,UNK) for c in s]
    path=Path(path); tmp=path.with_suffix('.tmp')
    with tmp.open('wb') as f:
        f.write(b'ILLMDAT1'+struct.pack('<I',len(pairs)))
        for q,a in pairs:
            prefix=[BOS]+enc(q)+[SEP]; tokens=prefix+enc(a)+[EOS]
            f.write(struct.pack('<II',len(tokens),len(prefix)))
            f.write(struct.pack('<'+'H'*len(tokens),*tokens))
    tmp.replace(path)

def prepare(limit):
    if Path('model.bin').exists():raise RuntimeError('Model exists: refusing to change vocabulary/corpus. Use another directory for fresh run.')
    pairs=corpus(limit); unique={}
    for q,a in pairs:unique.setdefault(q.casefold(),(q,a))
    train=[];test=[]
    for k,p in unique.items():
        h=int.from_bytes(hashlib.sha256(k.encode()).digest()[:8],'little')
        (test if h%10==0 else train).append(p)
    if not train or not test:raise RuntimeError('Need both train and held-out examples')
    counts=collections.Counter(c for q,a in train for c in q+a)
    vocab=[c for c,n in sorted(counts.items(),key=lambda x:(-x[1],x[0]))[:V-5]]
    Path('vocab.json').write_text(json.dumps(vocab,ensure_ascii=False),encoding='utf-8')
    write_bin('data/train.bin',train,vocab);write_bin('data/test.bin',test,vocab)
    print('Train:',len(train),'Held-out:',len(test),'Vocabulary:',len(vocab)+5)

def call(*args,**kw): return subprocess.run(['./core',*map(str,args)],check=True,**kw)
def train(steps,lr=64,path='data/train.bin'):call('train','model.bin',path,steps,lr)
def chat(args):
    vocab=json.loads(Path('vocab.json').read_text(encoding='utf-8')); mp={c:i+5 for i,c in enumerate(vocab)}
    if not Path('model.bin').exists():raise RuntimeError('Run ./start.sh train first')
    last=None
    print('Commands: /teach CORRECT ANSWER, /quit. Online updates:',args.online)
    while True:
        try:q=input('You: ').strip()
        except (EOFError,KeyboardInterrupt):print();break
        if q=='/quit':break
        if q.startswith('/teach '):
            if last is None:print('Ask a question first.');continue
            a=q[7:].strip()
            if not a or len(a)>512:print('Answer length 1..512 characters');continue
            with open('data/corrections.jsonl','a',encoding='utf-8') as f:f.write(json.dumps({'question':last,'answer':a},ensure_ascii=False)+'\n')
            # Replay only explicit human corrections; mix with supervised corpus after each correction.
            with open('data/corrections.jsonl',encoding='utf-8') as f:pairs=[(r['question'],r['answer']) for r in map(json.loads,f)]
            write_bin('data/corrections.bin',pairs,vocab)
            train(args.correction_steps,128,'data/corrections.bin');train(args.correction_steps,128)
            print('Correction saved and replayed.');continue
        if not q:continue
        if len(q)>256:print('Question too long (max 256 characters).');continue
        last=q; ids=[BOS]+[mp.get(c,UNK) for c in q]+[SEP]
        seed=secrets.randbits(64) or 1
        out=call('generate','model.bin',args.max_tokens,args.top_k,len(vocab)+5,seed,input=' '.join(map(str,ids)),text=True,capture_output=True).stdout
        print('AI:',''.join(vocab[int(i)-5] for i in out.split() if 5<=int(i)<len(vocab)+5))
        if args.online:train(args.online,128)

def teacher(args):
    vocab=json.loads(Path('vocab.json').read_text(encoding='utf-8'))
    path=Path('data/corrections.jsonl')
    if args.steps<1: raise ValueError('steps must be positive')
    print('Teacher mode. /quit to exit.')
    while True:
        try:
            q=input('User: ').strip()
            if q=='/quit': break
            if not q: continue
            a=input('AI (teacher): ').strip()
            if a=='/quit': break
        except (EOFError,KeyboardInterrupt):
            print(); break
        if not a or len(q)>256 or len(a)>512:
            print('Invalid example length'); continue
        if any(c not in vocab for c in q+a):
            print('Warning: characters outside vocabulary become UNK')
        with path.open('a',encoding='utf-8') as f:
            f.write(json.dumps({'question':q,'answer':a},ensure_ascii=False)+'\n')
        pairs=[(r['question'],r['answer']) for r in map(json.loads,path.read_text(encoding='utf-8').splitlines())]
        write_bin('data/teacher.bin',[(q,a)],vocab)
        train(args.steps,128,'data/teacher.bin')
        write_bin('data/corrections.bin',pairs,vocab)
        train(max(1,args.steps//2),128,'data/corrections.bin')
        print('Saved. Teacher examples:',len(pairs),flush=True)

def main():
    p=argparse.ArgumentParser();sub=p.add_subparsers(dest='mode',required=True)
    a=sub.add_parser('prepare');a.add_argument('--limit',type=int,default=10000)
    a=sub.add_parser('train');a.add_argument('--steps',type=int,default=20000);a.add_argument('--lr-divisor',type=int,default=64)
    a=sub.add_parser('eval');a.add_argument('--steps',type=int,default=2000)
    a=sub.add_parser('teach');a.add_argument('--steps',type=int,default=256)
    a=sub.add_parser('play');a.add_argument('--online',type=int,default=64);a.add_argument('--top-k',type=int,default=5);a.add_argument('--max-tokens',type=int,default=160);a.add_argument('--correction-steps',type=int,default=128)
    a=p.parse_args()
    if a.mode=='prepare':prepare(a.limit)
    elif a.mode=='train':train(a.steps,a.lr_divisor)
    elif a.mode=='teach':teacher(a)
    elif a.mode=='eval':call('eval','model.bin','data/test.bin',a.steps,64)
    else:
        if a.online<0 or a.correction_steps<1 or a.max_tokens<1 or not 1<=a.top_k<=V: p.error('invalid play settings')
        chat(a)
if __name__=='__main__':main()
END_PY
cc -std=c11 -O3 -march=native -Wall -Wextra core.c -o core
"$PYTHON" -m venv venv
cat > start.sh <<'START'
#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
exec venv/bin/python app.py "$@"
START
chmod +x start.sh
cat > download.sh <<'DOWNLOAD'
#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
venv/bin/python -m pip install 'zstandard==0.23.0'
fetch() { if [ ! -s "$2" ]; then curl --fail --location --retry 3 "$1" -o "$2.part"; mv "$2.part" "$2"; fi; }
fetch 'https://huggingface.co/datasets/IlyaGusev/ru_turbo_alpaca/resolve/main/ru_turbo_alpaca.jsonl.zst' data/ru.jsonl.zst
fetch 'https://huggingface.co/datasets/yahma/alpaca-cleaned/resolve/main/alpaca_data_cleaned.json' data/en.json
./start.sh prepare --limit "${DATA_LIMIT:-10000}"
DOWNLOAD
chmod +x download.sh
if [ "${SKIP_DOWNLOAD:-0}" != 1 ]; then
  ./download.sh
  ./start.sh train --steps "${INITIAL_STEPS:-20000}"
  ./start.sh eval --steps 1000
fi
printf '\nInstalled: %s\nRun: %s/start.sh play\n' "$ROOT" "$ROOT"
