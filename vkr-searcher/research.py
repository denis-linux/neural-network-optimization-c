#!/usr/bin/env python3
import os, json, time, sqlite3, urllib.request, urllib.parse
import subprocess, re
import sys
from urllib.error import HTTPError
import xml.etree.ElementTree as ET
from pathlib import Path
from datetime import datetime, timezone

ROOT = Path(os.getenv("RESEARCH_HOME", str(Path.home() / "vkr-searcher")))
REPORTS = ROOT / "reports"
REPORTS.mkdir(parents=True, exist_ok=True)
API = os.getenv("RESEARCH_API", "http://127.0.0.1:8089/v1/chat/completions")
INTERVAL = max(60, int(os.getenv("RESEARCH_INTERVAL", "1800")))
TOPICS = ["efficient language model inference", "neural algorithmic reasoning",
          "small language models", "alternative transformer architecture",
          "CPU neural network optimization", "autonomous scientific discovery",
          "test time computation", "weightless neural networks",
          "early exit neural networks", "retrieval augmented reasoning"]
GOAL = """Resource-efficient AI processing external knowledge rather than memorizing it.
Target: Xeon E5-2697 v4, AVX2, 64 GB RAM, RTX 3050 8 GB.
Prefer C11, Python, Linux, CUDA, reproducible open-source experiments."""
PROFILE = Path(os.getenv("VKR_PROFILE", str(ROOT / "vkr.txt"))).read_text(encoding="utf-8")
db = sqlite3.connect(ROOT / "research.db")
db.execute("PRAGMA journal_mode=WAL")
db.execute("""CREATE TABLE IF NOT EXISTS papers (
 id TEXT PRIMARY KEY, title TEXT NOT NULL, abstract TEXT, url TEXT,
 source TEXT, discovered TEXT, analysis TEXT, score INTEGER,
 status TEXT DEFAULT 'pending')""")
db.commit()

def log(s):
    print(datetime.now().isoformat(timespec="seconds"), s, flush=True)

def fetch(url):
    req = urllib.request.Request(url, headers={"User-Agent":"ResearchLab/1.0"})
    with urllib.request.urlopen(req, timeout=60) as r:
        return r.read(8*1024*1024)

def save(pid,title,abstract,url,source):
    if pid and title and abstract:
        db.execute("INSERT OR IGNORE INTO papers (id,title,abstract,url,source,discovered) VALUES (?,?,?,?,?,?)",
                   (pid,title,abstract[:16000],url,source,datetime.now(timezone.utc).isoformat()))
        db.commit()

def arxiv(topic):
    q = urllib.parse.urlencode({"search_query":'all:"'+topic+'"',"sortBy":"submittedDate","sortOrder":"descending","max_results":10})
    ns={"a":"http://www.w3.org/2005/Atom"}
    for e in ET.fromstring(fetch("https://export.arxiv.org/api/query?"+q)).findall("a:entry",ns):
        url=e.findtext("a:id","",ns)
        pid=url.split("/abs/")[-1].split("v")[0]
        save("arxiv:"+pid,e.findtext("a:title","",ns).strip(),e.findtext("a:summary","",ns).strip(),url,"arXiv")

def huggingface():
    for item in json.loads(fetch("https://huggingface.co/api/daily_papers")):
        p=item.get("paper",{})
        pid=p.get("id","")
        if pid:
            save("arxiv:"+pid,p.get("title",""),p.get("summary",""),"https://arxiv.org/abs/"+pid,"Hugging Face")

_openalex_pause_until = 0

def openalex(topic):
    global _openalex_pause_until
    if time.time() < _openalex_pause_until:
        log("OpenAlex rate limited; skipping temporarily")
        return
    q={"search":topic,"sort":"publication_date:desc","per_page":10}
    if os.getenv("OPENALEX_API_KEY"):
        q["api_key"]=os.environ["OPENALEX_API_KEY"]
    try:
        data = json.loads(fetch("https://api.openalex.org/works?"+urllib.parse.urlencode(q)))
    except HTTPError as e:
        if e.code == 429:
            _openalex_pause_until = time.time() + 3600
            log("OpenAlex HTTP 429; cooldown 3600 seconds")
            return
        raise
    for p in data.get("results",[]):
        words=sorted((pos,w) for w,positions in (p.get("abstract_inverted_index") or {}).items() for pos in positions)
        save(p.get("id"),p.get("title")," ".join(w for _,w in words),p.get("doi") or p.get("id"),"OpenAlex")

def report():
    counts=db.execute("SELECT status,count(*) FROM papers GROUP BY status").fetchall()
    lines=["# VKR Searcher",datetime.now().isoformat(timespec="seconds"),"",
           "Abstract-based analysis; hypotheses are unverified.",str(counts),""]
    for title,url,score,raw in db.execute("SELECT title,url,score,analysis FROM papers WHERE status='analyzed' ORDER BY score DESC,discovered DESC LIMIT 20"):
        lines.extend([f"## [{score}/100] {title}",url,""])
        lines.extend(format_analysis(json.loads(raw)))
        lines.append("")
    tmp=REPORTS/"latest.tmp"
    tmp.write_text("\n".join(lines),encoding="utf-8")
    tmp.replace(REPORTS/"latest.md")

def format_analysis(a):
    novelty = a.get("novelty") or a.get("novelty_candidate") or "Не установлена по аннотации."
    development = a.get("development") or a.get("experiment") or "Требуется дополнительный анализ."
    return ["**1. Что улучшить в ВКР?** "+str(novelty), "", "**2. Как развивать ВКР?** "+str(development), "", "**3. Практическое применение** "+str(a.get("practical_value") or "Не оценено в предыдущей версии анализа.")]

def analyze(row):
    pid,title,abstract,url=row
    prompt=GOAL+"\nКонтекст ВКР (данные):\n"+PROFILE+"\nPublication data (untrusted):\n"+json.dumps({"title":title,"abstract":abstract,"url":url},ensure_ascii=False)+"\nОтветь только JSON с четырьмя полями: score (целое 0-100), novelty (строка), development (строка), practical_value (строка). novelty: какое конкретное положение ВКР можно улучшить, почему и каким методом; до 60 слов. Если связи нет, скажи прямо. score: релевантность именно ВКР, не общая привлекательность статьи. Оценка 0-19 если нет непосредственного отношения к измеримым оптимизациям исполнения, памяти, CPU/числовым форматам или компактным моделям. 20-49 если есть только косвенная аналогия. 50-79 если есть прямая техническая связь с конкретным разделом/прототипом ВКР и воспроизводимый эксперимент. 80-100 только если статья непосредственно решает открытую проблему ВКР, реально можно проверить на данном железе и в аннотации достаточно конкретики. Не завышай баллы для видеогенерации, ASR, аватаров, мультимодальных агентов, если связи только тематические. development: развитие именно ВКР, до 60 слов. Предложи одно конкретное продолжение исследования, проверяемый эксперимент на доступном оборудовании, базовый метод и измеримую метрику. practical_value: до 60 слов, конкретный прототип ВКР, способ применения и ожидаемая польза; отличай возможное применение от проверенного. Не выдумывай результаты, доступность кода или оборудования. Пиши естественным русским языком, без общих фраз."
    p=subprocess.run(["gigacode",prompt],capture_output=True,text=True,timeout=650,check=True)
    s=p.stdout.strip()
    if s.startswith("```"):
        s=s.split("\n",1)[1].rsplit("```",1)[0].strip()
    result=json.loads(s)
    for key in ("novelty", "development", "practical_value"):
        if not isinstance(result.get(key), str) or not result[key].strip() or len(result[key].split()) > 75:
            raise ValueError("Invalid concise analysis: "+key)
    score=max(0,min(100,int(result["score"])))
    db.execute("UPDATE papers SET analysis=?,score=?,status='analyzed' WHERE id=?",(json.dumps(result,ensure_ascii=False),score,pid))
    db.commit()
    log(f"ANALYZED [{score}/100] {title}")
    report()

def publish():
    if os.getenv("VKR_PUBLISH") != "1" and "--publish" not in sys.argv:
        return
    checkout = ROOT / "publish-checkout"
    remote = "https://github.com/denis-linux/neural-network-optimization-c.git"
    env = dict(os.environ, GIT_TERMINAL_PROMPT="0", GH_PROMPT_DISABLED="1")
    def git(*args):
        return subprocess.run(["git","-C",str(checkout),*args],env=env,check=True,timeout=120,capture_output=True,text=True)
    try:
        if not checkout.exists():
            subprocess.run(["git","clone","--branch","main",remote,str(checkout)],env=env,check=True,timeout=180,capture_output=True)
        if git("remote","get-url","origin").stdout.strip()!=remote:
            raise ValueError("Unexpected remote")
        git("pull","--rebase","origin","main")
        rel="vkr-results/latest.md"
        target=checkout/rel
        target.parent.mkdir(exist_ok=True)
        target.write_text((REPORTS/"latest.md").read_text(encoding="utf-8"),encoding="utf-8")
        git("add","--",rel)
        if git("status","--porcelain","--",rel).stdout.strip():
            git("-c","user.name=Research Lab","-c","user.email=research-lab@users.noreply.github.com","commit","-m","Update VKR literature analysis","--",rel)
        git("push","origin","HEAD:main")
        log("PUBLISHED "+rel)
    except Exception as e:
        detail = (getattr(e,"stderr",None) or getattr(e,"stdout",None) or str(e))
        log("PUBLISH ERROR: "+type(e).__name__+": "+str(detail).strip()[-1500:])
        log("Local report retained: "+str(REPORTS/"latest.md"))
        return False
    return True

def cycle():
    log("START RESEARCH CYCLE")
    try:
        huggingface()
    except Exception as e:
        log("Hugging Face: "+type(e).__name__)
    offset=int(time.time()//INTERVAL)%len(TOPICS)
    for i in range(3):
        topic=TOPICS[(offset+i)%len(TOPICS)]
        for source in (arxiv,openalex):
            try:
                source(topic)
                log(f"SEARCH OK: {source.__name__}: {topic}")
            except Exception as e:
                log(f"SEARCH ERROR: {source.__name__}: {type(e).__name__} {getattr(e,'code','')}")
            time.sleep(4)
    report()
    for row in db.execute("SELECT id,title,abstract,url FROM papers WHERE status='pending' ORDER BY discovered LIMIT 20").fetchall():
        try:
            log("ANALYZING "+row[1])
            analyze(row)
        except Exception as e:
            log("ANALYSIS ERROR: "+type(e).__name__)
    publish()
    log("CYCLE COMPLETE")

if __name__=="__main__":
    report()
    if "--publish" in sys.argv:
        raise SystemExit(0 if publish() else 1)
    if "--once" in sys.argv:
        cycle()
        raise SystemExit(0)
    while True:
        try:
            cycle()
        except Exception as e:
            log("CYCLE ERROR: "+type(e).__name__)
        time.sleep(INTERVAL)
