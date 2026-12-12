#!/usr/bin/env bash
set -euo pipefail
mkdir -p "$HOME/bin"
if [ -e "$HOME/bin/gigacode" ] || [ -L "$HOME/bin/gigacode" ]; then
    cp -a "$HOME/bin/gigacode" "$HOME/bin/gigacode.backup.$(date +%s)"
fi
cat > "$HOME/bin/gigacode" <<'PY'
#!/usr/bin/env python3
import sys, os, json, urllib.request, urllib.error
base="http://127.0.0.1:8089"
def request(path,body=None):
    req=urllib.request.Request(base+path,data=None if body is None else json.dumps(body).encode(),headers={"Content-Type":"application/json"})
    with urllib.request.urlopen(req,timeout=600 if body else 10) as r:
        return json.load(r)
def main():
    args=sys.argv[1:]
    if args==["--health"]:
        print(json.dumps(request("/health"),ensure_ascii=False))
        return 0
    if args==["--help"]:
        print('gigacode "prompt" | gigacode -f FILE | gigacode --health | stdin')
        return 0
    if len(args)==2 and args[0]=="-f":
        with open(args[1],encoding="utf-8") as f: prompt=f.read()
    elif args: prompt=" ".join(args)
    elif not sys.stdin.isatty(): prompt=sys.stdin.read()
    else: prompt=input("Prompt: ")
    if not prompt.strip(): raise ValueError("Empty prompt")
    d=request("/v1/chat/completions",{"model":"gpt-oss-20b","messages":[{"role":"user","content":prompt}],"temperature":0.2,"max_tokens":int(os.getenv("GIGACODE_TOKENS","4096")),"chat_template_kwargs":{"reasoning_effort":"low"},"stream":False})
    c=d["choices"][0]
    answer=c["message"].get("content") or ""
    if answer: print(answer)
    if c.get("finish_reason")!="stop" or not answer:
        print("Incomplete response: "+str(c.get("finish_reason")),file=sys.stderr)
        return 1
    return 0
try: sys.exit(main())
except Exception as e:
    print("gigacode: "+str(e),file=sys.stderr)
    sys.exit(1)
PY
chmod +x "$HOME/bin/gigacode"
python3 -m py_compile "$HOME/bin/gigacode"
if ! grep -Fq 'export PATH="$HOME/bin:$PATH"' "$HOME/.bashrc"; then
    printf '\nexport PATH="$HOME/bin:$PATH"\n' >> "$HOME/.bashrc"
fi
"$HOME/bin/gigacode" --health
echo 'Installed local CLI: ~/bin/gigacode'
