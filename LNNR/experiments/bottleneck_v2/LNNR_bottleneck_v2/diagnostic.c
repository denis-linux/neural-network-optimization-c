/*
 * Диагностический тест LNNR. Комментарии для начинающих.
 * A — обычное выделение памяти на каждом инференсе.
 * B — отдельные постоянные буферы.
 * C — общая Memory Arena по плану First Fit.
 * D — тот же план, но начало Arena сдвинуто на 64 байта.
 *
 * Сравнение C и D проверяет, зависит ли время от адреса буферов.
 * Даже если разница есть, это ещё не доказательство проблемы кэша.
 * Планы создаются заранее, поэтому время планирования замеряется отдельно.
 */
/*
 * Повторная проверка идеи LNNR на настоящих функциях CMSIS-NN.
 * A: выделяем память при каждом запуске сети.
 * B: выделяем отдельные буферы один раз заранее.
 * C: используем одну область памяти и повторно занимаем освободившиеся участки.
 *
 * Важно: план First Fit рассчитывается ДО измерения инференса.
 * Поэтому этот тест не может доказать, что именно поиск свободного места
 * замедляет вычисления. Он сравнивает готовые схемы размещения памяти.
 */
#define _POSIX_C_SOURCE 200809L
#include "arm_nnfunctions.h"
#include "lnnr_graph.h"
#include <float.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#define REPEATS 21
#define INNER 500
#define WARMUP 30
/* volatile не даёт компилятору полностью удалить результаты вычислений. */
static volatile double sink=0;
static double tick(void){struct timespec t;clock_gettime(CLOCK_MONOTONIC,&t);return (double)t.tv_sec+1e-9*t.tv_nsec;}
static int cmp_double(const void *a,const void *b){double x=*(const double*)a,y=*(const double*)b;return (x>y)-(x<y);}
static uint32_t rng=0x12345678u;
static uint32_t next_rng(void){rng^=rng<<13;rng^=rng>>17;rng^=rng<<5;return rng;}
typedef struct {int n[4];float *w[3],*bias[3],*input;LNNR_Plan plan;LNNR_GraphAnalysis analysis;size_t bytes[3];} Net;
static int init_net(Net *net,int a,int b,int c){
 memset(net,0,sizeof(*net));net->n[0]=128;net->n[1]=a;net->n[2]=b;net->n[3]=c;
 net->input=malloc(128*sizeof(float));if(!net->input)return -1;
 for(int j=0;j<128;j++)net->input[j]=(float)((int)(next_rng()%101)-50)*0.01f;
 for(int i=0;i<3;i++){
  net->bytes[i]=(size_t)net->n[i+1]*sizeof(float);
  net->w[i]=malloc((size_t)net->n[i]*net->n[i+1]*sizeof(float));
  net->bias[i]=malloc(net->bytes[i]);if(!net->w[i]||!net->bias[i])return -1;
  for(size_t k=0;k<(size_t)net->n[i]*net->n[i+1];k++)net->w[i][k]=(float)((int)(next_rng()%201)-100)*0.0005f;
  for(int k=0;k<net->n[i+1];k++)net->bias[i][k]=(float)((int)(next_rng()%31)-15)*0.001f;
 }
 LNNR_Op ops[3]={0};for(int i=0;i<3;i++){ops[i].output_id=i;ops[i].output_bytes=net->bytes[i];ops[i].input_count=1;ops[i].inputs[0]=i?i-1:LNNR_EXTERNAL_INPUT;}
 return lnnr_plan_graph(ops,3,2,16,&net->analysis,&net->plan);
}
static void destroy_net(Net *n){for(int i=0;i<3;i++){free(n->w[i]);free(n->bias[i]);}free(n->input);}
static int layer(Net *n,int i,const float *src,float *dst){
 cmsis_nn_dims id={.n=1,.h=1,.w=1,.c=n->n[i]};
 cmsis_nn_dims fd={.n=n->n[i],.h=1,.w=1,.c=n->n[i+1]};
 cmsis_nn_dims bd={.n=1,.h=1,.w=1,.c=n->n[i+1]};
 cmsis_nn_dims od={.n=1,.h=1,.w=1,.c=n->n[i+1]};
 cmsis_nn_fc_params_f32 p={0};p.activation.min=i==2?-FLT_MAX:0.0f;p.activation.max=FLT_MAX;p.weight_format=ARM_NN_WEIGHT_FORMAT_STANDARD;
 return (int)arm_fully_connected_f32(NULL,&p,&id,src,&fd,n->w[i],&bd,n->bias[i],&od,dst,ARM_NN_LAYOUT_NHWC);
}
static int inference(Net *n,int mode,float *persistent[3],float *arena,float *output){
 float *buf[3]={0};if(mode==0){for(int i=0;i<3;i++){buf[i]=malloc(n->bytes[i]);if(!buf[i]){for(int j=0;j<3;j++)free(buf[j]);return -1;}}}
 else if(mode==1){for(int i=0;i<3;i++)buf[i]=persistent[i];}
 else {
  /* Смещения планировщика заданы в БАЙТАХ, а не в элементах float.
   * Если прибавить смещение прямо к float*, оно умножится на sizeof(float)
   * и запись выйдет за границы выделенной памяти. */
  for(int i=0;i<3;i++)
   buf[i]=(float*)(void*)((unsigned char*)arena+n->plan.tensors[i].offset);
 }
 int rc=0;for(int i=0;i<3;i++){const float *src=i?buf[i-1]:n->input;if(layer(n,i,src,buf[i])!=0){rc=-2;break;}}
 if(!rc)memcpy(output,buf[2],n->bytes[2]);
 if(mode==0)for(int i=0;i<3;i++)free(buf[i]);
 return rc;
}
static int benchmark(int a,int b,int c,FILE *csv){
 Net n;if(init_net(&n,a,b,c)){fprintf(stderr,"init/graph failed\n");return -1;}
 float *p[3]={0};for(int i=0;i<3;i++)p[i]=malloc(n.bytes[i]);
 float *arena=malloc(n.plan.arena_bytes+128),*out=malloc(n.bytes[2]),*ref=malloc(n.bytes[2]);
 if(!p[0]||!p[1]||!p[2]||!arena||!out||!ref)return -1;
 if(inference(&n,1,p,arena,ref)){fprintf(stderr,"CMSIS-NN reference failed\n");return -1;}
 for(int m=0;m<4;m++){if(inference(&n,m,p,m==3?arena+16:arena,out))return -1;for(int j=0;j<c;j++)if(fabsf(out[j]-ref[j])>1e-5f){fprintf(stderr,"output mismatch\n");return -1;}}
 /* Порядок A/B/C меняется в каждой серии, чтобы уменьшить влияние нагрева. */
 double samples[4][REPEATS];
 for(int r=0;r<REPEATS;r++){
  int order[4]={0,1,2,3};for(int k=3;k>0;k--){int j=(int)(next_rng()%(unsigned)(k+1));int t=order[k];order[k]=order[j];order[j]=t;}
  for(int oi=0;oi<4;oi++){int m=order[oi];for(int j=0;j<WARMUP;j++)if(inference(&n,m,p,m==3?arena+16:arena,out))return -1;
   double t0=tick();for(int j=0;j<INNER;j++){if(inference(&n,m,p,m==3?arena+16:arena,out))return -1;sink+=out[0];}
   samples[m][r]=(tick()-t0)*1e6/INNER;
  }
 }
 double med[4];for(int m=0;m<4;m++){qsort(samples[m],REPEATS,sizeof(double),cmp_double);med[m]=samples[m][REPEATS/2];}
 /* Отдельно измеряем стоимость построения плана. Она НЕ входит во время инференса. */
 double planning[101];LNNR_Op ops[3]={0};for(int i=0;i<3;i++){ops[i].output_id=i;ops[i].output_bytes=n.bytes[i];ops[i].input_count=1;ops[i].inputs[0]=i?i-1:LNNR_EXTERNAL_INPUT;}
 for(int r=0;r<101;r++){LNNR_Plan pp;LNNR_GraphAnalysis ga;double t=tick();if(lnnr_plan_graph(ops,3,2,16,&ga,&pp))return -1;planning[r]=(tick()-t)*1e6;}
 qsort(planning,101,sizeof(double),cmp_double);
 size_t separate=n.bytes[0]+n.bytes[1]+n.bytes[2];
 printf("%d->%d->%d->%d | A %.3f | B %.3f | C %.3f | D %.3f мкс | C/B %+.2f%% | D/B %+.2f%% | arena %zu/%zu B | plan %.3f мкс\n",128,a,b,c,med[0],med[1],med[2],med[3],100*(med[2]/med[1]-1),100*(med[3]/med[1]-1),n.plan.arena_bytes,separate,planning[50]);
 fprintf(csv,"128,%d,%d,%d,%.6f,%.6f,%.6f,%.6f,%.4f,%.4f,%zu,%zu,%.6f\n",a,b,c,med[0],med[1],med[2],med[3],100*(med[2]/med[1]-1),100*(med[3]/med[1]-1),n.plan.arena_bytes,separate,planning[50]);fflush(csv);
 for(int i=0;i<3;i++)free(p[i]);free(arena);free(out);free(ref);destroy_net(&n);return 0;
}
int main(int argc,char **argv){const char *path=argc>1?argv[1]:"tradeoff.csv";FILE *csv=fopen(path,"w");if(!csv){perror(path);return 1;}
 fprintf(csv,"input,hidden1,hidden2,output,A_us,B_us,C_us,D_us,C_vs_B_percent,D_vs_B_percent,arena_bytes,separate_bytes,planner_us\n");
 puts("CMSIS-NN float32: 21 серия, по 500 запусков; положительный процент означает замедление.");
 puts("D: та же Arena, но адрес начала сдвинут на 64 байта (16 float).");
 const int cases[][3]={{16,16,16},{64,32,16},{128,64,32},{256,128,64},{512,256,128}};
 for(size_t i=0;i<sizeof(cases)/sizeof(cases[0]);i++)if(benchmark(cases[i][0],cases[i][1],cases[i][2],csv)){fclose(csv);return 2;}
 fclose(csv);printf("CSV: %s\n",path);return 0;
}
