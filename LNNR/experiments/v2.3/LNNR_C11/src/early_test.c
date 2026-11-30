#include "lnnr_early.h"
#include <math.h>
#include <stdio.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
static uint32_t state=712311u;
static uint32_t rand32(void){state^=state<<13;state^=state>>17;state^=state<<5;return state;}
static float rf(void){return ((float)(rand32()%20001)-10000.0f)/10000.0f;}
static int check(const float *h,size_t d,const float *w,const float *b,size_t c){
 int expect=lnnr_final_reference_argmax(h,d,w,b,c);
 for(size_t sz=1;sz<=d+3;sz=sz*2+1){
  lnnr_early_stats s;int got=lnnr_final_argmax(h,d,w,b,c,sz,1,&s);
  lnnr_early_stats f;int blocked=lnnr_final_argmax(h,d,w,b,c,sz,0,&f);
  if(got!=expect||blocked!=expect){fprintf(stderr,"MISMATCH d=%zu c=%zu block=%zu reference=%d early=%d blocked=%d\n",d,c,sz,expect,got,blocked);return -1;}
 }
 return 0;
}
int main(void){
 int cases=0;
 for(int t=0;t<12000;t++){
  size_t d=1+(rand32()%129),c=2+(rand32()%10);
  float *h=malloc(d*sizeof(float)),*w=malloc(d*c*sizeof(float)),*b=malloc(c*sizeof(float));
  if(!h||!w||!b)return 2;
  for(size_t k=0;k<d;k++)h[k]=rf();
  for(size_t j=0;j<c;j++){
   b[j]=((t%9)==0)?0.0f:rf();
   for(size_t k=0;k<d;k++)w[j*d+k]=((t%7)==0)?0.0f:rf();
  }
  if((t%11)==0){for(size_t j=1;j<c;j++){memcpy(w+j*d,w,d*sizeof(float));b[j]=b[0];}}
  if((t%17)==0){for(size_t k=0;k<d;k++)h[k]= k%2 ? -1.0f : 1.0f;}
  if((t%19)==0){for(size_t k=0;k<d;k++)h[k]=0x1p-126f;}
  if((t%23)==0){for(size_t k=0;k<d;k++)h[k]=0x1p-149f;}
  if(check(h,d,w,b,c))return 1;
  cases++;free(h);free(w);free(b);
 }
 printf("EARLY_TEST PASS cases=%d reference_match=PASS random_blocks_and_ties=PASS\n",cases);
 return 0;
}
