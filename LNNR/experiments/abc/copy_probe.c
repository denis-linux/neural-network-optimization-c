#define _POSIX_C_SOURCE 200809L
#include <stdio.h>
#include <stdint.h>
#include <time.h>
#include <string.h>
#include <stdlib.h>
static double tick(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return t.tv_sec+t.tv_nsec*1e-9;}
static volatile float sink;
int main(int argc,char**argv){int mode=argc>1?atoi(argv[1]):0,rep=argc>2?atoi(argv[2]):1;enum{N=2000000,S=64};float a[S],b[S];for(int i=0;i<S;i++)a[i]=i*.01f;double t=tick();float acc=0;for(int k=0;k<N;k++){a[k%S]+=.0000001f;float*p=a;if(mode==0){memcpy(b,a,sizeof a);p=b;}acc+=p[(k*13)%S];}sink=acc;printf("%d,%d,%d,%.6f,%.3f\n",mode,rep,N,tick()-t,acc);return 0;}
