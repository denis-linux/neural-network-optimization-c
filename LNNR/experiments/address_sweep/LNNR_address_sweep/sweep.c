#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <time.h>
#include <math.h>
#include <float.h>
#define N 3
#define TRIALS 9
#define REPS 60
static volatile double guard;
static double now(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC_RAW,&t);return t.tv_sec+1e-9*t.tv_nsec;}
static void fc(int ni,int no,const float *restrict x,const float *restrict w,const float *restrict b,float *restrict y,int relu){for(int j=0;j<no;j++){float s=b[j];const float *row=w+(size_t)j*ni;for(int i=0;i<ni;i++)s+=x[i]*row[i];y[j]=relu?fmaxf(s,0):s;}}
typedef struct {int d[4];float *w[3],*b[3],*x;float *base,*a,*bb,*c;size_t bytes;} Net;
static void init(Net *n,int n1,int n2,int n3){n->d[0]=128;n->d[1]=n1;n->d[2]=n2;n->d[3]=n3;n->x=aligned_alloc(64,512);for(int i=0;i<128;i++)n->x[i]=(i%17-8)/17.f;for(int k=0;k<3;k++){int ni=n->d[k],no=n->d[k+1];n->w[k]=aligned_alloc(64,((size_t)ni*no*4+63)&~(size_t)63);n->b[k]=aligned_alloc(64,((size_t)no*4+63)&~(size_t)63);for(int j=0;j<ni*no;j++)n->w[k][j]=(j%13-6)/29.f;for(int j=0;j<no;j++)n->b[k][j]=(j%7)/10.f;}n->bytes=(size_t)(n1+n2+n3)*4+16384;n->base=aligned_alloc(64,(n->bytes+63)&~(size_t)63);memset(n->base,0,n->bytes);}
static void finish(Net *n){for(int k=0;k<3;k++){free(n->w[k]);free(n->b[k]);}free(n->x);free(n->base);}
static void run(Net*n,int layer){if(layer==0){fc(n->d[0],n->d[1],n->x,n->w[0],n->b[0],n->a,1);}else if(layer==1){fc(n->d[1],n->d[2],n->a,n->w[1],n->b[1],n->bb,1);}else if(layer==2){fc(n->d[2],n->d[3],n->bb,n->w[2],n->b[2],n->c,0);}else{run(n,0);run(n,1);run(n,2);}}
static double timed(Net*n,int layer){double t=now();for(int i=0;i<REPS;i++)run(n,layer);double v=(now()-t)*1e9/REPS;guard+=n->c[0]*1e-20;return v;}
static int cmp(const void*a,const void*b){double x=*(const double*)a,y=*(const double*)b;return (x>y)-(x<y);}
static double med(double*v){double s[TRIALS];memcpy(s,v,sizeof(s));qsort(s,TRIALS,sizeof(double),cmp);return s[TRIALS/2];}
static uint32_t rng=0x12345678;static uint32_t rand32(void){rng^=rng<<13;rng^=rng>>17;rng^=rng<<5;return rng;}
static void measure(Net*n,FILE*f,int netid,int layer,int shift_a,int shift_b,int shift_c,int gap){
 size_t na=(size_t)n->d[1]*4,nb=(size_t)n->d[2]*4;
 /* Keep every buffer disjoint; shift addresses without changing the kernel or weights. */
 n->a=(float*)((char*)n->base+shift_a);n->bb=(float*)((char*)n->base+4096+shift_b+gap);n->c=(float*)((char*)n->base+8192+shift_c+gap);
 if((char*)n->a+na>(char*)n->bb || (char*)n->bb+nb>(char*)n->c){fprintf(stderr,"overlap\n");exit(2);}
 run(n,-1);double baseline[TRIALS],candidate[TRIALS],ratios[TRIALS];
 /* ABBA: baseline always uses aligned pointers at the same fixed locations. */
 for(int t=0;t<TRIALS;t++){
  int reverse=rand32()&1;double a1,a2,b1,b2;
  for(int p=0;p<4;p++){
   int choose_candidate=reverse?(p==0||p==3):(p==1||p==2);
   float *save_a=n->a,*save_b=n->bb,*save_c=n->c;
   if(!choose_candidate){n->a=(float*)n->base;n->bb=(float*)((char*)n->base+4096);n->c=(float*)((char*)n->base+8192);}
   run(n,-1);double v=timed(n,layer);
   n->a=save_a;n->bb=save_b;n->c=save_c;
   if(p==0){if(choose_candidate)b1=v;else a1=v;}else if(p==1){if(choose_candidate)b1=v;else a1=v;}else if(p==2){if(choose_candidate)b2=v;else a2=v;}else{if(choose_candidate)b2=v;else a2=v;}
  }
  baseline[t]=(a1+a2)/2;candidate[t]=(b1+b2)/2;ratios[t]=100*(candidate[t]/baseline[t]-1);
 }
 fprintf(f,"%d,%d,%d,%d,%d,%d,%.4f,%.4f,%+.4f\n",netid,layer,shift_a,shift_b,shift_c,gap,med(baseline),med(candidate),med(ratios));
}
int main(void){FILE*f=fopen("sweep.csv","w");if(!f){perror("sweep.csv");return 1;}fprintf(f,"network_id,layer,shift_a_bytes,shift_b_bytes,shift_c_bytes,gap_bytes,baseline_ns,candidate_ns,paired_delta_pct\n");const int dims[][3]={{64,32,16},{512,256,128}};for(int k=0;k<2;k++){Net n={0};init(&n,dims[k][0],dims[k][1],dims[k][2]);for(int layer=-1;layer<3;layer++){
 for(int s=0;s<=60;s+=12){measure(&n,f,k,layer,s,0,0,0);measure(&n,f,k,layer,0,s,0,0);measure(&n,f,k,layer,0,0,s,0);}
 for(int g=64;g<=1024;g*=2)measure(&n,f,k,layer,0,0,0,g);
 }finish(&n);fprintf(stderr,"completed network %d\n",k);}fclose(f);fprintf(stderr,"guard=%g\n",guard);return 0;}
