#!/bin/bash
set -euo pipefail
cd "${INTEGER_LLM_DIR:-$HOME/integer-llm-v1}"
[ -f eq_lab/core.c ] && [ -f data/aalm_eq/int3.bin ] && [ -x venv/bin/python ] || { echo 'Install EQ Lab V2 first'; exit 1; }
mkdir -p eq_distill data/eq_distill
cat > eq_distill_build.py <<'PY'
from pathlib import Path
s=Path('eq_lab/core.c').read_text()
needle='static Model m,g;'
assert s.count(needle)==1
s=s.replace(needle,needle+'\nstatic Model teacher,student; static I targets[V]; static int soft_target=0,output_only=0;\n')
needle='dl[i]=s->prob[i]-(i==target?(I)S:0)'
assert s.count(needle)==1
s=s.replace(needle,'dl[i]=s->prob[i]-(soft_target?targets[i]:(i==target?(I)S:0))')
needle='I z=method?project(a,b,lr,scale):clip((L)a-divq(clip(b,2*S),lr),S/2);'
assert s.count(needle)==1
s=s.replace(needle,needle+'if(output_only && strcmp(#field,"o") && strcmp(#field,"ob"))z=a;')
assert s.count('int main(int argc,char**argv)')==1
s=s.replace('int main(int argc,char**argv)','int legacy_main(int argc,char**argv)',1)
s+=r'''
/* Same input positions for student and frozen teacher.
   Teacher is a separate reference, never a master copy of student weights. */
int main(int argc,char**argv){
 if(argc<2 || (strcmp(argv[1],"fit") && strcmp(argv[1],"compare")))return legacy_main(argc,argv);
 int fit=!strcmp(argv[1],"fit");
 if(argc!=(fit?10:6))die("fit student teacher corpus samples lr seed scope objective / compare student teacher corpus samples");
 init_exp();
 load(argv[3],0);teacher=m;
 load(argv[2],0);
 uint32_t count;Row*r=data(argv[4],&count);
 uint64_t total=number(argv[5],1000000);
 if(!total)die("samples must be positive");
 int lr=1,objective=0;
 if(fit){lr=(int)number(argv[6],1000000);if(!lr)die("lr must be positive");
 rng=number(argv[7],UINT64_MAX);if(!rng)rng=1;
 qrng=rng^UINT64_C(0x9e3779b97f4a7c15);if(!qrng)qrng=1;
 output_only=(int)number(argv[8],1);
 objective=(int)number(argv[9],2);method=2;
 }else rng=1234567;
 State *a=malloc(sizeof *a),*b=malloc(sizeof *b);
 if(!a||!b)die("oom");
 uint64_t agree=0,gold=0,tgold=0,prob=0,l1=0;
 for(uint64_t i=0;i<total;i++){
  Row*x=&r[rnd()%count];uint32_t pos=x->start+rnd()%(x->n-x->start);
  int y=x->id[pos];
  student=m;m=teacher;example(a,x,pos);m=student;example(b,x,pos);
  int t=argmax(a->logit,V),p=argmax(b->logit,V);
  agree+=t==p;gold+=y==p;tgold+=y==t;prob+=b->prob[y];
  for(int j=0;j<V;j++)l1+=llabs((L)a->prob[j]-b->prob[j]);
  if(fit){
   soft_target=objective!=0;
   if(soft_target)for(int j=0;j<V;j++)targets[j]=objective==1?a->prob[j]:(a->prob[j]+(j==y?S:0))/2;
   learn(b,y,lr);
  }
 }
 if(fit)save(argv[2]);
 printf("{\"agreement_permille\":%llu,\"gold_permille\":%llu,\"teacher_gold_permille\":%llu,\"gold_probability_permille\":%llu,\"distribution_l1_permille\":%llu,\"changes\":%d}\n",
 (unsigned long long)(agree*1000/total),(unsigned long long)(gold*1000/total),(unsigned long long)(tgold*1000/total),(unsigned long long)(prob*1000/(total*S)),(unsigned long long)(l1*1000/(total*S)),changed);
 for(uint32_t i=0;i<count;i++)free(r[i].id);free(r);free(a);free(b);return 0;
}
'''
Path('eq_distill/core.c').write_text(s)
PY
venv/bin/python eq_distill_build.py
cc -std=c11 -O3 -march=native -Wall -Wextra eq_distill/core.c -o eq_distill/core
cat > eq_distill_run.py <<'PY'
import argparse,csv,hashlib,itertools,json,random,shutil,struct,subprocess,tempfile,time
from pathlib import Path
import eq_lab_run as lab
import eq_run
ROOT=Path('data/eq_distill')
EQ=Path('data/aalm_eq')
CORE='./eq_distill/core'
REF=EQ/'int32.bin'
SRC=EQ/'int3.bin'
def call(*args):
    return json.loads(subprocess.check_output([CORE,*map(str,args)],text=True))
def key(row):
    n,start=struct.unpack_from('<II',row)
    return row[8:8+2*start]
def prepare():
    corpus=Path('data/dialogue_v15/train.bin')
    if not corpus.exists():corpus=Path('data/train.bin')
    forbidden={key(r) for name in ('validation','test') for r in eq_run.readrows(EQ/(name+'.bin'))}
    groups={}
    for r in eq_run.readrows(corpus):
        k=key(r)
        if k not in forbidden:groups.setdefault(k,[]).append(r)
    keys=sorted(groups,key=lambda k:hashlib.sha256(k).digest())
    if len(keys)<20:raise RuntimeError('Insufficient calibration corpus')
    cut=max(1,len(keys)//5)
    for name,ks in [('calibration',keys[:cut]),('support',keys[cut:])]:
        eq_run.write_rows(ROOT/(name+'.bin'),[r for k in ks for r in groups[k]])
    print('Calibration questions:',cut,'Support questions:',len(keys)-cut,flush=True)
def compare(p,ds,n):return call('compare',p,REF,ds,n)
def savecsv(path,rows):
    with path.open('w',newline='',encoding='utf-8') as f:
        keys=list(dict.fromkeys(k for r in rows for k in r))
        w=csv.DictWriter(f,fieldnames=keys);w.writeheader();w.writerows(rows)
def sweep(a):
    prepare()
    lab.verify(SRC)
    hashes={str(p):hashlib.sha256(p.read_bytes()).hexdigest() for p in (SRC,REF)}
    calibration=ROOT/'calibration.bin'
    support=ROOT/'support.bin'
    base=compare(SRC,calibration,a.samples)
    print('INT3 calibration baseline:',base,flush=True)
    records=[]
    # Fresh checkpoint for every run. lr_divisor increases as actual step decreases.
    best=None
    for objective,scope,lr,seed in itertools.product((0,1,2),(0,1),(32,128,512,2048),range(42,42+a.seeds)):
        with tempfile.TemporaryDirectory(dir=ROOT) as td:
            model=Path(td)/'m.bin';shutil.copy2(SRC,model)
            start=time.perf_counter_ns()
            info=call('fit',model,REF,support,a.steps,lr,seed,scope,objective)
            ms=(time.perf_counter_ns()-start)//1000000
            lab.verify(model)
            r=compare(model,calibration,a.samples)
            r.update(objective=('gold','soft_teacher','mixed')[objective],scope=('all','output')[scope],lr_divisor=lr,seed=seed,steps=a.steps,train_ms=ms,changes=info['changes'])
            records.append(r);print(json.dumps(r),flush=True)
            # Optimize fidelity only on calibration, with bounded degradation of gold accuracy.
            if r['gold_permille']>=base['gold_permille']-5:
                rank=(r['agreement_permille'],-r['distribution_l1_permille'],r['gold_permille'])
                if best is None or rank>best[0]:
                    best=(rank,dict(r));shutil.copy2(model,ROOT/'best_trial.bin')
    savecsv(ROOT/'calibration_trials.csv',records)
    # Choose no adaptation when every candidate is worse than frozen INT3.
    base_rank=(base['agreement_permille'],-base['distribution_l1_permille'],base['gold_permille'])
    accepted=best is not None and best[0]>base_rank
    shutil.copy2(ROOT/'best_trial.bin' if accepted else SRC,ROOT/'selected.bin')
    lab.verify(ROOT/'selected.bin')
    report={'accepted':accepted,'selected':best[1] if accepted else 'frozen INT3','calibration_baseline':base,'results':{}}
    # Validation is report-only, never used to choose the candidate.
    for name,p in [('int32',REF),('int4',EQ/'int4.bin'),('int3',SRC),('selected',ROOT/'selected.bin')]:
        report['results'][name]=compare(p,EQ/'validation.bin',a.samples)
        print('VALIDATION',name,report['results'][name],flush=True)
    (ROOT/'report.json').write_text(json.dumps(report,indent=2))
    assert all(hashlib.sha256(Path(p).read_bytes()).hexdigest()==h for p,h in hashes.items())
    print('Accepted on calibration:',accepted,'Report:',ROOT/'report.json')
def main():
    p=argparse.ArgumentParser();p.add_argument('mode',choices=['sweep','test','play'])
    p.add_argument('--steps',type=int,default=1024)
    p.add_argument('--samples',type=int,default=5000)
    p.add_argument('--seeds',type=int,default=2)
    a=p.parse_args()
    if min(a.steps,a.samples,a.seeds)<1:p.error('Positive settings required')
    if a.mode=='sweep':sweep(a)
    elif a.mode=='test':
        lab.verify(ROOT/'selected.bin')
        for name,path in [('int32',REF),('int4',EQ/'int4.bin'),('int3',SRC),('selected',ROOT/'selected.bin')]:
            print('TEST',name,compare(path,EQ/'test.bin',a.samples))
    else:
        lab.verify(ROOT/'selected.bin')
        while True:
            try:q=input('You: ').strip()
            except (EOFError,KeyboardInterrupt):break
            if q=='/quit':break
            print('INT32:',lab.gen(REF,q))
            print('INT3:',lab.gen(SRC,q))
            print('INT3 selected:',lab.gen(ROOT/'selected.bin',q))
if __name__=='__main__':main()
PY
cat > eq_distill.sh <<'START'
#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
exec venv/bin/python eq_distill_run.py "$@"
START
chmod +x eq_distill.sh
venv/bin/python -m py_compile eq_distill_build.py eq_distill_run.py
venv/bin/python - <<'PY'
import tempfile,shutil
from pathlib import Path
import eq_distill_run as d
with tempfile.TemporaryDirectory() as td:
    p=Path(td)/'m.bin';shutil.copy2(d.SRC,p)
    a=d.compare(d.REF,'data/aalm_eq/validation.bin',16)
    assert a['agreement_permille']==1000 and a['distribution_l1_permille']==0
    d.call('fit',p,d.REF,'data/train.bin',8,128,42,1,1)
    d.lab.verify(p)
print('Teacher identity and INT3 grid smoke tests passed')
PY
./eq_distill.sh sweep
