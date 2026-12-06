#!/bin/bash
set -euo pipefail
cd "${INTEGER_LLM_DIR:-$HOME/integer-llm-v1}"
[ -x venv/bin/python ] && [ -f model.bin ] && [ -f app.py ] || { echo 'Install Integer LLM V1 first'; exit 1; }
grep -q 'def adaptive_play(args):' app.py || { echo 'Install update_adaptive.sh first'; exit 1; }
cat > semantic_match.c.tmp <<'C'
#include <stdio.h>
#include <stdint.h>
#include <string.h>
#define N 1024
int main(void) {
    unsigned a[N],b[N]; int n,m;
    if(scanf("%d%d",&n,&m)!=2 || n<1 || m<1 || n>N || m>N) return 1;
    for(int i=0;i<n;i++) if(scanf("%u",&a[i])!=1)return 1;
    for(int i=0;i<m;i++) if(scanf("%u",&b[i])!=1)return 1;
    if(n==m && !memcmp(a,b,n*sizeof *a)){puts("1000");return 0;}
    int common=0,used[N]={0};
    for(int i=0;i+1<n;i++)for(int j=0;j+1<m;j++)
        if(!used[j] && a[i]==b[j] && a[i+1]==b[j+1]){used[j]=1;common++;break;}
    int score=n+m>2?2000*common/(n+m-2):0;
    int k=n<m?n:m, longn=n>m?n:m, single=1;
    for(int i=0;i<n;i++)if(a[i]==32)single=0;
    for(int i=0;i<m;i++)if(b[i]==32)single=0;
    if(single && k>=4 && !memcmp(a,b,k*sizeof *a)){
        int prefix=1000*k/longn;
        if(prefix>score)score=prefix;
    }
    printf("%d\n",score);return 0;
}
C
cc -x c -std=c11 -O3 -Wall -Wextra semantic_match.c.tmp -o semantic_match.tmp
mv semantic_match.c.tmp semantic_match.c
mv semantic_match.tmp semantic_match
venv/bin/python - <<'PY'
from pathlib import Path
import shutil
import subprocess
def score(a,b):
    inp=' '.join(map(str,[len(a),len(b)]+list(map(ord,a))+list(map(ord,b))))
    return int(subprocess.check_output(['./semantic_match'],input=inp,text=True))
assert score('привет','привет')==1000
assert score('приветик','привет')>=700
assert score('привет','linux')==0
print('C11 matcher self-tests passed')
p=Path('app.py')
s=p.read_text(encoding='utf-8')
if 'def semantic_play(args):' in s:
    print('Semantic mode already installed')
    raise SystemExit(0)
code=r'''
def semantic_normalize(s):
    import re
    return ' '.join(re.findall(r'\w+',s.casefold().replace('ё','е')))

def semantic_key(s):
    n=semantic_normalize(s)
    groups=(
        ('привет','приветик','приветики','здравствуй','здравствуйте','добрый день','доброе утро','добрый вечер','hi','hello','hey'),
        ('как дела','как ты','как поживаешь','как жизнь','how are you'),
        ('что ты умеешь','что умеешь','что можешь','что ты можешь','what can you do'),
        ('как тебя зовут','какое у тебя имя','твое имя','what is your name'),
    )
    for g in groups:
        if n in g:return g[0]
    return n

def semantic_score(a,b):
    a,b=semantic_key(a),semantic_key(b)
    if not a or not b:return 0
    neg={'не','нет','никогда','not','no','never'}
    if set(a.split())&neg != set(b.split())&neg:return 0
    inp=' '.join(map(str,[len(a),len(b)]+list(map(ord,a))+list(map(ord,b))))
    return int(subprocess.check_output(['./semantic_match'],input=inp,text=True))

def semantic_pick(q,pairs,threshold,margin):
    exact=[(x,y) for x,y in pairs if q.casefold()==x.casefold()]
    if exact:return (1000,*exact[-1])
    ranked=sorted([(semantic_score(q,x),x,y) for x,y in pairs],reverse=True)
    if not ranked or ranked[0][0]<threshold:return None
    best=ranked[0]
    if any(y!=best[2] and best[0]-v<margin for v,x,y in ranked[1:]):return None
    return best

def semantic_play(args):
    import tempfile
    if args.adapt_steps<1 or args.general_steps<0 or not 1<=args.top_k<=V or not 1<=args.threshold<=1000 or not 1<=args.margin<=1000:
        raise ValueError('Invalid semantic settings')
    vocab=json.loads(Path('vocab.json').read_text(encoding='utf-8'))
    mp={c:i+5 for i,c in enumerate(vocab)}
    path=Path('data/corrections.jsonl')
    last=None
    def answer(q):
        pairs=teacher_pairs()
        if args.general_steps:train(args.general_steps,128)
        if pairs:
            write_bin('data/semantic_replay.bin',pairs,vocab)
            train(args.adapt_steps,32,'data/semantic_replay.bin')
        match=semantic_pick(q,pairs,args.threshold,args.margin)
        if not match:
            print('No confident teacher match; base generation')
            return generate_answer(q,args.top_k)
        score,source,target=match
        print('Matched:',source,'score:',score,'/1000')
        if any(c not in mp for c in q+target):
            print('Unknown characters; skipping local adaptation')
            return generate_answer(q,args.top_k)
        # Exact human labels may update persistent weights.
        # Inferred labels are used only on a temporary checkpoint.
        with tempfile.TemporaryDirectory(prefix='semantic-',dir='data') as tmp:
            ds=str(Path(tmp)/'local.bin')
            write_bin(ds,[(q,target)],vocab)
            exact=q.casefold()==source.casefold()
            checkpoint='model.bin' if exact else str(Path(tmp)/'local.model')
            if not exact:shutil.copy2('model.bin',checkpoint)
            call('train',checkpoint,ds,args.adapt_steps,32)
            ids=[BOS]+[mp.get(c,UNK) for c in q]+[SEP]
            raw=call('generate',checkpoint,160,args.top_k,len(vocab)+5,secrets.randbits(64) or 1,input=' '.join(map(str,ids)),text=True,capture_output=True).stdout
            return ''.join(vocab[int(i)-5] for i in raw.split() if 5<=int(i)<len(vocab)+5)
    print('Semantic Adaptive Play: /teach ANSWER, /check, /quit')
    while True:
        try:
            q=input('You: ').strip()
            if q=='/quit':break
            if q=='/check':verify_teacher();continue
            if q.startswith('/teach '):
                a=q[7:].strip()
                if not last or not a or len(a)>512 or any(c not in mp for c in last+a):
                    print('Invalid correction or unknown characters');continue
                with path.open('a',encoding='utf-8') as f:
                    f.write(json.dumps({'question':last,'answer':a},ensure_ascii=False)+'\n')
                print('AI:',answer(last),flush=True);continue
            if not q or len(q)>256:continue
            last=q
            print('AI:',answer(q),flush=True)
        except (KeyboardInterrupt,EOFError):
            print('\nStopped. Last completed persistent training block saved.')
            break

'''
# shutil is used by semantic_play when running app.py.
s=s.replace('def main():','import shutil\n'+code+'\ndef main():',1)
parser="    a=sub.add_parser('adaptive');"
branch="    elif a.mode=='adaptive':"
if parser not in s or branch not in s:raise SystemExit('Unsupported app.py; no changes made')
s=s.replace(parser,"    a=sub.add_parser('semantic');a.add_argument('--adapt-steps',type=int,default=4096);a.add_argument('--general-steps',type=int,default=128);a.add_argument('--top-k',type=int,default=1);a.add_argument('--threshold',type=int,default=700);a.add_argument('--margin',type=int,default=100)\n"+parser,1)
s=s.replace(branch,"    elif a.mode=='semantic':semantic_play(a)\n"+branch,1)
compile(s,str(p),'exec')
# Test actual installed Python matching functions without touching model weights.
ns={'__name__':'semantic_test','__file__':str(p.resolve())}
exec(compile(s,str(p),'exec'),ns)
assert ns['semantic_score']('приветик','привет')==1000
assert ns['semantic_pick']('приветик',[('привет','хаюшки'),('как дела?','нормально')],700,100)==(1000,'привет','хаюшки')
assert ns['semantic_pick']('не привет',[('привет','хаюшки')],700,100) is None
assert ns['semantic_pick']('приветик',[('привет','a'),('здравствуйте','b')],700,100) is None
print('Semantic selection self-tests passed')
shutil.copy2(p,'app.py.pre-semantic.bak')
shutil.copy2('model.bin','model.pre-semantic.bin')
tmp=p.with_suffix('.tmp')
tmp.write_text(s,encoding='utf-8')
tmp.replace(p)
print('Semantic Adaptive Play installed. Weights preserved.')
PY
./start.sh semantic --help
