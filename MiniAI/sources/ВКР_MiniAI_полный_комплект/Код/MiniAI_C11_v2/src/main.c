#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>
#include <stdbool.h>
#include <errno.h>
#include <time.h>
#include <stdint.h>
#define LIMIT 2048
#define TOKENS 160
#define WORD 96
typedef struct {int brightness,volume,wifi,bluetooth,dark;time_t timer;} State;
typedef struct {char w[TOKENS][WORD];int n;bool question,compound;} Input;
static bool is(const char *a,const char *b){return strcmp(a,b)==0;}
static bool starts(const char *a,const char *b){return strncmp(a,b,strlen(b))==0;}
static bool has(const Input *p,const char *s){for(int i=0;i<p->n;i++)if(is(p->w[i],s))return true;return false;}
static bool hasp(const Input *p,const char *s){for(int i=0;i<p->n;i++)if(starts(p->w[i],s))return true;return false;}
/* Russian UTF-8 casefold; reject invalid encodings and truncated words. */
static bool lex(const char *s,Input *p){
 memset(p,0,sizeof(*p));int k=-1;size_t i=0;
 while(s[i]){
  unsigned char a=(unsigned char)s[i];
  if(a<128&&(isspace(a)||a==','||a==';'||a=='.'||a=='?'||a=='!'||a=='"'||a==':'||a=='('||a==')')){
   if(a=='?')p->question=true;
   if(a==','||a==';')p->compound=true;
   k=-1;i++;continue;
  }
  if(a=='-' && !(s[i+1]>='0'&&s[i+1]<='9'&&k==-1)){k=-1;i++;continue;}
  if(k==-1){if(p->n>=TOKENS)return false;k=0;p->n++;}
  char *w=p->w[p->n-1];
  if(a<128){if(!isalnum(a)&&a!='-')return false;if(k+1>=WORD)return false;w[k++]=(char)tolower(a);w[k]=0;i++;continue;}
  if((a!=0xd0&&a!=0xd1)||!s[i+1])return false;
  unsigned char b=(unsigned char)s[i+1];if(b<0x80||b>0xbf)return false;
  unsigned char c=a,d=b;
  if(a==0xd0&&b>=0x90&&b<=0x9f){d=b+0x20;}
  else if(a==0xd0&&b>=0xa0&&b<=0xaf){c=0xd1;d=b-0x20;}
  else if((a==0xd0&&b==0x81)||(a==0xd1&&b==0x91)){c=0xd0;d=0xb5;}
  else if(!((a==0xd0&&b>=0xb0)||(a==0xd1&&b<=0x8f)))return false;
  if(k+2>=WORD)return false;
  w[k++]=(char)c;w[k++]=(char)d;w[k]=0;i+=2;
 }
 return p->n>0;
}
static bool num(const char *s,long *v){if(!*s)return false;for(const char *q=s;*q;q++)if(!isdigit((unsigned char)*q))return false;errno=0;char *end;long n=strtol(s,&end,10);if(errno||*end||n<0||n>100000)return false;*v=n;return true;}
static bool looks_number(const char *s){return isdigit((unsigned char)s[0])||s[0]=='-'||s[0]=='+';}
static int limit_pct(int x){return x<0?0:x>100?100:x;}
static void status(const State *s){printf("Тестовые настройки: яркость=%d%%, громкость=%d%%, Wi-Fi=%s, Bluetooth=%s, темная тема=%s\n",s->brightness,s->volume,s->wifi?"вкл":"выкл",s->bluetooth?"вкл":"выкл",s->dark?"вкл":"выкл");}
static void help(void){puts("Офлайн-демо: время; таймер на 1 час 30 минут; отменить таймер; сколько осталось таймера; яркость 60; увеличь яркость на 10; увеличь яркость до 80; громкость 40; включи/выключи wifi, bluetooth, темную тему; какие настройки. Никаких системных изменений.");}
static bool is_info(const Input *p){return p->question||has(p,"что")||has(p,"как")||has(p,"почему")||has(p,"зачем")||has(p,"можно")||has(p,"означает")||has(p,"объясни")||has(p,"расскажи");}
static bool is_neg(const Input *p){return has(p,"не")||has(p,"нельзя")||has(p,"никогда")||has(p,"без")||has(p,"запрещаю");}
static bool is_multi(const Input *p){return p->compound||has(p,"и")||has(p,"потом")||has(p,"затем")||has(p,"также");}
static bool duration(const Input *p,long *out){
 long total=0;int parts=0;
 for(int i=0;i<p->n;i++){
  const char *w=p->w[i];
  if(starts(w,"таймер")||is(w,"поставь")||is(w,"поставить")||is(w,"установи")||is(w,"установить")||is(w,"заведи")||is(w,"запусти")||is(w,"на")||is(w,"пожалуйста"))continue;
  long v;if(!num(w,&v)||i+1>=p->n)return false;
  const char *unit=p->w[++i];long factor=0;
  if(starts(unit,"секунд")||starts(unit,"сек"))factor=1;
  else if(starts(unit,"минут")||starts(unit,"мин"))factor=60;
  else if(starts(unit,"час"))factor=3600;
  else return false;
  if(v<=0||v>86400/factor||total>86400-v*factor)return false;
  total+=v*factor;parts++;if(parts>3)return false;
 }
 if(!parts)return false;
 *out=total;return true;
}
static bool timer_cancel(const Input *p){bool verb=false;
 for(int i=0;i<p->n;i++){
  const char *w=p->w[i];
  if(starts(w,"отмен")||starts(w,"сброс")||starts(w,"удал")){if(verb)return false;verb=true;}
  else if(!starts(w,"таймер")&&!is(w,"пожалуйста"))return false;
 }return verb;
}
static bool timer_query(const Input *p){
 for(int i=0;i<p->n;i++){
  const char *w=p->w[i];
  if(!starts(w,"таймер")&&!starts(w,"остал")&&!is(w,"сколько")&&!is(w,"до")&&!is(w,"конца")&&!is(w,"статус")&&!is(w,"проверь"))return false;
 }return true;
}
static bool toggle(const Input *p,int *value){int verb=0,object=0;
 for(int i=0;i<p->n;i++){
  const char *w=p->w[i];
  if(starts(w,"включ")||starts(w,"активир")||is(w,"on")){if(verb)return false;verb=1;}
  else if(starts(w,"выключ")||starts(w,"отключ")||starts(w,"деактивир")||is(w,"off")){if(verb)return false;verb=-1;}
  else if(is(w,"wifi")||is(w,"вайфай")||is(w,"bluetooth")||is(w,"блютуз")||is(w,"блютус")||is(w,"wi")||is(w,"fi")||starts(w,"темн")||is(w,"тема")||is(w,"тему")||is(w,"пожалуйста"))object++;
  else return false;
 }
 if(!verb||!object)return false;
 *value=verb==1;return true;
}
/* mode=0 absolute; mode=1 delta; mode=2 query */
static bool percent(const Input *p,int *mode,long *value){int verb=0,numbers=0;bool to=false,by=false;long v=0;
 for(int i=0;i<p->n;i++){
  const char *w=p->w[i];
  if(starts(w,"ярк")||starts(w,"громк")||is(w,"звук")||is(w,"пожалуйста")||is(w,"сделай")||starts(w,"процент"))continue;
  if(is(w,"до")){to=true;continue;}
  if(is(w,"на")){by=true;continue;}
  if(starts(w,"увелич")||starts(w,"прибав")||starts(w,"подним")||is(w,"громче")){if(verb)return false;verb=1;continue;}
  if(starts(w,"уменьш")||starts(w,"убав")||starts(w,"сниз")||is(w,"тише")){if(verb)return false;verb=-1;continue;}
  if(looks_number(w)){if(!num(w,&v)||numbers++)return false;continue;}
  return false;
 }
 if(to&&by)return false;
 if(numbers){if(v>100)return false;if(verb){if(to){*mode=0;*value=v;return true;}if(by){*mode=1;*value=v*verb;return true;}return false;}
  if(to||by)return false;
  *mode=0;*value=v;return true;}
 if(to||by)return false;
 if(verb){*mode=1;*value=verb*10;return true;}
 *mode=2;*value=0;return true;
}
static void respond(State *s,const char *str){
 Input p;if(!lex(str,&p)){puts("Отказ: некорректный или слишком сложный ввод. Ничего не изменено.");return;}
 if(p.n==1&&(has(&p,"помощь")||has(&p,"help"))){help();return;}
 if(p.n==1&&has(&p,"привет")){puts("Привет! Я офлайн-помощник. Напишите «помощь».");return;}
 if(has(&p,"lnnr")){puts("LNNR — экспериментальный исполнитель нейросетей; MiniAI работает по правилам.");return;}
 if(has(&p,"настройки")&&p.n<=3&&(has(&p,"какие")||has(&p,"покажи")||has(&p,"статус"))){status(s);return;}
 if(is_multi(&p)){puts("Отказ: составной запрос. Ничего не изменено.");return;}
 if(is_info(&p)){puts("Это вопрос о настройке, не команда. Ничего не изменено.");return;}
 if(is_neg(&p)){puts("Команду с отрицанием не выполняю: параметр не изменён. Ничего не изменено.");return;}
 bool tm=hasp(&p,"таймер"),wf=has(&p,"wifi")||has(&p,"вайфай")||(has(&p,"wi")&&has(&p,"fi"));
 bool bt=has(&p,"bluetooth")||has(&p,"блютуз")||has(&p,"блютус");
 bool dk=hasp(&p,"темн")||has(&p,"тема")||has(&p,"тему");
 bool br=hasp(&p,"ярк"),vol=hasp(&p,"громк")||has(&p,"звук")||has(&p,"тише")||has(&p,"громче");
 int objects=tm+wf+bt+dk+br+vol;
 if(objects>1){puts("Отказ: несколько настроек в одном запросе. Ничего не изменено.");return;}
 if(tm){
  if(hasp(&p,"отмен")||hasp(&p,"сброс")||hasp(&p,"удал")){
   if(!timer_cancel(&p)){puts("Отказ: неверная команда таймера.");return;}
   s->timer=0;puts("Таймер отменен.");return;
  }
  if(hasp(&p,"остал")||has(&p,"сколько")||has(&p,"статус")||has(&p,"проверь")){
   if(!timer_query(&p)){puts("Отказ: неверный запрос таймера.");return;}
   long left=(long)(s->timer-time(NULL));if(s->timer&&left>0)printf("До конца таймера %ld секунд.\n",left);else puts("Активного таймера нет.");return;
  }
  long seconds;if(!duration(&p,&seconds)){puts("Отказ: неверная длительность. Ничего не изменено.");return;}
  s->timer=time(NULL)+seconds;printf("Таймер установлен на %ld секунд (демо).\n",seconds);return;
 }
 if(wf||bt||dk){int value;if(!toggle(&p,&value)){puts("Отказ: неизвестная команда настройки. Ничего не изменено.");return;}
  int *target=wf?&s->wifi:bt?&s->bluetooth:&s->dark;*target=value;
  printf("%s: %s (только демо).\n",wf?"Wi-Fi":bt?"Bluetooth":"Темная тема",value?"включено":"выключено");return;
 }
 if(br||vol){int mode;long v;if(!percent(&p,&mode,&v)){puts("Отказ: неверный числовой параметр. Ничего не изменено.");return;}
  int *target=br?&s->brightness:&s->volume;const char *name=br?"Яркость":"Громкость";
  if(mode==2){printf("%s сейчас %d%%.\n",name,*target);return;}
  *target=mode==0?(int)v:limit_pct(*target+(int)v);printf("%s: %d%% (только демо).\n",name,*target);return;
 }
 if((p.n==1&&(has(&p,"время")||has(&p,"часы")))||(p.n==2&&has(&p,"который")&&has(&p,"час"))){
  time_t now=time(NULL);struct tm t;localtime_r(&now,&t);printf("Местное время: %02d:%02d:%02d\n",t.tm_hour,t.tm_min,t.tm_sec);return;
 }
 puts("Не знаю такой команды. Ничего не изменено.");
}
int main(int argc,char **argv){
 State s={.brightness=50,.volume=50,.wifi=1,.bluetooth=0,.dark=0,.timer=0};
 if(argc>1){for(int i=1;i<argc;i++){if(strlen(argv[i])>=LIMIT)puts("Отказ: слишком длинная команда. Ничего не изменено.");else respond(&s,argv[i]);}return 0;}
 puts("MiniAI C11 v2 — локальное демо. Команды: помощь, выход.");
 char line[LIMIT];while(fputs("> ",stdout),fflush(stdout),fgets(line,sizeof(line),stdin)){
  size_t n=strlen(line);if(n && line[n-1]!='\n'&&!feof(stdin)){
   int ch;while((ch=getchar())!='\n'&&ch!=EOF){}puts("Отказ: слишком длинная строка полностью отброшена. Ничего не изменено.");continue;
  }
  if(is(line,"выход\n")||is(line,"exit\n")||is(line,"quit\n"))break;
  respond(&s,line);
 }return 0;
}
