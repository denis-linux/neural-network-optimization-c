#!/usr/bin/env bash
set -euo pipefail
mkdir -p "$HOME/bin"
cat > "$HOME/bin/giga" <<'PY'
#!/usr/bin/env python3
import sys,json,urllib.request,urllib.error,pathlib,subprocess
home=pathlib.Path.home()
subprocess.run([str(home/"bin/gigachat-start")],check=True,stdout=sys.stderr)
key=(home/"gigachat-gateway/proxy.key").read_text().strip()
base="http://127.0.0.1:8090/v1"
def api(path,body=None):
    req=urllib.request.Request(base+path,data=None if body is None else json.dumps(body).encode(),headers={"Authorization":"Bearer "+key,"Content-Type":"application/json"})
    with urllib.request.urlopen(req,timeout=120) as r:return json.load(r)
try:
    args=sys.argv[1:]
    if not args or args==["--models"]:
        for m in api("/models")["data"]:print(m["id"])
        sys.exit(0)
    aliases={"lite":"GigaChat-2","fast":"GigaChat-3-Lightning","ultra":"GigaChat-3-Ultra"}
    model=aliases.get(args[0],args[0])
    prompt=" ".join(args[1:]) if len(args)>1 else (sys.stdin.read() if not sys.stdin.isatty() else input("Prompt: "))
    if not prompt.strip():sys.exit("Empty prompt")
    d=api("/chat/completions",{"model":model,"messages":[{"role":"user","content":prompt}],"temperature":0.2,"max_tokens":2048})
    print("Requested: "+model+"; returned: "+str(d.get("model","not reported")),file=sys.stderr)
    c=d["choices"][0]
    print(c["message"].get("content") or "")
    if c.get("finish_reason")=="length":sys.exit("Response truncated")
except urllib.error.HTTPError as e:
    sys.exit("HTTP "+str(e.code)+": "+e.read(1000).decode(errors="replace").replace(key,"[redacted]"))
except Exception as e:
    sys.exit(str(e).replace(key,"[redacted]"))
PY
chmod +x "$HOME/bin/giga"
python3 -m py_compile "$HOME/bin/giga"
echo 'Installed: ~/bin/giga'
