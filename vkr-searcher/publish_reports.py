import os, subprocess, fcntl
from pathlib import Path

def publish_directory(root,source,destination,patterns):
    remote="https://github.com/denis-linux/neural-network-optimization-c.git"
    checkout=root/"publish-checkout"
    env=dict(os.environ,GIT_TERMINAL_PROMPT="0",GH_PROMPT_DISABLED="1")
    with (root/"publish.lock").open("a") as lock:
        fcntl.flock(lock,fcntl.LOCK_EX)
        def run(*args):
            p=subprocess.run(["git",*args],cwd=checkout if checkout.exists() else root,env=env,capture_output=True,text=True,timeout=180)
            if p.returncode: raise RuntimeError(p.stderr[-1000:])
            return p.stdout
        if not checkout.exists(): run("clone","--branch","main",remote,str(checkout))
        if run("remote","get-url","origin").strip()!=remote: raise RuntimeError("Unexpected remote")
        run("pull","--rebase","origin","main")
        target=checkout/destination
        target.mkdir(exist_ok=True)
        for pattern in patterns:
            for p in target.glob(pattern):
                if not (source/p.name).exists(): p.unlink()
            for p in source.glob(pattern):
                data=p.read_bytes()
                out=target/p.name
                if not out.exists() or out.read_bytes()!=data: out.write_bytes(data)
        run("add","-A","--",destination)
        if run("diff","--cached","--name-only").strip():
            run("-c","user.name=Research Lab","-c","user.email=research-lab@users.noreply.github.com","commit","-m","Update "+destination)
        run("push","origin","HEAD:main")
