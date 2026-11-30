#include <float.h>
#include <math.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include "arm_nnfunctions.h"
#include "lnnr_planner.h"
#include "lnnr_graph.h"

/* Same float32 FC kernels and data in all modes. */
#define LAYERS 3
#define WARMUP 100
#define BATCHES 20
#define RUNS_PER_BATCH 1000
static const int sizes[4] = {128, 64, 32, 16};
static float input[128];
static float weights[128*64 + 64*32 + 32*16];
static float biases[64+32+16];
static volatile double checksum_sink;
static size_t alloc_calls, free_calls;

static void *tracked_malloc(size_t n) { void *p = malloc(n); if (p) ++alloc_calls; return p; }
static void tracked_free(void *p) { if (p) { ++free_calls; free(p); } }

static void init_data(void) {
    for (int i=0; i<128; ++i) input[i]=(float)((i%17)-8)/17.0f;
    for (size_t i=0; i<sizeof(weights)/sizeof(weights[0]); ++i)
        weights[i]=(float)(((int)(i%13))-6)/29.0f;
    for (size_t i=0; i<sizeof(biases)/sizeof(biases[0]); ++i)
        biases[i]=(float)(i%7)/10.0f;
}

static int fc(int layer, const float *src, float *dst) {
    int in=sizes[layer], out=sizes[layer+1];
    int woff=0, boff=0;
    for(int k=0;k<layer;++k) { woff+=sizes[k]*sizes[k+1]; boff+=sizes[k+1]; }
    cmsis_nn_dims id={.n=1,.h=1,.w=1,.c=in};
    cmsis_nn_dims fd={.n=in,.h=1,.w=1,.c=out};
    cmsis_nn_dims bd={.n=1,.h=1,.w=1,.c=out};
    cmsis_nn_dims od={.n=1,.h=1,.w=1,.c=out};
    cmsis_nn_fc_params_f32 params={0};
    params.activation.min=layer==LAYERS-1 ? -FLT_MAX : 0.0f;
    params.activation.max=FLT_MAX;
    params.weight_format=ARM_NN_WEIGHT_FORMAT_STANDARD;
    int status = (int)arm_fully_connected_f32(NULL,&params,&id,src,&fd,weights+woff,
                                        &bd,biases+boff,&od,dst,ARM_NN_LAYOUT_NHWC);
    if (status) fprintf(stderr,"CMSIS-NN error: layer=%d input=%d output=%d status=%d\n",layer+1,in,out,status);
    return status;
}

typedef enum { BASELINE, PREALLOCATED, ARENA } Mode;
typedef struct { float *a,*b,*c,*base; size_t arena_bytes; LNNR_Plan plan; } Buffers;
static int setup(Mode mode, Buffers *b) {
    memset(b,0,sizeof(*b));
    if(mode==ARENA) {
        LNNR_Op ops[LAYERS] = {
            {.output_id=0,.output_bytes=64*sizeof(float),.input_count=1,.inputs={LNNR_EXTERNAL_INPUT}},
            {.output_id=1,.output_bytes=32*sizeof(float),.input_count=1,.inputs={0}},
            {.output_id=2,.output_bytes=16*sizeof(float),.input_count=1,.inputs={1}}
        };
        LNNR_GraphAnalysis graph;
        if (lnnr_plan_graph(ops,LAYERS,2,16,&graph,&b->plan)) return -1;
        b->arena_bytes=b->plan.arena_bytes;
        b->base=tracked_malloc(b->arena_bytes);
        if(!b->base) return -1;
        b->a=(float *)((unsigned char *)b->base+b->plan.tensors[0].offset);
        b->b=(float *)((unsigned char *)b->base+b->plan.tensors[1].offset);
        b->c=(float *)((unsigned char *)b->base+b->plan.tensors[2].offset);
    } else if(mode==PREALLOCATED) {
        b->a=tracked_malloc(64*sizeof(float));
        b->b=tracked_malloc(32*sizeof(float));
        b->c=tracked_malloc(16*sizeof(float));
        if(!b->a || !b->b || !b->c) return -1;
    }
    return 0;
}
static void teardown(Mode mode, Buffers *b) {
    if(mode==ARENA) tracked_free(b->base);
    else { tracked_free(b->a); tracked_free(b->b); tracked_free(b->c); }
}
static int inference(Mode mode, Buffers *b, float result[16]) {
    float *a=b->a,*c=b->c,*d=b->b;
    if(mode==BASELINE) {
        a=tracked_malloc(64*sizeof(float)); d=tracked_malloc(32*sizeof(float));
        c=tracked_malloc(16*sizeof(float));
        if(!a||!d||!c) { tracked_free(a); tracked_free(d); tracked_free(c); return -1; }
    }
    int status=fc(0,input,a);
    if(!status) status=fc(1,a,d);
    if(!status) status=fc(2,d,c);
    if(!status) memcpy(result,c,16*sizeof(float));
    if(mode==BASELINE) { tracked_free(a); tracked_free(d); tracked_free(c); }
    return status;
}
static int compare_doubles(const void *a,const void *b) {
    double x=*(const double *)a,y=*(const double *)b;
    return (x>y)-(x<y);
}
static double now_seconds(void) {
#if defined(CLOCK_MONOTONIC)
    struct timespec ts;
    if(clock_gettime(CLOCK_MONOTONIC,&ts)==0) return (double)ts.tv_sec+ts.tv_nsec*1e-9;
#endif
    return (double)clock()/CLOCKS_PER_SEC;
}
static const char *mode_name(Mode m) {
    return m==BASELINE?"A baseline (per-inference malloc/free)":
           m==PREALLOCATED?"B preallocated (3 persistent buffers)":
                           "C arena (automatic First Fit planner)";
}
static int benchmark(Mode mode, const float reference[16]) {
    Buffers b;
    if(setup(mode,&b)) { fprintf(stderr,"setup failed\n"); teardown(mode,&b); return -1; }
    float out[16];
    for(int i=0;i<WARMUP;++i) if(inference(mode,&b,out)) return -1;
    float max_error=0;
    for(int i=0;i<16;++i) {
        float e=fabsf(out[i]-reference[i]); if(e>max_error) max_error=e;
    }
    if(max_error>1e-5f) { fprintf(stderr,"Numerical mismatch in %s: %g\n",mode_name(mode),(double)max_error); return -1; }
    alloc_calls=free_calls=0; /* count only benchmark inference operations */
    double timings[BATCHES], checksum=0;
    for(int batch=0;batch<BATCHES;++batch) {
        double start=now_seconds();
        for(int i=0;i<RUNS_PER_BATCH;++i) {
            if(inference(mode,&b,out)) return -1;
            checksum+=out[(batch+i)%16];
        }
        timings[batch]=(now_seconds()-start)*1e6/RUNS_PER_BATCH;
    }
    size_t alloc_inference=alloc_calls, free_inference=free_calls;
    qsort(timings,BATCHES,sizeof(timings[0]),compare_doubles);
    double median=(timings[BATCHES/2-1]+timings[BATCHES/2])/2;
    /* Nearest-rank P95 of batch-average latency, NOT individual inference P95. */
    double p95=timings[(95*BATCHES+99)/100-1];
    checksum_sink=checksum;
    printf("\n%s\n",mode_name(mode));
    printf("Median: %.3f us/inference | P95 batch mean: %.3f us/inference\n",median,p95);
    printf("Alloc/free inside benchmark: %zu / %zu (per inference: %.0f / %.0f)\n",
           alloc_inference,free_inference,(double)alloc_inference/(BATCHES*RUNS_PER_BATCH),
           (double)free_inference/(BATCHES*RUNS_PER_BATCH));
    printf("Output max abs error: %.9g | checksum: %.12f\n",(double)max_error,checksum);
    printf("Persistent activation bytes: %d (excluding weights, input, allocator metadata)\n",
           mode==ARENA?(int)b.arena_bytes:mode==PREALLOCATED?448:0);
    teardown(mode,&b);
    return 0;
}
int main(void) {
    init_data();
    Buffers b={0}; float ref[16];
    if(setup(PREALLOCATED,&b) || inference(PREALLOCATED,&b,ref)) {
        fprintf(stderr,"Reference inference failed\n"); teardown(PREALLOCATED,&b); return 1;
    }
    teardown(PREALLOCATED,&b);
    printf("CMSIS-NN float32 FC benchmark: 128 -> 64 -> 32 -> 16\n");
    printf("Warmup=%d, batches=%d, runs/batch=%d\n",WARMUP,BATCHES,RUNS_PER_BATCH);
    for(int m=0;m<3;++m) if(benchmark((Mode)m,ref)) return 1;
    LNNR_Plan plan;
    LNNR_GraphAnalysis graph;
    LNNR_Op ops[LAYERS] = {
        {.output_id=0,.output_bytes=64*sizeof(float),.input_count=1,.inputs={LNNR_EXTERNAL_INPUT}},
        {.output_id=1,.output_bytes=32*sizeof(float),.input_count=1,.inputs={0}},
        {.output_id=2,.output_bytes=16*sizeof(float),.input_count=1,.inputs={1}}
    };
    if (lnnr_plan_graph(ops,LAYERS,2,16,&graph,&plan)) return 1;
    puts("Graph analyzer: topological ordering and tensor lifetimes computed automatically");
    printf("\nAutomatic First Fit plan: arena=%zu bytes, alignment=%zu\n",plan.arena_bytes,plan.alignment);
    for (size_t i=0; i<plan.count; ++i)
        printf("  output layer %zu: bytes=%zu offset=%zu lifetime=[%u,%u)\n",i+1,
            plan.tensors[i].bytes,plan.tensors[i].offset,
            plan.tensors[i].first_use,plan.tensors[i].last_use);
    return 0;
}
