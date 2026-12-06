#!/bin/bash
set -euo pipefail
cd "${INTEGER_LLM_DIR:-$HOME/integer-llm-v1}"
[ -x venv/bin/python ] && [ -f model.bin ] && [ -f app.py ] || { echo 'Install Integer LLM V1 first'; exit 1; }
venv/bin/python - <<'PY'
from pathlib import Path
import shutil
p=Path('app.py')
s=p.read_text(encoding='utf-8')
if 'def adaptive_play(args):' in s:
    print('Adaptive Play already installed')
    raise SystemExit(0)
if 'def replay_train(' not in s: raise SystemExit('Install update_replay.sh first')
code=r'''
def adaptive_play(args):
    if args.adapt_steps<1 or args.general_steps<0 or not 1<=args.top_k<=V:
        raise ValueError('Invalid settings')
    vocab=json.loads(Path('vocab.json').read_text(encoding='utf-8'))
    path=Path('data/corrections.jsonl')
    last=None
    def adapt(q=None):
        pairs=teacher_pairs()
        if args.general_steps:
            train(args.general_steps,128)
        if pairs:
            write_bin('data/adaptive_replay.bin',pairs,vocab)
            train(args.adapt_steps,32,'data/adaptive_replay.bin')
            relevant=[(x,y) for x,y in pairs if q and x.casefold()==q.casefold()]
            if relevant:
                write_bin('data/adaptive_local.bin',relevant,vocab)
                train(args.adapt_steps,32,'data/adaptive_local.bin')
        else:
            print('No teacher examples. Use /teach ANSWER after a question.')
    print('Adaptive Play: /teach ANSWER, /check, /quit')
    adapt()
    while True:
        try:
            q=input('You: ').strip()
            if q=='/quit': break
            if q=='/check':
                verify_teacher()
                continue
            if q.startswith('/teach '):
                a=q[7:].strip()
                if not last or not a or len(a)>512:
                    print('Ask a question first; answer length 1..512')
                    continue
                if any(c not in vocab for c in last+a):
                    print('Unknown characters in vocabulary; correction not added')
                    continue
                with path.open('a',encoding='utf-8') as f:
                    f.write(json.dumps({'question':last,'answer':a},ensure_ascii=False)+'\n')
                adapt(last)
                print('AI:',generate_answer(last,args.top_k))
                continue
            if not q or len(q)>256: continue
            last=q
            adapt(q)
            print('AI:',generate_answer(q,args.top_k),flush=True)
        except (KeyboardInterrupt,EOFError):
            print('\nStopped. Last completed training block saved.')
            break

'''
s=s.replace('def main():',code+'\ndef main():',1)
s=s.replace("    a=sub.add_parser('fit-teacher');","    a=sub.add_parser('adaptive');a.add_argument('--adapt-steps',type=int,default=4096);a.add_argument('--general-steps',type=int,default=128);a.add_argument('--top-k',type=int,default=1)\n    a=sub.add_parser('fit-teacher');",1)
s=s.replace("    elif a.mode=='fit-teacher':","    elif a.mode=='adaptive':adaptive_play(a)\n    elif a.mode=='fit-teacher':",1)
compile(s,str(p),'exec')
shutil.copy2(p,'app.py.pre-adaptive.bak')
shutil.copy2('model.bin','model.pre-adaptive.bin')
tmp=p.with_suffix('.tmp')
tmp.write_text(s,encoding='utf-8')
tmp.replace(p)
print('Adaptive Play installed. Weights preserved.')
PY
./start.sh adaptive --help
