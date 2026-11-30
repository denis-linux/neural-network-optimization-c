#include "lnnr_early_fast.h"
#include <math.h>
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
static uint32_t seed=712311u;
static uint32_t rng(void){seed^=seed<<13;seed^=seed>>17;seed^=seed<<5;return seed;}
static float rf(void){return ((float)(rng()%20001)-10000.f)/10000.f;}
int main(void){
 size_t cases=0,stops=0;
 for(int t=0;t<12000;t++){
  size_t d=1+(rng()%129),c=2+(rng()%10);
  float *h=malloc(d*sizeof(float)),*w=malloc(d*c*sizeof(float)),*b=malloc(c*sizeof(float));
  if(!h||!w||!b)return 2;
  for(size_t k=0;k<d;k++)h[k]=rf();
  for(size_t j=0;j<c;j++){b[j]=(t%9==0)?0.f:rf();for(size_t k=0;k<d;k++)w[j*d+k]=(t%7==0)?0.f:rf();}
  if(t%11==0)for(size_t j=1;j<c;j++){memcpy(w+j*d,w,d*sizeof(float));b[j]=b[0];}
  if(t%17==0)for(size_t k=0;k<d;k++)h[k]= k%2?-1.f:1.f;
  if(t%19==0)for(size_t k=0;k<d;k++)h[k]=0x1p-126f;
  if(t%23==0)for(size_t k=0;k<d;k++)h[k]=0x1p-149f;
  int ref=lnnr_final_reference_argmax(h,d,w,b,c);
  for(size_t bs=1;bs<=d+3;bs=bs*2+1){
   lnnr_fast_context ctx; if(lnnr_fast_init(&ctx,w,d,c,bs))return 2;
   for(int m=0;m<3;m++){
    lnnr_early_stats stats;int got=lnnr_fast_argmax(&ctx,h,b,m,&stats);
    if(got!=ref){fprintf(stderr,"MISMATCH t=%d d=%zu c=%zu block=%zu mode=%d expected=%d got=%d\n",t,d,c,bs,m,ref,got);return 1;}
    stops+=stats.stopped_early;
   }
   lnnr_fast_destroy(&ctx);
  }
  cases++;free(h);free(w);free(b);
 }
 printf("FAST_TEST PASS cases=%zu early_stop_certificates=%zu reference_match=PASS\n",cases,stops);
 return 0;
}
