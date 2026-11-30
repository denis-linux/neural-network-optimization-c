#include "lnnr_early.h"
#include <float.h>
#include <math.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <fenv.h>

/* The exact FP32 baseline is v += w*h with no reassociation/fast math. */
static float relu(float v) { return v>0.0f ? v : 0.0f; }
int lnnr_final_reference_argmax(const float *h,size_t d,const float *w,const float *b,size_t c) {
 if(!h||!w||!b||!c||!d||d>SIZE_MAX/c)return -1;
 float best=-INFINITY;int bestid=-1;
 for(size_t j=0;j<c;j++){
  float v=b[j];
  for(size_t k=0;k<d;k++)v+=w[j*d+k]*h[k];
  v=relu(v);
  if(bestid<0||v>best){best=v;bestid=(int)j;}
 }
 return bestid;
}
/* Upper rounding for a nonnegative sum of magnitudes. The FP32 product is
   representable exactly in binary64; x86 long double has more precision.
   nextafterl ensures each accumulated magnitude is an upper bound. */
static long double upsum(long double a,long double b){
 long double s=a+b;
 return nextafterl(s,INFINITY);
}
static int bounds(const float *h,const float *w,size_t d,size_t start,float partial,
                  long double *lower,long double *upper,size_t *cost){
 if(!isfinite(partial))return -1;
 size_t n=d-start;
 long double r=0.0L;
 for(size_t k=start;k<d;k++){
  if(!isfinite(h[k])||!isfinite(w[k]))return -1;
  /* Product of two binary32 finite values is exact in binary64 and long double. */
  long double term=(long double)w[k]*(long double)h[k];
  r=upsum(r,fabsl(term));
 }
 *cost+=n;
 /* Higham-type gamma bound for sequential FP32 multiplication and addition.
    Includes conservative absolute underflow allowance for each operation.
    We do not certify overflow / nonfinite cases: caller fully computes them. */
 const long double u=0x1p-24L, eta=0x1p-149L;
 long double nu=(long double)(2*n)*u;
 if(nu>=0.25L)return -1;
 long double gamma=nextafterl(nu/(1.0L-nu),INFINITY);
 long double err=upsum(gamma*upsum(fabsl((long double)partial),r),
                       (long double)(4*n+4)*eta);
 /* Extra ulps protect interval endpoints from host long-double rounding. */
 long double radius=upsum(r,err);
 *lower=nextafterl((long double)partial-radius,-INFINITY);
 *upper=nextafterl((long double)partial+radius,INFINITY);
 if(!isfinite(*lower)||!isfinite(*upper)||fabsl(*lower)>FLT_MAX||fabsl(*upper)>FLT_MAX)return -1;
 if(*lower<0)*lower=0;
 if(*upper<0)*upper=0;
 return 0;
}
int lnnr_final_argmax(const float *h,size_t d,const float *w,const float *b,
                     size_t c,size_t block,int mode,lnnr_early_stats *stats){
 if(!h||!w||!b||!stats||!c||!d||c>INT32_MAX||d>SIZE_MAX/c||!block||(mode!=0&&mode!=1))return -1;
 memset(stats,0,sizeof(*stats));stats->block_size=block;
 if(fegetround()!=FE_TONEAREST){stats->fallback=1;stats->class_id=lnnr_final_reference_argmax(h,d,w,b,c);return stats->class_id;}
 float *v=malloc(c*sizeof(*v));
 long double *lo=malloc(c*sizeof(*lo)),*hi=malloc(c*sizeof(*hi));
 if(!v||!lo||!hi){free(v);free(lo);free(hi);return -1;}
 int finite=1;
 for(size_t j=0;j<c;j++){v[j]=b[j];if(!isfinite(v[j]))finite=0;}
 for(size_t k=0;k<d;k++)if(!isfinite(h[k]))finite=0;
 if(!finite){stats->fallback=1;goto full_fallback;}
 for(size_t start=0;start<d;start+=block){
  size_t end=d-start<block?d:start+block;
  for(size_t j=0;j<c;j++){
   const float *row=w+j*d;
   for(size_t k=start;k<end;k++)v[j]+=row[k]*h[k];
   stats->multiplications+=end-start;
   if(!isfinite(v[j]))finite=0;
  }
  stats->checkpoints++;
  if(!finite){stats->fallback=1;goto full_fallback;}
  if(mode&&end<d){
   for(size_t j=0;j<c;j++){
    if(bounds(h,w+j*d,d,end,v[j],&lo[j],&hi[j],&stats->bound_terms)){
     stats->fallback=1;goto full_fallback;
    }
   }
   for(size_t candidate=0;candidate<c;candidate++){
    int wins=1;
    for(size_t other=0;other<c;other++)if(other!=candidate){
     /* To preserve first-index tie breaking, lower-index competitors
        must be beaten strictly; higher-index competitors may tie. */
     if(other<candidate ? !(lo[candidate]>hi[other]):!(lo[candidate]>=hi[other])){wins=0;break;}
    }
    if(wins){stats->stopped_early=1;stats->early_examples=1;stats->class_id=(int)candidate;
      free(v);free(lo);free(hi);return (int)candidate;}
   }
  }
 }
 {
 int best=0;float value=relu(v[0]);
 for(size_t j=1;j<c;j++){float a=relu(v[j]);if(a>value){value=a;best=(int)j;}}
 stats->class_id=best;free(v);free(lo);free(hi);return best;
 }
full_fallback:
 /* No certification on nonfinite inputs or overflow; rerun the exact
    scalar baseline (not a claim of correctness for NaN tie semantics). */
 {
 int best=lnnr_final_reference_argmax(h,d,w,b,c);
 stats->class_id=best;free(v);free(lo);free(hi);return best;
 }
}
