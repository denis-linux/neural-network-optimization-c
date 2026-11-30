#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <time.h>
#include <pthread.h>
#include <stdatomic.h>
#include <math.h>
#include <sched.h>
static double now(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return t.tv_sec+t.tv_nsec*1e-9;}
static float weights[128*64+64*32+32*16];
static volatile float sink;
static void fc(const float*x,float*y,const float*w,int in,int out){for(int j=0;j<out;j++){float s=0;for(int k=0;k<in;k++)s+=x[k]*w[j*in+k];y[j]=s>0?s:0;}}
// graph: input128 -> FC64 -> FC32 -> FC16; optional branch: FC32 and FC16 both consume FC64, then merge 16
static void inference(float*arena,int strategy){float input[128];for(int i=0;i<128;i++)input[i]=(i%13)*0.001f;
 float *a,*b,*c; if(strategy==0){a=malloc(64*4);b=malloc(32*4);c=malloc(16*4);}else if(strategy==1){a=arena;b=arena+64;c=arena+96;}else {a=arena;b=arena+64;c=arena;}
 fc(input,a,weights,128,64);fc(a,b,weights+8192,64,32);fc(b,c,weights+8192+2048,32,16);sink=c[0];if(strategy==0){free(a);free(b);free(c);}}
// Use safe graph mode only for chain; branch mode evaluated in planner model separately.
struct arg{int strategy;int jobs;int threads;int bytes;atomic_int next;};
static void*worker(void*vp){struct arg*z=vp;float*arena=malloc(z->bytes+256);if(!arena)abort();while(1){int id=atomic_fetch_add(&z->next,1);if(id>=z->jobs)break;inference(arena,z->strategy);}free(arena);return NULL;}
int main(int argc,char**argv){if(argc!=6){fprintf(stderr,"usage: %s strategy threads jobs budget_bytes repetition\n",argv[0]);return 2;}int s=atoi(argv[1]),n=atoi(argv[2]),jobs=atoi(argv[3]),budget=atoi(argv[4]),rep=atoi(argv[5]);if(s<0||s>2||n<1||n>32)return 2;for(int i=0;i<sizeof(weights)/sizeof(float);i++)weights[i]=(i%19-9)*0.0001f;
 int activation=s==2?384:448; // 384B arena vs 448B separate buffers, conservative allocation model
 int allowed=budget/activation;if(n>allowed)n=allowed;if(n<1){printf("%d,%d,%d,%d,%d,0,0,0\n",s,rep,budget,activation,allowed);return 0;}
 struct arg a={.strategy=s,.jobs=jobs,.threads=n,.bytes=activation};atomic_init(&a.next,0);pthread_t t[32];double st=now();for(int i=0;i<n;i++)pthread_create(&t[i],NULL,worker,&a);for(int i=0;i<n;i++)pthread_join(t[i],NULL);double dt=now()-st;printf("%d,%d,%d,%d,%d,%d,%.6f,%.2f\n",s,rep,budget,activation,allowed,n,dt,jobs/dt);return 0;}
