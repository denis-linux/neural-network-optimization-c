#include "lnnr_early_fast.h"
#include <float.h>
#include <fenv.h>
#include <limits.h>
#include <math.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

/* This prototype deliberately errs on the side of refusing early exit.
 * The numerical assumptions are the same as for src/early.c. No -ffast-math,
 * FMA contraction or FTZ/DAZ. Not a platform-independent formal proof. */
static long double upper_sum(long double a,long double b){return nextafterl(a+b,INFINITY);}
static long double upper_mul(long double a,long double b){return nextafterl(a*b,INFINITY);}
static float relu32(float x){return x>0.f?x:0.f;}
void lnnr_fast_destroy(lnnr_fast_context *c){if(!c)return;free(c->weight_l1);free(c->hmax);free(c->suffix);free(c->partial);free(c->lo);free(c->hi);memset(c,0,sizeof *c);}
int lnnr_fast_init(lnnr_fast_context *ctx,const float *w,size_t d,size_t c,size_t block){
 if(!ctx||!w||!d||!c||!block||c>INT_MAX||d>SIZE_MAX/c)return -1;
 memset(ctx,0,sizeof *ctx);size_t nb=d/block+(d%block!=0);
 if(nb==SIZE_MAX||nb>SIZE_MAX/c||nb+1>SIZE_MAX/c||c>SIZE_MAX/sizeof(float)||nb>SIZE_MAX/sizeof(long double)||c*(nb+1)>SIZE_MAX/sizeof(long double))return -1;
 ctx->d=d;ctx->c=c;ctx->block=block;ctx->nb=nb;ctx->weights=w;ctx->valid_weights=1;
 ctx->weight_l1=calloc(c*nb,sizeof(long double));ctx->suffix=calloc(c*(nb+1),sizeof(long double));
 ctx->hmax=calloc(nb,sizeof(long double));ctx->partial=calloc(c,sizeof(float));
 ctx->lo=calloc(c,sizeof(long double));ctx->hi=calloc(c,sizeof(long double));
 if(!ctx->weight_l1||!ctx->suffix||!ctx->hmax||!ctx->partial||!ctx->lo||!ctx->hi){lnnr_fast_destroy(ctx);return -1;}
 for(size_t j=0;j<c;j++)for(size_t k=0;k<d;k++){
  if(!isfinite(w[j*d+k])){ctx->valid_weights=0;continue;}
  size_t t=k/block;long double a=fabsl((long double)w[j*d+k]);
  ctx->weight_l1[j*nb+t]=upper_sum(ctx->weight_l1[j*nb+t],a);
 }
 return 0;
}
static int prepare(lnnr_fast_context *ctx,const float *h,const float *b){
 if(!ctx->valid_weights)return -1;
 for(size_t j=0;j<ctx->c;j++)if(!isfinite(b[j]))return -1;
 for(size_t k=0;k<ctx->d;k++){
  if(!isfinite(h[k]))return -1;
  size_t t=k/ctx->block;long double v=fabsl((long double)h[k]);
  if(v>ctx->hmax[t])ctx->hmax[t]=v;
 }
 for(size_t j=0;j<ctx->c;j++){
  size_t base=j*(ctx->nb+1);ctx->suffix[base+ctx->nb]=0;
  for(size_t t=ctx->nb;t-->0;){
   long double prod=upper_mul(ctx->weight_l1[j*ctx->nb+t],ctx->hmax[t]);
   ctx->suffix[base+t]=upper_sum(prod,ctx->suffix[base+t+1]);
  }
 }
 return 0;
}
static int certificate(lnnr_fast_context *ctx,size_t finished,size_t end){
 size_t n=ctx->d-end;const long double u=0x1p-24L,eta=0x1p-149L;
 long double nu=(long double)(2*n)*u;if(nu>=0.25L)return -1;
 long double gamma=nextafterl(nu/(1-nu),INFINITY);
 int winner=-1;long double highest=-INFINITY;int second=-1;
 for(size_t j=0;j<ctx->c;j++){
  long double p=(long double)ctx->partial[j],r=ctx->suffix[j*(ctx->nb+1)+finished];
  long double err=upper_sum(upper_mul(gamma,upper_sum(fabsl(p),r)),upper_mul((long double)(4*n+4),eta));
  long double radius=upper_sum(r,err);
  long double lo=nextafterl(p-radius,-INFINITY),hi=nextafterl(p+radius,INFINITY);
  if(!isfinite(lo)||!isfinite(hi)||fabsl(p)+radius>FLT_MAX)return -1;
  ctx->lo[j]=lo<0?0:lo;ctx->hi[j]=hi<0?0:hi;
  if(winner<0||ctx->lo[j]>highest){winner=(int)j;highest=ctx->lo[j];}
 }
 /* For lower index competitors, strict inequality is necessary.
  * A higher-index class may tie the winner without changing argmax. */
 for(size_t j=0;j<ctx->c;j++)if((int)j!=winner){
  if((int)j<winner ? !(ctx->lo[winner]>ctx->hi[j]):!(ctx->lo[winner]>=ctx->hi[j])){second=(int)j;break;}
 }
 return second<0?winner:-1;
}
int lnnr_fast_argmax(lnnr_fast_context *ctx,const float *h,const float *b,int mode,lnnr_early_stats *s){
 if(!ctx||!ctx->weights||!h||!b||!s||(mode<0||mode>2))return -1;
 memset(s,0,sizeof(*s));s->block_size=ctx->block;
 if(fegetround()!=FE_TONEAREST||!ctx->valid_weights){s->fallback=1;goto fallback;}
 memset(ctx->hmax,0,ctx->nb*sizeof(long double));
 if(mode&&prepare(ctx,h,b)){s->fallback=1;goto fallback;}
 for(size_t j=0;j<ctx->c;j++)ctx->partial[j]=b[j];
 for(size_t t=0;t<ctx->nb;t++){
  size_t start=t*ctx->block,end=ctx->d-start<ctx->block?ctx->d:start+ctx->block;
  for(size_t j=0;j<ctx->c;j++){
   float v=ctx->partial[j];const float *row=ctx->weights+j*ctx->d;
   for(size_t k=start;k<end;k++)v+=row[k]*h[k];
   ctx->partial[j]=v;s->multiplications+=end-start;
   if(!isfinite(v)){s->fallback=1;goto fallback;}
  }
  s->checkpoints++;
  if(mode&&t+1<ctx->nb){int cls=certificate(ctx,t+1,end);
   if(cls>=0&&mode==1){s->class_id=cls;s->stopped_early=1;s->early_examples=1;return cls;}
  }
 }
 {
  int best=0;float bestv=relu32(ctx->partial[0]);
  for(size_t j=1;j<ctx->c;j++){float v=relu32(ctx->partial[j]);if(v>bestv){bestv=v;best=(int)j;}}
  s->class_id=best;return best;
 }
fallback:
 s->class_id=lnnr_final_reference_argmax(h,ctx->d,ctx->weights,b,ctx->c);return s->class_id;
}
