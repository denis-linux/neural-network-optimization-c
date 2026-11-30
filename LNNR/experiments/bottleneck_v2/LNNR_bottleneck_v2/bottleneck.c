/*
 * Поиск возможного узкого места в выполнении нейросети.
 *
 * Этот файл использует те же функции и данные, что diagnostic.c.
 * Мы не меняем математические операции: вызываем arm_fully_connected_f32.
 *
 * ВАЖНО: здесь мы измеряем признаки узкого места, а не доказываем его
 * существование. Небольшие отличия во времени могут быть обычным шумом.
 */
#define main lnnr_original_diagnostic_main
#include "diagnostic.c"
#undef main

#define SERIES 25
#define CALLS 1200

/* Запись одной строки CSV. Файл удобно открыть в Excel или Python. */
static void write_result(FILE *f, const char *experiment, int h1, int h2, int h3,
                         int layer_id, int shift, double b, double c) {
    fprintf(f, "%s,%d,%d,%d,%d,%d,%.9f,%.9f,%+.5f\n",
            experiment,h1,h2,h3,layer_id,shift,b,c,100.0*(c/b-1.0));
    fflush(f);
}

/*
 * Одна серия: запускаем только выбранный слой много раз.
 * На вход подаётся заранее вычисленная активация, чтобы исключить
 * время предыдущих слоёв. В обеих версиях входные числа одинаковы.
 */
static double time_layer(Net *net, int layer_id, const float *input, float *output) {
    double t0 = tick();
    for (int j=0; j<CALLS; j++) {
        if (layer(net,layer_id,input,output) != 0) {
            fprintf(stderr,"Ошибка CMSIS-NN на слое %d\n",layer_id+1);
            exit(3);
        }
        /* Читаем результат: компилятор не должен выбрасывать вычисление. */
        sink += output[0];
    }
    return (tick()-t0)*1e6/CALLS;
}

/* Медиана — центральное измерение после сортировки. */
static double median(double *a, int n) {
    qsort(a,(size_t)n,sizeof(double),cmp_double);
    return a[n/2];
}

static int inspect_network(FILE *f, int h1, int h2, int h3) {
    Net net;
    if (init_net(&net,h1,h2,h3) != 0) {
        fprintf(stderr,"Не удалось создать сеть\n");
        return 1;
    }
    float *b[3]={0};
    for(int i=0;i<3;i++) b[i]=malloc(net.bytes[i]);
    /* Дополнительные 256 байт нужны для сдвигов без выхода за границы. */
    unsigned char *raw=malloc(net.plan.arena_bytes+256);
    float *reference=malloc(net.bytes[2]);
    float *check=malloc(net.bytes[2]);
    if(!b[0]||!b[1]||!b[2]||!raw||!reference||!check) {
        fprintf(stderr,"Недостаточно памяти\n");return 1;
    }
    if(inference(&net,1,b,(float*)(void*)raw,reference)!=0) return 1;

    /* Входы отдельных слоёв сначала вычисляем на обычных буферах B. */
    const float *inputs[3]={net.input,b[0],b[1]};
    for(int i=0;i<3;i++) {
        if(layer(&net,i,inputs[i],b[i])!=0) return 1;
    }

    /* Проверяем несколько адресов одной и той же Arena.
     * Все смещения кратны 16 байтам, чтобы не нарушить выравнивание. */
    const int shifts[]={0,16,32,64,128};
    for(size_t s=0;s<sizeof(shifts)/sizeof(shifts[0]);s++) {
        unsigned char *arena=raw+shifts[s];
        float *c[3];
        for(int i=0;i<3;i++) {
            /* В плане смещения в БАЙТАХ. Поэтому сначала unsigned char*. */
            c[i]=(float*)(void*)(arena+net.plan.tensors[i].offset);
        }
        if(inference(&net,2,b,(float*)(void*)arena,check)!=0) return 1;
        for(int k=0;k<h3;k++) {
            if(fabsf(reference[k]-check[k])>1e-5f) {
                fprintf(stderr,"Ошибка результата при сдвиге %d, элемент %d\n",shifts[s],k);
                return 1;
            }
        }
        /*
         * Сначала измеряем сеть целиком. Порядок B/C чередуется,
         * чтобы один режим не получал систематического преимущества.
         */
        double all_b[SERIES],all_c[SERIES];
        for(int r=0;r<SERIES;r++) {
            int first=r%2;
            for(int o=0;o<2;o++) {
                int mode=(first+o)%2; /* 0: B, 1: C */
                for(int j=0;j<40;j++) {
                    if(inference(&net,mode?2:1,b,(float*)(void*)arena,check)!=0)return 1;
                }
                double start=tick();
                for(int j=0;j<CALLS;j++) {
                    if(inference(&net,mode?2:1,b,(float*)(void*)arena,check)!=0)return 1;
                    sink+=check[0];
                }
                double us=(tick()-start)*1e6/CALLS;
                if(mode)all_c[r]=us;else all_b[r]=us;
            }
        }
        double mb=median(all_b,SERIES),mc=median(all_c,SERIES);
        write_result(f,"network",h1,h2,h3,0,shifts[s],mb,mc);
        printf("%d->%d->%d->%d | Arena +%d | вся сеть B %.3f C %.3f мкс | %+.2f%%\n",
               128,h1,h2,h3,shifts[s],mb,mc,100*(mc/mb-1));

        /*
         * Послойные измерения: каждый слой получает одинаковый вход
         * и выполняет одинаковую математику. Отличается только адрес
         * выходного буфера. Это тест гипотезы о размещении данных.
         *
         * Важное ограничение: отдельный слой может вести себя иначе,
         * чем последовательность из трёх слоёв из-за состояния кэша.
         */
        for(int i=0;i<3;i++) {
            double sb[SERIES],sc[SERIES];
            for(int r=0;r<SERIES;r++) {
                int first=r%2;
                for(int o=0;o<2;o++) {
                    int mode=(first+o)%2;
                    float *dst=mode?c[i]:b[i];
                    for(int j=0;j<40;j++) {
                        if(layer(&net,i,inputs[i],dst)!=0)return 1;
                    }
                    double us=time_layer(&net,i,inputs[i],dst);
                    if(mode)sc[r]=us;else sb[r]=us;
                }
            }
            double lb=median(sb,SERIES),lc=median(sc,SERIES);
            write_result(f,"layer",h1,h2,h3,i+1,shifts[s],lb,lc);
            printf("  слой %d | B %.3f C %.3f мкс | %+.2f%%\n",i+1,lb,lc,100*(lc/lb-1));
        }
    }
    for(int i=0;i<3;i++)free(b[i]);
    free(raw);free(reference);free(check);destroy_net(&net);
    return 0;
}

int main(int argc,char **argv) {
    const char *path=argc>1?argv[1]:"bottleneck.csv";
    FILE *f=fopen(path,"w");
    if(!f){perror(path);return 2;}
    fprintf(f,"experiment,hidden1,hidden2,output,layer,arena_shift_bytes,B_us,C_us,C_vs_B_percent\n");
    puts("=== Поиск узкого места: CMSIS-NN FP32, B против C ===");
    puts("Положительный процент: C медленнее B. Разница не равна доказательству причины.");
    const int networks[][3]={{16,16,16},{64,32,16},{128,64,32},{256,128,64},{512,256,128}};
    for(size_t i=0;i<sizeof(networks)/sizeof(networks[0]);i++) {
        if(inspect_network(f,networks[i][0],networks[i][1],networks[i][2])) {
            fclose(f);return 3;
        }
    }
    fclose(f);
    printf("\nГотово. Таблица: %s\n",path);
    return 0;
}
