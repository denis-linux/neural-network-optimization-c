#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <pthread.h>
#include <stdatomic.h>
#include <time.h>
#include <string.h>
static double tm(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return t.tv_sec+t.tv_nsec*1e-9;}
static float W1[64][128],W2[32][64],W3[16][32];
static void fc(const float*x,float*y,const float*w,int ni,int no){for(int j=0;j<no;j++){float s=0;for(int k=0;k<ni;k++)s+=x[k]*w[j*ni+k];y[j]=s>0?s:0;}}
typedef struct {int strategy;double end;uint64_t count;double checksum;} Arg;
static void*work(void*v){Arg*a=v;float x[128],out[16];for(int k=0;k<128;k++)x[k]=(float)(k%13)*.001f;float *buf=malloc(a->strategy==1?384:448);if(!buf)abort();float *p=buf,*q=buf+64,*r=a->strategy==1?buf:buf+96;uint64_t n=0;double check=0;while(tm()<a->end){fc(x,p,&W1[0][0],128,64);fc(p,q,&W2[0][0],64,32);fc(q,r,&W3[0][0],32,16);memcpy(out,r,sizeof out);check+=out[n%16];n++;}a->count=n;a->checksum=check;free(buf);return NULL;}
int main(int argc,char**argv){if(argc!=6){fprintf(stderr,"usage: bench strategy(0=separate,1=arena) threads duration_s budget repetition\n");return 2;}int strategy=atoi(argv[1]),threads=atoi(argv[2]),budget=atoi(argv[4]),rep=atoi(argv[5]);double duration=atof(argv[3]);if(threads<1||threads>8||duration<=0)return 2;for(int j=0;j<64;j++)for(int k=0;k<128;k++)W1[j][k]=((j*13+k*7)%19-9)*.0001f;for(int j=0;j<32;j++)for(int k=0;k<64;k++)W2[j][k]=((j*13+k*7)%19-9)*.0001f;for(int j=0;j<16;j++)for(int k=0;k<32;k++)W3[j][k]=((j*13+k*7)%19-9)*.0001f;
Arg a[8];pthread_t p[8];double start=tm(),end=start+duration;for(int i=0;i<threads;i++){a[i]=(Arg){.strategy=strategy,.end=end};pthread_create(&p[i],NULL,work,&a[i]);}uint64_t total=0;double check=0;for(int i=0;i<threads;i++){pthread_join(p[i],NULL);total+=a[i].count;check+=a[i].checksum;}double elapsed=tm()-start;printf("%d,%d,%d,%d,%.5f,%llu,%.3f,%.9g\n",rep,budget,strategy,threads,elapsed,(unsigned long long)total,total/elapsed,check);return 0;}
