#!/bin/bash
set -euo pipefail
cd "${INTEGER_LLM_DIR:-$HOME/integer-llm-v1}"
[ -f app.py ] && [ -x venv/bin/python ] || { echo 'Integer LLM V1 not installed'; exit 1; }
venv/bin/python - <<'PY'
from pathlib import Path
import shutil
p=Path('app.py')
s=p.read_text(encoding='utf-8')
if 'def teacher(args):' in s:
    print('Teacher mode already installed')
else:
    marker='def main():'
    parser="    a=sub.add_parser('play');"
    branch="    elif a.mode=='eval':"
    if not all(x in s for x in (marker,parser,branch)):
        raise SystemExit('Unsupported app.py; no changes made')
    code="def teacher(args):\n    vocab=json.loads(Path('vocab.json').read_text(encoding='utf-8'))\n    path=Path('data/corrections.jsonl')\n    if args.steps<1: raise ValueError('steps must be positive')\n    print('Teacher mode. /quit to exit.')\n    while True:\n        try:\n            q=input('User: ').strip()\n            if q=='/quit': break\n            if not q: continue\n            a=input('AI (teacher): ').strip()\n            if a=='/quit': break\n        except (EOFError,KeyboardInterrupt):\n            print(); break\n        if not a or len(q)>256 or len(a)>512:\n            print('Invalid example length'); continue\n        if any(c not in vocab for c in q+a):\n            print('Warning: characters outside vocabulary become UNK')\n        with path.open('a',encoding='utf-8') as f:\n            f.write(json.dumps({'question':q,'answer':a},ensure_ascii=False)+'\\n')\n        pairs=[(r['question'],r['answer']) for r in map(json.loads,path.read_text(encoding='utf-8').splitlines())]\n        write_bin('data/teacher.bin',[(q,a)],vocab)\n        train(args.steps,128,'data/teacher.bin')\n        write_bin('data/corrections.bin',pairs,vocab)\n        train(max(1,args.steps//2),128,'data/corrections.bin')\n        print('Saved. Teacher examples:',len(pairs),flush=True)\n\n"
    s=s.replace(marker,code+marker,1)
    s=s.replace(parser,"    a=sub.add_parser('teach');a.add_argument('--steps',type=int,default=256)\n"+parser,1)
    s=s.replace(branch,"    elif a.mode=='teach':teacher(a)\n"+branch,1)
    compile(s,str(p),'exec')
    shutil.copy2(p,'app.py.pre-teach.bak')
    tmp=p.with_suffix('.tmp')
    tmp.write_text(s,encoding='utf-8')
    tmp.replace(p)
    print('Teacher mode installed')
PY
./start.sh teach --help
