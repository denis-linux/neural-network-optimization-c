#!/bin/bash
set -euo pipefail
D="$HOME/lnnr-architecture-lab"
mkdir -p "$D"; cd "$D"
cat > lab.c <<'C'
#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <time.h>
#include <math.h>
#define H 128
#define S 4096
#define V 256
#define R 4
static uint16_t *tab;
static int16_t *w;
static int8_t state[H],signs[H][3];
static unsigned src[H][3];
static uint32_t rng=42,ctx;
static unsigned char hist[8];
static uint32_t rnd(void){rng^=rng<<13;rng^=rng>>17;rng^=rng<<5;return rng;}
static uint32_t hash(uint32_t x){x^=x>>16;x*=0x85ebca6bu;x^=x>>13;return x;}
static double now(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return t.tv_sec+t.tv_nsec/1e9;}
static void reset(void){memset(hist,0,sizeof hist);memset(state,0,sizeof state);ctx=0;}
static void feed(unsigned c,int mode){
 memmove(hist+1,hist,7);hist[0]=c;ctx=(ctx<<8)|c;
 if(mode<2)return;
 int8_t next[H];
 for(unsigned i=0;i<H;i++){
  int x=(int)(hash(c*H+i)%7)-3;
  for(unsigned j=0;j<3;j++)x+=signs[i][j]*state[src[i][j]];
  if(mode==2)x+=state[i]/2;
  next[i]=x>7?7:x< -7?-7:x;
 }
 memcpy(state,next,H);
}
static unsigned addr(int m,unsigned r){
 if(m==0)return hash(ctx & 0xffffffu)&(S-1);
 uint32_t x=0;
 for(unsigned j=0;j<4;j++)x=(x<<8)|hist[(r+j*2)%8];
 return hash(x^r*0x9e3779b9u)&(S-1);
}
static void score(int m,int32_t *p){
 memset(p,0,V*sizeof(*p));
 if(m<2){
  unsigned nr=m?R:1;
  for(unsigned r=0;r<nr;r++){uint16_t*a=tab+((size_t)r*S+addr(m,r))*V;for(unsigned c=0;c<V;c++)p[c]+=a[c];}
 }else for(unsigned c=0;c<V;c++){int32_t q=w[c*(H+1)+H];for(unsigned j=0;j<H;j++)q+=w[c*(H+1)+j]*state[j];p[c]=q;}
}
static unsigned best(const int32_t*p){unsigned a=0;for(unsigned c=1;c<V;c++)if(p[c]>p[a])a=c;return a;}
static void upd(int m,unsigned y,unsigned pred){
 if(m<2){for(unsigned r=0;r<(m?R:1);r++){uint16_t*a=tab+((size_t)r*S+addr(m,r))*V;if(a[y]!=65535)a[y]++;}}
 else if(y!=pred){for(unsigned j=0;j<=H;j++){int x=j==H?1:state[j];int a=w[y*(H+1)+j]+x,b=w[pred*(H+1)+j]-x;w[y*(H+1)+j]=a>4096?4096:a< -4096?-4096:a;w[pred*(H+1)+j]=b>4096?4096:b< -4096?-4096:b;}}
}
static unsigned char* load(const char*p,size_t*n){FILE*f=fopen(p,"rb");if(!f)return NULL;fseek(f,0,SEEK_END);long z=ftell(f);if(z<=0||z>100000000)return NULL;rewind(f);*n=z;unsigned char*b=malloc(*n);if(!b||fread(b,1,*n,f)!=*n)return NULL;fclose(f);return b;}
int main(int argc,char**argv){
 if(argc!=4){fprintf(stderr,"usage: lab mode train test\n");return 1;}
 int m=atoi(argv[1]);if(m<0||m>3)return 1;
 size_t n,k;unsigned char*a=load(argv[2],&n),*b=load(argv[3],&k);if(!a||!b||n<16||k<16)return 1;
 size_t bytes=m<2?(size_t)(m?R:1)*S*V*sizeof(*tab):V*(H+1)*sizeof(*w)+sizeof(state)+sizeof(signs)+sizeof(src);
 if(m<2)tab=calloc(1,bytes);else w=calloc(V*(H+1),sizeof(*w));
 if(m<2?!tab:!w)return 1;
 for(unsigned i=0;i<H;i++)for(unsigned j=0;j<3;j++){src[i][j]=rnd()%H;signs[i][j]=(int)(rnd()%3)-1;}
 int32_t p[V];reset();double t=now();
 for(size_t i=0;i<n;i++){score(m,p);upd(m,a[i],best(p));feed(a[i],m);}
 double train=now()-t;reset();size_t ok=0;double loss=0;t=now();
 for(size_t i=0;i<k;i++){score(m,p);ok+=best(p)==b[i];if(m<2){uint64_t total=V;for(unsigned j=0;j<V;j++)total+=p[j];loss-=log2((p[b[i]]+1.0)/total);}feed(b[i],m);}
 double test=now()-t;
 printf("mode=%d model_bytes=%zu train_bytes=%zu test_bytes=%zu train_s=%.6f test_s=%.6f train_Bps=%.2f test_Bps=%.2f accuracy=%.6f",m,bytes,n,k,train,test,n/train,k/test,(double)ok/k);
 if(m<2)printf(" bits_per_byte=%.6f",loss/k);
 puts("");reset();feed('\n',m);printf("sample_hex=");for(int i=0;i<128;i++){score(m,p);unsigned c=best(p);printf("%02x",c);feed(c,m);}puts("");
 free(a);free(b);free(tab);free(w);return 0;
}
C
gcc -O3 -march=native -std=c11 -Wall -Wextra lab.c -lm -o lab
cat > run.sh <<'SH'
#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
if [[ $# != 2 ]]; then echo "Usage: $0 train.txt test.txt (separate UTF-8 documents)";exit 1;fi
TRAIN="$(realpath "$1")"; TEST="$(realpath "$2")"
if cmp -s "$TRAIN" "$TEST";then echo "Train and test identical";exit 1;fi
{
 lscpu
 sha256sum "$TRAIN" "$TEST"
 for mode in 0 1 2 3;do
  for r in 1 2 3;do
   /usr/bin/time -f 'peak_RSS_KiB=%M elapsed=%e' ./lab "$mode" "$TRAIN" "$TEST"
  done
 done
} 2>&1 | tee report.txt
SH
chmod +x run.sh
# Small deterministic smoke test; not a quality evaluation.
printf 'hello world\n%.0s' {1..100} > smoke_train.txt
printf 'hello there\n%.0s' {1..10} > smoke_test.txt
for m in 0 1 2 3;do ./lab "$m" smoke_train.txt smoke_test.txt;done
echo "Installed $D; run.sh TRAIN TEST"
