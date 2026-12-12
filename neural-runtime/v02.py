#!/usr/bin/env python3
import argparse,json,re,time,random,sqlite3,pathlib,urllib.request,operator
p=argparse.ArgumentParser();p.add_argument("--trials",type=int,default=5);p.add_argument("--ask");a=p.parse_args()
root=pathlib.Path.home()/"neural-runtime-v02"/str(time.time_ns());root.mkdir(parents=True)
db=sqlite3.connect(root/"memory.sqlite")
db.execute("create table memory(k text primary key,v text)")
def ask(q,stats):
    stats["calls"]+=1
    body={"model":"gpt-oss-20b","messages":[{"role":"system","content":"Return only the requested answer, no explanation."},{"role":"user","content":q}],"temperature":0,"max_tokens":1024,"cache_prompt":False,"chat_template_kwargs":{"reasoning_effort":"low"}}
    with urllib.request.urlopen(urllib.request.Request("http://127.0.0.1:8089/v1/chat/completions",data=json.dumps(body).encode(),headers={"Content-Type":"application/json"}),timeout=300) as r:d=json.load(r)
    stats["tokens"]+=d.get("usage",{}).get("total_tokens",0)
    c=d["choices"][0]
    if c.get("finish_reason")=="length":raise ValueError("truncated")
    return (c["message"].get("content") or "").strip()
def runtime(q,s):
    # Fast paths use strict full matches; unknown requests go to the neural core.
    m=re.fullmatch(r"(?:Sum|Сложи) ([0-9, -]+)",q,re.I)
    if m:return str(sum(int(x) for x in m[1].split(",")))
    m=re.fullmatch(r"(?:Calculate|Вычисли) (-?\d+) ([+*\-]) (-?\d+)",q,re.I)
    if m:return str({"+":operator.add,"-":operator.sub,"*":operator.mul}[m[2]](int(m[1]),int(m[3])))
    m=re.fullmatch(r"Records: (\{.*\})\. Return value of (\w+)\.",q)
    if m:
        records=json.loads(m[1])
        if not isinstance(records,dict):raise ValueError("records")
        with db:
            db.execute("delete from memory")
            db.executemany("insert into memory values (?,?)",[(k,str(v)) for k,v in records.items()])
        row=db.execute("select v from memory where k=?",(m[2],)).fetchone()
        return row[0] if row else "NOT FOUND"
    m=re.fullmatch(r"Rows: (\[.*\])\. Sum category ([A-Z])\.",q)
    if m:return str(sum(v for k,v in json.loads(m[1]) if k==m[2]))
    m=re.fullmatch(r"Device description: (.+)\. Energy for (\d+) hours in Wh\?",q)
    if m:
        raw=ask("Extract only the integer power in watts from this data: "+m[1],s)
        if not re.fullmatch(r"\d+",raw):raise ValueError("invalid extraction")
        return str(int(raw)*int(m[2]))
    return ask(q,s)
def run(q,mode):
    s={"calls":0,"tokens":0};start=time.monotonic()
    try:out=runtime(q,s) if mode=="runtime" else ask(q,s);err=None
    except Exception as e:out=None;err=str(e)
    return dict(answer=out,error=err,seconds=time.monotonic()-start,**s)
if a.ask:
    print(json.dumps(run(a.ask,"runtime"),ensure_ascii=False,indent=2));raise SystemExit
rows=[]
for i in range(a.trials):
    r=random.Random(9200+i);nums=[r.randrange(10000,99999) for _ in range(24)]
    records={f"K{j}":r.randrange(10000,99999) for j in range(24)};key=r.choice(list(records))
    table=[(r.choice("ABC"),r.randrange(1000)) for _ in range(30)]
    w=r.randrange(20,90);h=r.randrange(2,12);desc=f"The device draws {w} watts under normal operation"
    tasks=[("sum","Sum "+",".join(map(str,nums)),sum(nums)),("lookup","Records: "+json.dumps(records)+". Return value of "+key+".",records[key]),("aggregate","Rows: "+json.dumps(table)+". Sum category B.",sum(v for k,v in table if k=="B")),("semantic","Extract the integer power in watts: "+desc,w),("hybrid",f"Device description: {desc}. Energy for {h} hours in Wh?",w*h),("paraphrase",f"What is the total of these numbers? {nums}",sum(nums))]
    for name,q,expected in tasks:
        for mode in (("direct","runtime") if i%2==0 else ("runtime","direct")):
            row=run(q,mode);row.update(mode=mode,task=name,seed=i,expected=str(expected),correct=row["answer"]==str(expected))
            rows.append(row)
            with (root/"history.jsonl").open("a") as f:f.write(json.dumps(row)+"\n")
            print(json.dumps(row),flush=True)
summary={m:{k:sum(r[k] for r in rows if r["mode"]==m) for k in ("correct","seconds","calls","tokens")} for m in ("direct","runtime")}
report={"summary":summary,"tasks_per_mode":len(rows)//2,"results":rows,"limitations":"Strict pattern router with neural fallback; not a universal semantic router. Synthetic benchmark; paraphrases test fallback. Low reasoning unchanged. No energy measurement."}
(root/"report.json").write_text(json.dumps(report,indent=2));print(json.dumps(summary,indent=2));print("REPORT",root/"report.json")
