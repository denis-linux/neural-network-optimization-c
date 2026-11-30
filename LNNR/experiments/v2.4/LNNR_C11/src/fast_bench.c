#define _POSIX_C_SOURCE 200809L
#include "lnnr_early_fast.h"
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
static volatile float oracle_work_sink=0;
/* This ORACLE uses the stopping point and class precomputed by the REAL
 * certified classifier. It is not a valid standalone inference algorithm.
 * Its timing is a diagnostic lower bound for a fixed stopping schedule,
 * not a measurement of an achievable algorithm. */
static int oracle_eval(const float *h,const float *w,const float *b,
                       size_t stop_features,int known_class){
 float acc[CLASSES];
 for(int j=0;j<CLASSES;j++){
  float v=b[j];for(size_t k=0;k<stop_features;k++)v+=w[(size_t)j*HIDDEN+k]*h[k];
  acc[j]=v;
 }
 float sum=0;for(int j=0;j<CLASSES;j++)sum+=acc[j];
 oracle_work_sink=sum;
 return known_class;
}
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
 size_t *oracle_stops=calloc(TEST,sizeof(size_t));
 int *oracle_classes=calloc(TEST,sizeof(int));
 if(!oracle_stops||!oracle_classes)return 2;
 lnnr_fast_context ctx;
 if(lnnr_fast_init(&ctx,w,HIDDEN,CLASSES,block)){fprintf(stderr,"context init failure\n");return 2;}
 size_t accuracy=0,correct=0,stops=0,fullmac=0,earlymac=0,boundterms=0,fallback=0;
 for(int i=0;i<TEST;i++){
  const float *v=data+(size_t)i*HIDDEN;
  int ref=lnnr_final_reference_argmax(v,HIDDEN,w,bias,CLASSES);
  if(ref==labels[i])accuracy++;
  lnnr_early_stats s;int e=lnnr_fast_argmax(&ctx,v,bias,1,&s);
  if(e==ref)correct++;
  oracle_classes[i]=ref;
  oracle_stops[i]=s.checkpoints*block<HIDDEN?s.checkpoints*block:HIDDEN;
  stops+=(size_t)s.stopped_early;fallback+=(size_t)s.fallback;
  earlymac+=s.multiplications;boundterms+=s.bound_terms;fullmac+=(size_t)HIDDEN*CLASSES;
 }
 if(correct!=TEST){fprintf(stderr,"FAIL mismatch %zu/%d\n",correct,TEST);return 1;}
 printf("MODEL pre_dense=%dx%d relu=1 trained_head=%dx%d epochs=8 train_samples=%d test_samples=%d\n",IN,HIDDEN,HIDDEN,CLASSES,TRAIN,TEST);
 printf("VALIDATION heldout_accuracy=%.5f exact_argmax_agreement=%zu/%d early_stop=%.5f fallback=%zu\n",(double)accuracy/TEST,correct,TEST,(double)stops/TEST,fallback);
 printf("OPERATIONS full_final_MAC=%zu early_final_MAC=%zu saved_fraction=%.5f bound_block_products=%zu preprocessing_MAC=%d\n",fullmac,earlymac,1.0-(double)earlymac/fullmac,boundterms,IN*HIDDEN*TEST);
 /* Four modes: scalar FP32, blocked FP32, cached bounds without stopping,
    and cached-bound early exit.  The no-stop control is the identical
    blocked arithmetic path; prefix-bound preparation is timed separately. */
 for(int repeat=0;repeat<repeats;repeat++){
  int order[10]={0,1,2,3,4,4,3,2,1,0};
  if(repeat&1){int alt[10]={4,3,2,1,0,0,1,2,3,4};memcpy(order,alt,sizeof order);}
  for(int m=0;m<10;m++){
   double t0=now();uint64_t accum=0;
   for(int i=0;i<TEST;i++){
    const float *v=data+(size_t)i*HIDDEN;int out;
    if(order[m]==0)out=lnnr_final_reference_argmax(v,HIDDEN,w,bias,CLASSES);
    else if(order[m]==4)out=oracle_eval(v,w,bias,oracle_stops[i],oracle_classes[i]);
    else {lnnr_early_stats s;out=lnnr_fast_argmax(&ctx,v,bias,order[m]==3?1:order[m]==2?2:0,&s);}
    accum+=(uint64_t)(out+1);
   }
   double delta=now()-t0;sink+=accum;
   const char *name=order[m]==0?"scalar_full":order[m]==1?"blocked_full":order[m]==2?"checks_no_stop":order[m]==3?"cached_early":"oracle_no_proof";
   printf("TIMING repeat=%d order=%d mode=%s n=%d elapsed_ms=%.5f us_per_input=%.5f checksum=%llu\n",repeat,m,name,TEST,delta*1e3,delta*1e6/TEST,(unsigned long long)accum);
  }
 }
 for(int repeat=0;repeat<repeats;repeat++){
  int order[10]={0,1,2,3,4,4,3,2,1,0};
  if(repeat&1){int alt[10]={4,3,2,1,0,0,1,2,3,4};memcpy(order,alt,sizeof order);}
  for(int m=0;m<10;m++){
   double t0=now();uint64_t accum=0;
   for(int i=0;i<TEST;i++){
    float features[HIDDEN];hidden(inputs+(size_t)i*IN,features,prew,preb);
    int out;
    if(order[m]==0)out=lnnr_final_reference_argmax(features,HIDDEN,w,bias,CLASSES);
    else if(order[m]==4)out=oracle_eval(features,w,bias,oracle_stops[i],oracle_classes[i]);
    else {lnnr_early_stats s;out=lnnr_fast_argmax(&ctx,features,bias,order[m]==3?1:order[m]==2?2:0,&s);}
    accum+=(uint64_t)(out+1);
   }
   double delta=now()-t0;sink+=accum;
   const char *name=order[m]==0?"scalar_full":order[m]==1?"blocked_full":order[m]==2?"checks_no_stop":order[m]==3?"cached_early":"oracle_no_proof";
   printf("WHOLE repeat=%d order=%d mode=%s n=%d elapsed_ms=%.5f us_per_input=%.5f checksum=%llu\n",repeat,m,name,TEST,delta*1e3,delta*1e6/TEST,(unsigned long long)accum);
  }
 }
 lnnr_fast_destroy(&ctx);free(oracle_stops);free(oracle_classes);
 free(prew);free(preb);free(w);free(bias);free(data);free(labels);free(inputs);
 return 0;
}
