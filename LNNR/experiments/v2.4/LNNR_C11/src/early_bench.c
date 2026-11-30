#define _POSIX_C_SOURCE 200809L
#include "lnnr_early.h"
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#define IN 32
#define HIDDEN 96
#define CLASSES 8
#define TRAIN 2000
#define TEST 1400
static uint32_t rnd=0xabc3387u;
static uint32_t rng(void){rnd^=rnd<<13;rnd^=rnd>>17;rnd^=rnd<<5;return rnd;}
static float r01(void){return (rng()%1000000)/1000000.f;}
static double now(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC_RAW,&t);return t.tv_sec+t.tv_nsec*1e-9;}
static void make_input(float *x,int label){
 for(int k=0;k<IN;k++){
  float base=(k/4)==label?1.8f:0.15f;
  x[k]=base+(r01()-.5f)*.28f;
 }
}
static void hidden(const float *x,float *h,const float *prew,const float *preb){
 for(int j=0;j<HIDDEN;j++){
  float v=preb[j];
  for(int k=0;k<IN;k++)v+=prew[j*IN+k]*x[k];
  h[j]=v>0?v:0;
 }
}
static volatile uint64_t sink=0;
int main(int argc,char **argv){
 size_t block=argc>1?(size_t)atoi(argv[1]):8;
 int repeats=argc>2?atoi(argv[2]):4;
 if(!block||repeats<1||repeats>200)return 2;
 float *prew=calloc((size_t)HIDDEN*IN,sizeof(float)),*preb=calloc(HIDDEN,sizeof(float));
 float *w=calloc((size_t)CLASSES*HIDDEN,sizeof(float)),*bias=calloc(CLASSES,sizeof(float));
 float *data=malloc((size_t)TEST*HIDDEN*sizeof(float));
 int *labels=malloc(TEST*sizeof(int));
 float *inputs=malloc((size_t)TEST*IN*sizeof(float));
 if(!prew||!preb||!w||!bias||!data||!labels||!inputs)return 2;
 /* Deterministic fixed, nontrivial preprocessing Dense+ReLU. */
 for(int j=0;j<HIDDEN;j++)for(int k=0;k<IN;k++)prew[j*IN+k]= (j%IN==k?.8f:0.0f) +(r01()-.5f)*.025f;
 float x[IN],h[HIDDEN];
 /* Train only the classification head with multiclass perceptron SGD. */
 for(int epoch=0;epoch<8;epoch++)for(int n=0;n<TRAIN;n++){
  int label=(int)(rng()%CLASSES);make_input(x,label);hidden(x,h,prew,preb);
  int pred=lnnr_final_reference_argmax(h,HIDDEN,w,bias,CLASSES);
  if(pred!=label){float lr=.045f;
   for(int k=0;k<HIDDEN;k++){w[label*HIDDEN+k]+=lr*h[k];w[pred*HIDDEN+k]-=lr*h[k];}
   bias[label]+=lr;bias[pred]-=lr;
  }
 }
 rnd=0x2719bccdu; /* Independent held-out stream. */
 for(int i=0;i<TEST;i++){
  labels[i]=(int)(rng()%CLASSES);make_input(x,labels[i]);
  memcpy(inputs+(size_t)i*IN,x,IN*sizeof(float));
  hidden(x,data+(size_t)i*HIDDEN,prew,preb);
 }
 size_t accuracy=0,correct=0,stops=0,fullmac=0,earlymac=0,boundterms=0,fallback=0;
 for(int i=0;i<TEST;i++){
  const float *v=data+(size_t)i*HIDDEN;
  int ref=lnnr_final_reference_argmax(v,HIDDEN,w,bias,CLASSES);
  if(ref==labels[i])accuracy++;
  lnnr_early_stats s;int e=lnnr_final_argmax(v,HIDDEN,w,bias,CLASSES,block,1,&s);
  if(e==ref)correct++;
  stops+=(size_t)s.stopped_early;fallback+=(size_t)s.fallback;
  earlymac+=s.multiplications;boundterms+=s.bound_terms;fullmac+=(size_t)HIDDEN*CLASSES;
 }
 if(correct!=TEST){fprintf(stderr,"FAIL mismatch %zu/%d\n",correct,TEST);return 1;}
 printf("MODEL pre_dense=%dx%d relu=1 trained_head=%dx%d epochs=8 train_samples=%d test_samples=%d\n",IN,HIDDEN,HIDDEN,CLASSES,TRAIN,TEST);
 printf("VALIDATION heldout_accuracy=%.5f exact_argmax_agreement=%zu/%d early_stop=%.5f fallback=%zu\n",(double)accuracy/TEST,correct,TEST,(double)stops/TEST,fallback);
 printf("OPERATIONS full_final_MAC=%zu early_final_MAC=%zu saved_fraction=%.5f bound_terms=%zu preprocessing_MAC=%d\n",fullmac,earlymac,1.0-(double)earlymac/fullmac,boundterms,IN*HIDDEN*TEST);
 /* Timed full model: initial input data are already features, so pre-layer
    cost is assessed via separate theoretical MACs, not included below. */
 for(int repeat=0;repeat<repeats;repeat++){
  int order[6]={0,1,2,2,1,0};if(repeat&1){int alt[6]={2,1,0,0,1,2};memcpy(order,alt,sizeof order);}
  for(int m=0;m<6;m++){
   double t0=now();uint64_t accum=0;
   for(int i=0;i<TEST;i++){
    const float *v=data+(size_t)i*HIDDEN;int out;
    if(order[m]==0)out=lnnr_final_reference_argmax(v,HIDDEN,w,bias,CLASSES);
    else {lnnr_early_stats s;out=lnnr_final_argmax(v,HIDDEN,w,bias,CLASSES,block,order[m]==2,&s);}
    accum+=(uint64_t)(out+1);
   }
   double delta=now()-t0;sink+=accum;
   const char *name=order[m]==0?"scalar_full":order[m]==1?"blocked_full":"early";
   printf("TIMING repeat=%d order=%d mode=%s n=%d elapsed_ms=%.5f us_per_input=%.5f checksum=%llu\n",repeat,m,name,TEST,delta*1e3,delta*1e6/TEST,(unsigned long long)accum);
  }
 }
 for(int repeat=0;repeat<repeats;repeat++){
  int order[6]={0,1,2,2,1,0};if(repeat&1){int alt[6]={2,1,0,0,1,2};memcpy(order,alt,sizeof order);}
  for(int m=0;m<6;m++){
   double t0=now();uint64_t accum=0;
   for(int i=0;i<TEST;i++){
    float features[HIDDEN];
    hidden(inputs+(size_t)i*IN,features,prew,preb);
    int out;
    if(order[m]==0)out=lnnr_final_reference_argmax(features,HIDDEN,w,bias,CLASSES);
    else {lnnr_early_stats s;out=lnnr_final_argmax(features,HIDDEN,w,bias,CLASSES,block,order[m]==2,&s);}
    accum+=(uint64_t)(out+1);
   }
   double delta=now()-t0;sink+=accum;
   const char *name=order[m]==0?"scalar_full":order[m]==1?"blocked_full":"early";
   printf("WHOLE repeat=%d order=%d mode=%s n=%d elapsed_ms=%.5f us_per_input=%.5f checksum=%llu\n",repeat,m,name,TEST,delta*1e3,delta*1e6/TEST,(unsigned long long)accum);
  }
 }
 free(prew);free(preb);free(w);free(bias);free(data);free(labels);free(inputs);
 return 0;
}
