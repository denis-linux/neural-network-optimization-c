#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <stdbool.h>
#include <string.h>
#include <time.h>
#include <ctype.h>

/* Small bounded, deterministic offline intent recognizer. No network access,
   no shell commands, no privileged device writes. Linux / C11. */
#define MAX_INPUT 2048
#define MAX_WORDS 160
typedef struct { int brightness, volume, wifi, bluetooth, dark; time_t timer_until; } State;
typedef struct { char word[96]; } Token;
static Token tok[MAX_WORDS]; static int nt;

/* UTF-8 Cyrillic casefold: uppercase А-Я and Ё. ASCII casefold as well. */
static size_t fold(const char *src,char *dst,size_t cap){
 size_t i=0,o=0; unsigned char a,b;
 while(src[i] && o+4<cap){a=(unsigned char)src[i];
  if(a<128){dst[o++]=(char)((a>='A'&&a<='Z')?a+32:a);i++;continue;}
  b=(unsigned char)src[i+1];
  if(a==0xd0 && b>=0x90 && b<=0x9f){dst[o++]=(char)0xd0;dst[o++]=(char)(b+0x20);i+=2;continue;}
  if(a==0xd0 && b>=0xa0 && b<=0xaf){dst[o++]=(char)0xd1;dst[o++]=(char)(b-0x20);i+=2;continue;}
  if(a==0xd0 && b==0x81){dst[o++]=(char)0xd1;dst[o++]=(char)0x91;i+=2;continue;}
  if(a==0xd0 || a==0xd1){if(!b)break;dst[o++]=(char)a;dst[o++]=(char)b;i+=2;continue;}
  /* ignore non-Russian punctuation / emoji bytes as delimiter */
  dst[o++]=' ';i++;
 }
 dst[o]=0;return o;
}
static void tokenize(const char *s){
 nt=0; char low[MAX_INPUT*2];fold(s,low,sizeof(low));size_t i=0;
 while(low[i] && nt<MAX_WORDS){
  while(low[i] && !(isalnum((unsigned char)low[i]) || (unsigned char)low[i]>=128))i++;
  if(!low[i])break;
  size_t j=0;
  while(low[i] && (isalnum((unsigned char)low[i]) || (unsigned char)low[i]>=128)){
   if(j+1<sizeof(tok[nt].word))tok[nt].word[j++]=low[i];
   i++;
  }
  tok[nt].word[j]=0;if(j)nt++;
 }
}
static bool eq(int i,const char *s){return i>=0 && i<nt && strcmp(tok[i].word,s)==0;}
static bool has(const char *s){for(int i=0;i<nt;i++)if(eq(i,s))return true;return false;}
static bool any(const char *a,const char *b,const char *c){return (a&&has(a))||(b&&has(b))||(c&&has(c));}
static bool prefix(const char *p){for(int i=0;i<nt;i++)if(strncmp(tok[i].word,p,strlen(p))==0)return true;return false;}
static int number(void){for(int i=0;i<nt;i++){
 char *end;long v=strtol(tok[i].word,&end,10);if(*tok[i].word && !*end && v>=0 && v<=100000)return (int)v;
 }return -1;}
static bool negated(void){return has("не")||has("нельзя")||has("никогда")||has("отмена")||has("без");}
static bool onverb(void){return prefix("включ")||prefix("активир")||prefix("запуст")||has("on");}
static bool offverb(void){return prefix("выключ")||prefix("отключ")||prefix("деактивир")||has("off");}
static int clamp(int n){return n<0?0:n>100?100:n;}
static void show_help(void){puts("Я умею только эти команды (офлайн, без доступа к ОС):\n"
 "  время / который час / часы\n"
 "  поставь таймер на 2 минуты / сколько осталось таймера / отменить таймер\n"
 "  яркость 60 / увеличь яркость / уменьши яркость\n"
 "  громкость 40 / сделай громче / сделай тише\n"
 "  включи wifi / выключи wifi / wifi\n"
 "  включи bluetooth / выключи bluetooth\n"
 "  включи тёмную тему / выключи тёмную тему\n"
 "  какие настройки / что ты умеешь / что такое LNNR\n"
 "Все настройки меняются только ВНУТРИ ДЕМО; Android/Linux-систему не трогаю.");}
static void status(const State *s){printf("Тестовые настройки: яркость=%d%%, громкость=%d%%, Wi-Fi=%s, Bluetooth=%s, тёмная тема=%s\n",s->brightness,s->volume,s->wifi?"вкл":"выкл",s->bluetooth?"вкл":"выкл",s->dark?"вкл":"выкл");}
static void respond(State *s,const char *line){
 tokenize(line);if(!nt){puts("Введите команду.");return;}
 if(any("помощь","помоги","help")|| (has("что") && (has("умеешь")||has("можешь")))){show_help();return;}
 if(any("привет","здравствуй","здравствуйте") && nt<=3){puts("Привет! Я небольшой офлайн-помощник. Напишите «помощь».");return;}
 if(has("lnnr")){puts("LNNR — экспериментальный исполнитель нейросетей. Этот мини-помощник пока работает по правилам, без нейросети.");return;}
 if((has("настройки")||has("настроек")) && (has("какие")||has("покажи")||has("статус"))){status(s);return;}
 bool informational=has("как")||has("почему")||has("зачем")||has("можно")||has("способ");
 bool timer=prefix("таймер");
 if(timer){
  if(informational){puts("Могу установить, отменить или проверить таймер. Это вопрос, поэтому ничего не меняю.");return;}
  if(negated()){
   if(prefix("отмен")||prefix("сброс")||prefix("удал")||has("отмена")){s->timer_until=0;puts("Таймер отменён.");}
   else puts("Команду с отрицанием не выполняю. Таймер не изменён.");
   return;
  }
  if(prefix("отмен")||prefix("сброс")||prefix("удал")||offverb()){s->timer_until=0;puts("Таймер отменён.");return;}
  if(prefix("остал")||has("сколько")||prefix("статус")){time_t now=time(NULL);long left=(long)(s->timer_until-now);if(s->timer_until && left>0)printf("До конца таймера %ld секунд.\n",left);else puts("Активного таймера нет.");return;}
  if(prefix("постав")||prefix("установ")||prefix("запуст")||prefix("завед")||prefix("начн")||(has("на")&&number()>0)){
   int n=number();if(n<=0){puts("Укажите длительность числом: например, «таймер на 10 минут».");return;}
   long seconds=n;
   if(prefix("минут")||prefix("минутк")||prefix("мин"))seconds*=60;
   else if(prefix("час"))seconds*=3600;
   else if(!(prefix("секунд")||prefix("сек"))){puts("Укажите единицы: секунды, минуты или часы.");return;}
   if(seconds>86400){puts("Максимальная длительность — 24 часа.");return;}
   s->timer_until=time(NULL)+seconds;printf("Таймер установлен на %ld секунд (учебный таймер без фонового уведомления).\n",seconds);return;
  }
  puts("Таймер: можно установить, отменить или узнать остаток. Например, «таймер на 5 минут».");return;
 }
 if(any("время","час","часы")||has("который")){
  if(has("поставь")||has("измени")||has("настрой")){puts("Системное время менять не разрешено.");return;}
  time_t now=time(NULL);struct tm t;localtime_r(&now,&t);printf("Местное время: %02d:%02d:%02d\n",t.tm_hour,t.tm_min,t.tm_sec);return;
 }
 bool wifi=any("wifi","wi-fi","вайфай")||(has("wi")&&has("fi"));
 bool bt=any("bluetooth","блютуз","блютус");
 bool dark=prefix("темн")||prefix("тёмн")||prefix("темну")||prefix("тёмну");
 if(wifi||bt||dark){
  if(informational){puts("Это вопрос о настройке. Действие не выполняю; сформулируйте прямую команду.");return;}
  int *v=wifi?&s->wifi:bt?&s->bluetooth:&s->dark;const char *label=wifi?"Wi-Fi":bt?"Bluetooth":"Тёмная тема";
  if(negated()){printf("%s не изменён: отрицание команды.\n",label);return;}
  if(onverb()==offverb()){printf("%s сейчас %s. Скажите «включи» или «выключи».\n",label,*v?"включён":"выключен");return;}
  *v=onverb()?1:0;printf("%s: %s (только демо-настройка).\n",label,*v?"включено":"выключено");return;
 }
 bool bright=prefix("ярк");bool volume=prefix("громк")||has("звук")||prefix("тише")||prefix("громче");
 if(bright||volume){
  if(informational){puts("Это вопрос о настройке. Действие не выполняю; сформулируйте прямую команду.");return;}
  int *v=bright?&s->brightness:&s->volume;const char *name=bright?"Яркость":"Громкость";
  if(negated()){printf("%s не изменена: отрицание команды.\n",name);return;}
  int n=number();int delta=0;
  if(prefix("увелич")||prefix("прибав")||prefix("подним")||prefix("громче"))delta=10;
  if(prefix("уменьш")||prefix("убав")||prefix("сниз")||prefix("тише"))delta=-10;
  if(n>=0 && delta==0){if(n>100){puts("Допустимый диапазон — 0–100%.");return;}*v=n;}
  else if(delta){*v=clamp(*v+delta*(n>0?n:10)/10);}
  else {printf("%s сейчас %d%%. Пример: «%s 50».\n",name,*v,bright?"яркость":"громкость");return;}
  printf("%s: %d%% (только демо-настройка).\n",name,*v);return;
 }
 puts("Не знаю такой команды. Я ничего не изменил. Напишите «помощь».");
}
int main(int argc,char **argv){State s={.brightness=50,.volume=50,.wifi=1,.bluetooth=0,.dark=0,.timer_until=0};
 if(argc>1){for(int i=1;i<argc;i++)respond(&s,argv[i]);return 0;}
 puts("MiniAI-C11 — локальный помощник с ограниченными командами. Напишите «помощь», для выхода — «выход».");
 char line[MAX_INPUT];while(fputs("> ",stdout),fflush(stdout),fgets(line,sizeof(line),stdin)){
  tokenize(line);if(has("выход")||has("exit")||has("quit"))break;respond(&s,line);
 }return 0;
}
