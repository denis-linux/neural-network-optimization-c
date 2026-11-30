#ifndef LNNR_H
#define LNNR_H
#include <stddef.h>
#include <stdint.h>
#define LNNR_MAX_NODES 32
#define LNNR_ALIGN 16

typedef enum { LNNR_INPUT, LNNR_DENSE_RELU, LNNR_ADD } lnnr_op;
typedef struct {
    lnnr_op op;
    int a,b;
    size_t len;
    const float *weights,*bias;
} lnnr_node;
typedef struct {
    int count,output;
    lnnr_node nodes[LNNR_MAX_NODES];
} lnnr_graph;
typedef struct {
    size_t offsets[LNNR_MAX_NODES];
    size_t arena_bytes, separate_bytes;
    int last_use[LNNR_MAX_NODES];
} lnnr_plan;
int lnnr_plan_graph(const lnnr_graph *g,lnnr_plan *p);
int lnnr_execute(const lnnr_graph *g,const lnnr_plan *p,const float *input,float *output,void *arena,size_t arena_bytes);
int lnnr_execute_separate(const lnnr_graph *g,const float *input,float *output,float *buffers[LNNR_MAX_NODES]);
int lnnr_reference(const lnnr_graph *g,const float *input,float *output);
#endif
