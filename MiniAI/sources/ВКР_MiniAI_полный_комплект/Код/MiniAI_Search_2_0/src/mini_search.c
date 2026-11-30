#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <ctype.h>
#include <math.h>
#include <time.h>

#define MAX_FACTS 512
#define MAX_GROUPS 128
#define MAX_TOKENS 48
#define MAX_WORD 72
#define MAX_LINE 4096
#define MAX_ANSWER 1024
#define MAX_SYNONYMS 40
#define MAX_INPUT 2048

typedef struct {char s[MAX_WORD];} Word;
typedef struct {char id[64],answer[MAX_ANSWER];Word terms[MAX_TOKENS];int n;} Fact;
typedef struct {Word words[MAX_SYNONYMS];int n;} Group;
typedef struct {Fact facts[MAX_FACTS];int n;Group groups[MAX_GROUPS];int ng;} KB;
typedef struct {int index;double score,runner;int matched;char stage[16];} Result;

/* Fixed UTF-8 decoder: malformed sequences are rejected, not interpreted as commands. */
static int decode(const unsigned char *p,size_t n,size_t *step,uint32_t *cp){
 if(!n)return 0;
 unsigned c=p[0];if(c<0x80){*step=1;*cp=c;return c!=0;}
 int len=c>=0xC2&&c<=0xDF?2:c>=0xE0&&c<=0xEF?3:c>=0xF0&&c<=0xF4?4:0;
 if(!len||(size_t)len>n)return 0;
 uint32_t v=c&((1u<<(7-len))-1u);
 for(int i=1;i<len;i++){if((p[i]&0xC0)!=0x80)return 0;v=(v<<6)|(p[i]&0x3F);}
 if(v<(len==2?0x80u:len==3?0x800u:0x10000u)||v>0x10FFFFu||(v>=0xD800u&&v<=0xDFFFu))return 0;
 *step=(size_t)len;*cp=v;return 1;
}
static int encode(uint32_t cp,char *dst,size_t cap){
 if(cp<128){if(cap<2)return 0;dst[0]=(char)cp;dst[1]=0;return 1;}
 if(cp<2048){if(cap<3)return 0;dst[0]=(char)(0xC0|(cp>>6));dst[1]=(char)(0x80|(cp&63));dst[2]=0;return 2;}
 if(cp<65536){if(cap<4)return 0;dst[0]=(char)(0xE0|(cp>>12));dst[1]=(char)(0x80|((cp>>6)&63));dst[2]=(char)(0x80|(cp&63));dst[3]=0;return 3;}
 if(cap<5)return 0;
 dst[0]=(char)(0xF0|(cp>>18));dst[1]=(char)(0x80|((cp>>12)&63));dst[2]=(char)(0x80|((cp>>6)&63));dst[3]=(char)(0x80|(cp&63));dst[4]=0;return 4;
}
static int letter(uint32_t c){return (c>='0'&&c<='9')||(c>='a'&&c<='z')||(c>='A'&&c<='Z')||(c>=0x410&&c<=0x44F)||c==0x401||c==0x451;}
static int normalize(const char *s,Word *out,int cap){
 size_t n=strlen(s),i=0;int count=0;size_t used=0;char tmp[MAX_WORD];
 if(n>=MAX_LINE)return -1;
 while(i<n){size_t st=0;uint32_t cp=0;
  if(!decode((const unsigned char*)s+i,n-i,&st,&cp))return -1;
  i+=st;
  if(cp==0x451||cp==0x401)cp=0x435;
  else if(cp>=0x410&&cp<=0x42F)cp+=32;
  else if(cp>='A'&&cp<='Z')cp+=32;
  if(letter(cp)){
   char enc[5];int z=encode(cp,enc,sizeof enc);if(!z||used+(size_t)z>=sizeof tmp)return -1;
   memcpy(tmp+used,enc,(size_t)z);used+=(size_t)z;
  }else if(used){
   if(count>=cap)return -1;
   tmp[used]=0;strcpy(out[count++].s,tmp);used=0;
  }
 }
 if(used){if(count>=cap)return -1;
   tmp[used]=0;strcpy(out[count++].s,tmp);}
 return count;
}
static void strip_line(char *s){size_t n=strlen(s);while(n&&(s[n-1]=='\r'||s[n-1]=='\n'))s[--n]=0;}
static int read_safe(FILE *f,char *line,size_t cap){
 if(!fgets(line,(int)cap,f))return 0;
 if(!strchr(line,'\n')&&!feof(f)){int c;while ((c = fgetc(f)) != EOF && c != '\n') {
   /* Skip the rest of an oversized input line. */
  }return -1;}
 strip_line(line);return 1;
}
static int load_facts(KB *kb,const char *path){
 FILE *f=fopen(path,"rb");if(!f){perror(path);return 0;}
 char line[MAX_LINE];int nr=0,ok=1;while(1){int r=read_safe(f,line,sizeof line);if(!r)break;nr++;
  if(r<0){fprintf(stderr,"Слишком длинная строка данных: %d\n",nr);ok=0;break;}
  if(!line[0]||line[0]=='#')continue;
  char *t1=strchr(line,'\t');if(!t1){ok=0;break;}*t1++=0;
  char *t2=strchr(t1,'\t');if(!t2||strchr(t2+1,'\t')){ok=0;break;}*t2++=0;
  if(!*line||!*t1||!*t2||strlen(line)>=64||strlen(t2)>=MAX_ANSWER||kb->n>=MAX_FACTS){ok=0;break;}
  Fact *x=&kb->facts[kb->n];strcpy(x->id,line);strcpy(x->answer,t2);
  x->n=normalize(t1,x->terms,MAX_TOKENS);if(x->n<=0){ok=0;break;}
  for(int j=0;j<kb->n;j++)if(!strcmp(kb->facts[j].id,x->id)){ok=0;break;}
  if(!ok)break;
  kb->n++;
 }
 fclose(f);if(!ok)fprintf(stderr,"Неверная запись knowledge.tsv, строка %d\n",nr);
 return ok&&kb->n>0;
}
static int load_synonyms(KB *kb,const char *path){
 FILE *f=fopen(path,"rb");if(!f){perror(path);return 0;}char line[MAX_LINE];int nr=0,ok=1;
 while(1){int r=read_safe(f,line,sizeof line);if(!r)break;nr++;if(r<0){ok=0;break;}
  if(!line[0]||line[0]=='#')continue;
  if(kb->ng>=MAX_GROUPS){ok=0;break;}
  Group *g=&kb->groups[kb->ng];char *save=NULL;char *s=strtok_r(line,"|",&save);
  while(s){Word t[2];int n=normalize(s,t,2);if(n!=1||g->n>=MAX_SYNONYMS){ok=0;break;}g->words[g->n++]=t[0];s=strtok_r(NULL,"|",&save);}
  if(!ok||g->n<2){ok=0;break;}kb->ng++;
 }
 fclose(f);if(!ok)fprintf(stderr,"Неверный словарь синонимов, строка %d\n",nr);return ok;
}
static int same(const char *a,const char *b){return strcmp(a,b)==0;}
static int synonym(const KB *kb,const char *a,const char *b){
 for(int i=0;i<kb->ng;i++){int aa=0,bb=0;const Group *g=&kb->groups[i];for(int j=0;j<g->n;j++){
  aa|=same(a,g->words[j].s);bb|=same(b,g->words[j].s);
 }if(aa&&bb)return 1;}return 0;
}
static int codepoints(const char *s,uint32_t *dst,int cap){int n=0;size_t i=0,len=strlen(s);while(i<len){size_t z;uint32_t cp;if(!decode((const unsigned char*)s+i,len-i,&z,&cp)||n>=cap)return -1;dst[n++]=cp;i+=z;}return n;}
/* Only edit distance <=1 for words >=5 characters. This avoids broad accidental matches. */
static int near(const char *a,const char *b){
 uint32_t x[72],y[72];int n=codepoints(a,x,72),m=codepoints(b,y,72);
 if(n<5||m<5||abs(n-m)>1)return 0;
 int i=0,j=0,errors=0;
 while(i<n&&j<m){if(x[i]==y[j]){i++;j++;continue;}if(++errors>1)return 0;
  if(n>m)i++;else if(m>n)j++;else{i++;j++;}
 }return errors+(i<n)+(j<m)<=1;
}
static int stopword(const char *s){
 static const char *xs[]={"сколько","какова","каков","какая","какое","мне","мой","моя","мое","мои","у","меня","в","на","за","и","а","по","про","это","есть","ли","могу","можно","пожалуйста","скажи","расскажи","подскажи","что","где","когда","как","сто","о",NULL};
 for(int i=0;xs[i];i++)if(same(s,xs[i]))return 1;
 return 0;
}
static int query_unsafe(Word *t,int n){
 /* Protect against executing embedded commands/negation or answering an unrelated request as a fact. */
 static const char *neg[]={"не","нет","никогда","без","отмени","удали","выключи","удалить","изменить","поменяй","установи","включи",NULL};
 for(int i=0;i<n;i++)for(int j=0;neg[j];j++)if(same(t[i].s,neg[j]))return 1;
 return 0;
}
static int effective_query(const char *s,Word *out,int *total){
 Word t[MAX_TOKENS];int n=normalize(s,t,MAX_TOKENS);if(n<0)return -1;if(query_unsafe(t,n))return -1;
 int k=0;for(int i=0;i<n;i++)if(!stopword(t[i].s)){
  int dup=0;for(int j=0;j<k;j++)if(same(t[i].s,out[j].s))dup=1;
  if(!dup)out[k++]=t[i];
 }
 *total=k;return 0;
}
static double similarity(const KB *kb,const char *a,const char *b,int mode,int *kind){
 if(same(a,b)){*kind=1;return 1.;}
 if(mode==0)return 0.;
 if(synonym(kb,a,b)){*kind=2;return .90;}
 if(mode>=2&&near(a,b)){*kind=3;return .68;}
 return 0.;
}
/* Answer-aware index. An inverted posting for each distinct reference term is
 * built once. Queries may expand terms via the same synonym/typo rules as the
 * full verifier. The rarest posting is a SUPERSET of fully matching facts.
 * Only if every member of that superset has the identical COMPLETE answer
 * string may we stop at the first fully verified witness.
 * Never infer answer equivalence from a matching number alone. */
#define POST_WORDS ((MAX_FACTS+63)/64)
typedef struct { Word term; uint64_t posting[POST_WORDS]; } Entry;
typedef struct { Entry *v; size_t n, cap; } Inverted;
typedef struct { uint64_t candidates, verified, early, groups; } SearchStats;
static void free_index(Inverted *ix){free(ix->v);memset(ix,0,sizeof(*ix));}
static int build_index(const KB *kb,Inverted *ix){
 memset(ix,0,sizeof(*ix));
 for(int f=0;f<kb->n;f++)for(int t=0;t<kb->facts[f].n;t++){
  const char *w=kb->facts[f].terms[t].s;size_t i=0;
  for(;i<ix->n;i++)if(same(ix->v[i].term.s,w))break;
  if(i==ix->n){
   if(ix->n==ix->cap){size_t nc=ix->cap?ix->cap*2:32;
    if(nc>SIZE_MAX/sizeof(Entry)){free_index(ix);return 0;}
    Entry *next=realloc(ix->v,nc*sizeof(*next));if(!next){free_index(ix);return 0;}
    ix->v=next;ix->cap=nc;
   }
   memset(&ix->v[i],0,sizeof(ix->v[i]));ix->v[i].term=kb->facts[f].terms[t];ix->n++;
  }
  ix->v[i].posting[(unsigned)f/64]|=UINT64_C(1)<<((unsigned)f%64);
 }
 return 1;
}
static unsigned bits_count(uint64_t x){unsigned n=0;while(x){x&=x-1;n++;}return n;}
static int bit_first(uint64_t b){int i=0;while(!(b&UINT64_C(1))){b>>=1;i++;}return i;}
static int candidate_masks(const KB *kb,const Inverted *ix,const Word *q,int nq,
                           int mode,uint64_t *out,SearchStats *st){
 uint64_t smallest[POST_WORDS]={0};unsigned least=UINT32_MAX;
 for(int i=0;i<nq;i++){
  uint64_t mask[POST_WORDS]={0};
  for(size_t v=0;v<ix->n;v++){
   int kind=0;
   if(similarity(kb,q[i].s,ix->v[v].term.s,mode,&kind)>0){
    for(int w=0;w<POST_WORDS;w++)mask[w]|=ix->v[v].posting[w];
   }
  }
  unsigned count=0;for(int w=0;w<POST_WORDS;w++)count+=bits_count(mask[w]);
  if(!count)return 0;
  if(count<least){least=count;memcpy(smallest,mask,sizeof smallest);}
 }
 memcpy(out,smallest,sizeof smallest);
 if(st)st->candidates+=least;
 return 1;
}
static double fact_score(const KB *kb,const Word *q,int nq,int mode,int f){
 double sum=0.;const Fact *x=&kb->facts[f];
 for(int i=0;i<nq;i++){
  double best=0.;
  for(int j=0;j<x->n;j++){
   int kind=0;double v=similarity(kb,q[i].s,x->terms[j].s,mode,&kind);
   if(v>best)best=v;
  }
  if(best<=0)return -1.;
  sum+=best;
 }
 double score=sum/nq;
 return score>=.64?score:-1.;
}
/* Reference verifies every candidate. At answer level, repeated identical
 * strings are not conflicting evidence. Distinct answers within .16 of the
 * best score are ambiguous. */
static Result index_pass(const KB *kb,const Inverted *ix,const char *question,
                         int mode,int stop,SearchStats *st){
 Result res={-1,0.,0.,0,"none"};Word q[MAX_TOKENS];int nq=0;
 if(effective_query(question,q,&nq)<0||!nq)return res;
 if(nq==1&&(same(q[0].s,"интернет")||same(q[0].s,"тариф")||same(q[0].s,"связь")))return res;
 uint64_t mask[POST_WORDS]={0};
 if(!candidate_masks(kb,ix,q,nq,mode,mask,st))return res;
 int homogeneous=1,first=-1;
 if(stop){
  for(int w=0;w<POST_WORDS;w++){
   uint64_t b=mask[w];while(b){int f=w*64+bit_first(b);b&=b-1;
    if(f>=kb->n)continue;
    if(first<0)first=f;
    else if(strcmp(kb->facts[f].answer,kb->facts[first].answer)){homogeneous=0;break;}
   }
   if(!homogeneous)break;
  }
 }
 /* In the homogeneous case, any full witness proves the unique answer.
  * Otherwise, verify every candidate, tracking the best two DISTINCT answers. */
 int best=-1;double top=-1.,runner=-1.;
 for(int w=0;w<POST_WORDS;w++){
  uint64_t b=mask[w];while(b){int f=w*64+bit_first(b);b&=b-1;
   if(f>=kb->n)continue;
   if(st)st->verified++;
   double score=fact_score(kb,q,nq,mode,f);
   if(score<0)continue;
   if(stop&&homogeneous){
    if(st)st->early++;
    res.index=f;res.score=score;res.matched=nq;
    strcpy(res.stage,mode==2?"typo":mode==1?"synonym":"exact");
    return res;
   }
   if(best<0){best=f;top=score;continue;}
   if(!strcmp(kb->facts[f].answer,kb->facts[best].answer)){
    if(score>top){top=score;best=f;}
   }else if(score>top){
    if(top>runner)runner=top;
    top=score;best=f;
   }else if(score>runner)runner=score;
  }
 }
 if(best<0||top<.64||(runner>=0&&top-runner<.16))return res;
 res.index=best;res.score=top;res.runner=runner;res.matched=nq;
 strcpy(res.stage,mode==2?"typo":mode==1?"synonym":"exact");
 return res;
}
static Result find_indexed(const KB *kb,const Inverted *ix,const char *q,
                           int stop,SearchStats *st){
 Result r=index_pass(kb,ix,q,1,stop,st);
 return r.index<0?index_pass(kb,ix,q,2,stop,st):r;
}
static Result find_pass(const KB *kb,const char *question,int mode);
static Result find_original(const KB *kb,const char *question,int mode){
 Result r=find_pass(kb,question,mode?1:0);
 return mode&&r.index<0?find_pass(kb,question,2):r;
}
static Result find_pass(const KB *kb,const char *question,int mode){
 Result res={-1,0.,0.,0,"none"};Word q[MAX_TOKENS];int nq=0;if(effective_query(question,q,&nq)<0||!nq)return res;
 if(nq==1&&(same(q[0].s,"интернет")||same(q[0].s,"тариф")||same(q[0].s,"связь")))return res;
 double top=-1.,runner=-1.;int which=-1,matched=0,stage=0;
 for(int f=0;f<kb->n;f++){
  double sum=0.;int count=0,method=0;
  for(int i=0;i<nq;i++){
   double best=0.;int kind=0;
   for(int j=0;j<kb->facts[f].n;j++){
    int z=0;double v=similarity(kb,q[i].s,kb->facts[f].terms[j].s,mode,&z);
    if(v>best){best=v;kind=z;}
   }
   if(best>0){sum+=best;count++;if(kind>method)method=kind;}
  }
  double score=sum/(double)nq;
  if(count!=nq||score<.60)continue;
  if(score>top+1e-9){runner=top;top=score;which=f;matched=count;stage=method;}
  else if(score>runner)runner=score;
 }
 if(which<0||top<.64||(runner>=0&&top-runner<.16))return res;
 res.index=which;res.score=top;res.runner=runner;res.matched=matched;
 strcpy(res.stage,stage==3?"typo":stage==2?"synonym":"exact");return res;
}
static void answer(const KB *kb,const Inverted *ix,const char *q,int mode,int engine,int verbose,int stats_flag){
 SearchStats st={0};
 Result r=engine==0?find_original(kb,q,mode):find_indexed(kb,ix,q,engine==2,&st);
 if(stats_flag)fprintf(stderr,"stats engine=%s candidates=%llu verified=%llu early=%llu\n",engine==0?"original":engine==1?"full":"stop",(unsigned long long)st.candidates,(unsigned long long)st.verified,(unsigned long long)st.early);
 if(r.index<0){puts("Не нашёл достаточно однозначного ответа в локальной базе знаний.");return;}
 printf("%s\n",kb->facts[r.index].answer);
 if(verbose)printf("[источник: %s; совпадение: %.2f; метод: %s]\n",kb->facts[r.index].id,r.score,r.stage);
}
static double now(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return (double)t.tv_sec+1e-9*(double)t.tv_nsec;}
static int benchmark(const KB *kb,const Inverted *ix,const char *path,int iters,int mode,int engine){
 FILE *f=fopen(path,"rb");if(!f){perror(path);return 1;}
 char qs[256][MAX_INPUT];int n=0;while(n<256){int r=read_safe(f,qs[n],sizeof qs[n]);if(!r)break;if(r<0){fputs("Слишком длинный запрос\n",stderr);fclose(f);return 1;}if(qs[n][0])n++;}
 fclose(f);if(n<1)return 1;volatile int found=0;SearchStats all={0};double t0=now();
 for(int k=0;k<iters;k++)for(int i=0;i<n;i++){SearchStats st={0};Result r=engine==0?find_original(kb,qs[i],mode):find_indexed(kb,ix,qs[i],engine==2,&st);found+=(r.index>=0);all.candidates+=st.candidates;all.verified+=st.verified;all.early+=st.early;}
 double secs=now()-t0;printf("mode=%s engine=%s queries=%d repeats=%d resolved=%d time_ms=%.3f us_per_query=%.3f\n",mode?"smart":"baseline",engine==0?"original":engine==1?"full":"stop",n,iters,found,secs*1000.,secs*1e6/(n*iters));printf("stats candidates=%llu verified=%llu early=%llu\n",(unsigned long long)all.candidates,(unsigned long long)all.verified,(unsigned long long)all.early);return 0;
}
static void usage(const char *argv){fprintf(stderr,"Использование: %s [--data PATH] [--synonyms PATH] [--baseline] [--engine original|full|stop] [--stats] [--ask \"Вопрос\"] [--benchmark questions.txt N] [--quiet]\n",argv);}
int main(int argc,char **argv){
 const char *data="data/knowledge.tsv",*sy="data/synonyms.txt",*ask=NULL,*bench=NULL;int baseline=0,quiet=0,rounds=1000,engine=2,stats_flag=0;
 for(int i=1;i<argc;i++){
  if(!strcmp(argv[i],"--data")&&i+1<argc)data=argv[++i];
  else if(!strcmp(argv[i],"--synonyms")&&i+1<argc)sy=argv[++i];
  else if(!strcmp(argv[i],"--ask")&&i+1<argc)ask=argv[++i];
  else if(!strcmp(argv[i],"--benchmark")&&i+2<argc){bench=argv[++i];rounds=atoi(argv[++i]);if(rounds<1||rounds>100000){usage(argv[0]);return 2;}}
  else if(!strcmp(argv[i],"--baseline"))baseline=1;
  else if(!strcmp(argv[i],"--engine")&&i+1<argc){const char *e=argv[++i];engine=!strcmp(e,"original")?0:!strcmp(e,"full")?1:!strcmp(e,"stop")?2:-1;if(engine<0){usage(argv[0]);return 2;}}
  else if(!strcmp(argv[i],"--quiet"))quiet=1;
  else if(!strcmp(argv[i],"--stats"))stats_flag=1;
  else{usage(argv[0]);return 2;}
 }
 KB *kb=calloc(1,sizeof(*kb));if(!kb)return 1;
 int ok=load_facts(kb,data)&&load_synonyms(kb,sy);if(!ok){free(kb);return 1;}
 Inverted ix={0};if(!build_index(kb,&ix)){free(kb);return 1;}
 if(bench){int r=benchmark(kb,&ix,bench,rounds,baseline?0:1,engine);free_index(&ix);free(kb);return r;}
 if(ask){if(strlen(ask)>=MAX_INPUT){puts("Слишком длинный запрос. Ничего не выполняется.");free_index(&ix);free(kb);return 2;}answer(kb,&ix,ask,baseline?0:1,engine,!quiet,stats_flag);free_index(&ix);free(kb);return 0;}
 puts("MiniAI Search 2.0 — локальные ответы из файла. Выход: /exit");
 char line[MAX_INPUT];while(1){fputs("Вы> ",stdout);fflush(stdout);
  int r=read_safe(stdin,line,sizeof line);if(!r)break;
  if(r<0){puts("Слишком длинный ввод полностью отклонён.");continue;}
  if(!strcmp(line,"/exit"))break;
  answer(kb,&ix,line,baseline?0:1,engine,!quiet,stats_flag);
 }
 free_index(&ix);free(kb);return 0;
}
