#define _POSIX_C_SOURCE 200809L
#include <ctype.h>
#include <errno.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

enum { BUCKETS = 4096 };
typedef struct { char *storage, **items; size_t count; } Terms;
typedef struct { char *data; size_t len, capacity; } Buffer;
typedef struct Phrase Phrase;
typedef struct { Phrase *to; size_t count, order; } Link;
struct Phrase {
    char *key, *text;
    size_t occurrences, count, capacity, cursor;
    Link *links;
    Terms terms;
    Phrase *fallback;
    int checked_fallback;
    Phrase *bucket_next, *in_order, *next_start;
};
static Phrase *table[BUCKETS], *first, *last, *last_start;

static void *allocate(void *old, size_t bytes) {
    void *p = realloc(old, bytes);
    if (!p) { fputs("Недостаточно памяти.\n", stderr); exit(1); }
    return p;
}

static char *trim(char *s) {
    while (isspace((unsigned char)*s)) ++s;
    size_t n = strlen(s);
    while (n && isspace((unsigned char)s[n-1])) --n;
    s[n] = 0;
    return s;
}

static size_t separator(const unsigned char *p) {
    if (*p < 128) return isalnum(*p) ? 0 : 1;
    if (*p == 0xc2 && (p[1] == 0xa0 || p[1] == 0xab || p[1] == 0xbb)) return 2;
    if (*p == 0xe2 && p[1] == 0x80 && p[2] >= 0x80 && p[2] <= 0xaf) return 3;
    return 0;
}

static char *make_key(const char *s) {
    char *result = allocate(NULL, strlen(s) + 1);
    char *out = result;
    const unsigned char *p = (const unsigned char *)s;
    int space = 0;
    while (*p) {
        size_t skip = separator(p);
        if (skip) { p += skip; space = out != result; continue; }
        if (space) { *out++ = ' '; space = 0; }
        unsigned c = *p++;
        if (c >= 'A' && c <= 'Z') c += 'a' - 'A';
        if (c == 0xd0 && *p >= 0x90 && *p <= 0xaf) {
            unsigned b = *p++;
            *out++ = (char)(b < 0xa0 ? 0xd0 : 0xd1);
            *out++ = (char)(b < 0xa0 ? b + 32 : b - 32);
        } else if (c == 0xd0 && *p == 0x81) {
            ++p; *out++ = (char)0xd1; *out++ = (char)0x91;
        } else *out++ = (char)c;
    }
    *out = 0;
    return result;
}

static int compare_terms(const void *a, const void *b) {
    return strcmp(*(char *const *)a, *(char *const *)b);
}

static Terms get_terms(const char *key) {
    Terms t = {0};
    size_t n = 1;
    for (const char *p = key; *p; ++p) n += *p == ' ';
    if (n > SIZE_MAX / sizeof *t.items) exit(1);
    t.items = allocate(NULL, n * sizeof *t.items);
    t.storage = allocate(NULL, strlen(key) + 1);
    strcpy(t.storage, key);
    char *state;
    for (char *w = strtok_r(t.storage, " ", &state); w; w = strtok_r(NULL, " ", &state))
        t.items[t.count++] = w;
    qsort(t.items, t.count, sizeof *t.items, compare_terms);
    size_t distinct = 0;
    for (size_t i = 0; i < t.count; ++i)
        if (!distinct || strcmp(t.items[i], t.items[distinct-1]))
            t.items[distinct++] = t.items[i];
    t.count = distinct;
    return t;
}

static Phrase **slot_for(const char *key) {
    uint32_t hash = 2166136261u;
    for (const unsigned char *p = (const unsigned char *)key; *p; ++p)
        hash = (hash ^ *p) * 16777619u;
    Phrase **slot = &table[hash % BUCKETS];
    while (*slot && strcmp((*slot)->key, key)) slot = &(*slot)->bucket_next;
    return slot;
}

static Phrase *observe_phrase(const char *text) {
    char *key = make_key(text);
    if (!*key) { free(key); return NULL; }
    Phrase **slot = slot_for(key);
    if (*slot) {
        free(key);
    } else {
        Phrase *p = allocate(NULL, sizeof *p);
        *p = (Phrase){ .key = key, .text = allocate(NULL, strlen(text) + 1) };
        strcpy(p->text, text);
        p->terms = get_terms(key);
        *slot = p;
        if (last) last->in_order = p; else first = p;
        last = p;
    }
    ++(*slot)->occurrences;
    return *slot;
}

static void observe_link(Phrase *from, Phrase *to) {
    if (from == to) return;
    for (size_t i = 0; i < from->count; ++i)
        if (from->links[i].to == to) { ++from->links[i].count; return; }
    if (from->count == from->capacity) {
        if (from->capacity > SIZE_MAX / sizeof(Link) / 2) {
            fputs("Слишком много переходов.\n", stderr); exit(1);
        }
        from->capacity = from->capacity ? 2 * from->capacity : 4;
        from->links = allocate(from->links, from->capacity * sizeof(Link));
    }
    size_t i = from->count++;
    from->links[i] = (Link){to, 1, i};
}

static void add_weighted_link(Phrase *from, Phrase *to, size_t weight) {
    if (from == to || weight == 0) return;
    for (size_t i = 0; i < from->count; ++i) {
        if (from->links[i].to == to) {
            from->links[i].count += weight;
            return;
        }
    }
    if (from->count == from->capacity) {
        if (from->capacity > SIZE_MAX / sizeof(Link) / 2) {
            fputs("Слишком много переходов.\n", stderr); exit(1);
        }
        from->capacity = from->capacity ? 2 * from->capacity : 4;
        from->links = allocate(from->links, from->capacity * sizeof(Link));
    }
    size_t i = from->count++;
    from->links[i] = (Link){to, weight, i};
}

static int rank_links(const void *left, const void *right) {
    const Link *a = left, *b = right;
    if (a->count != b->count) return a->count > b->count ? -1 : 1;
    return (a->order > b->order) - (a->order < b->order);
}

static void remember_start(Phrase *p) {
    if (p->next_start) return;
    if (last_start) {
        p->next_start = last_start->next_start;
        last_start->next_start = p;
    } else p->next_start = p;
    last_start = p;
}

static void append(Buffer *b, char c) {
    if (b->capacity - b->len < 2) {
        if (b->capacity > SIZE_MAX / 2) { fputs("Фраза слишком длинная.\n", stderr); exit(1); }
        b->capacity = b->capacity ? b->capacity * 2 : 128;
        b->data = allocate(b->data, b->capacity);
    }
    b->data[b->len++] = c;
    b->data[b->len] = 0;
}

static void finish_phrase(Buffer *b, Phrase **previous) {
    if (!b->len) return;
    Phrase *current = observe_phrase(trim(b->data));
    b->len = 0;
    if (!current) return;
    if (*previous) observe_link(*previous, current);
    else remember_start(current);
    *previous = current;
}

static double jaccard(const Phrase *a, const Phrase *b) {
    if (!a->terms.count || !b->terms.count) return 0.0;
    size_t i = 0, j = 0, common = 0;
    while (i < a->terms.count && j < b->terms.count) {
        int cmp = strcmp(a->terms.items[i], b->terms.items[j]);
        if (cmp < 0) ++i;
        else if (cmp > 0) ++j;
        else { ++common; ++i; ++j; }
    }
    size_t union_size = a->terms.count + b->terms.count - common;
    return union_size ? (double)common / union_size : 0.0;
}

/*
 * Главная новая логика:
 * Для каждой фразы ищем другие похожие фразы (по общим словам).
 * Если у похожей фразы есть продолжения — добавляем эти продолжения
 * как возможные переходы с весом, зависящим от похожести.
 * Так программа "видит" связи даже если фразы не стоят рядом в тексте.
 */
static void build_similarity_links(void) {
    size_t n = 0;
    for (Phrase *p = first; p; p = p->in_order) ++n;
    if (n < 2) return;

    Phrase **all = allocate(NULL, n * sizeof *all);
    size_t idx = 0;
    for (Phrase *p = first; p; p = p->in_order) all[idx++] = p;

    for (size_t i = 0; i < n; ++i) {
        Phrase *src = all[i];
        for (size_t j = 0; j < n; ++j) {
            if (i == j) continue;
            Phrase *other = all[j];
            double score = jaccard(src, other);
            if (score < 0.12) continue;   /* минимальный порог похожести */

            size_t weight = (size_t)(score * 20.0);
            if (weight < 1) weight = 1;

            /* Берём продолжения похожей фразы и предлагаем их текущей */
            for (size_t k = 0; k < other->count; ++k) {
                Phrase *cont = other->links[k].to;
                if (cont != src)
                    add_weighted_link(src, cont, weight);
            }

            /* Также слегка связываем сами похожие фразы (чтобы можно было перейти к ним) */
            add_weighted_link(src, other, weight / 2 + 1);
        }
    }
    free(all);
}

static int train(FILE *file, const char *path) {
    char *line = NULL;
    size_t cap = 0;
    ssize_t length;
    int first_line = 1, valid = 1;
    Buffer segment = {0};
    Phrase *previous = NULL;

    while ((length = getline(&line, &cap, file)) > 0) {
        if (length && line[length-1] == '\n') line[--length] = 0;
        if (length && line[length-1] == '\r') line[--length] = 0;

        char *s = line;
        if (first_line && (unsigned char)s[0] == 0xef &&
            (unsigned char)s[1] == 0xbb && (unsigned char)s[2] == 0xbf)
            s += 3;
        first_line = 0;
        s = trim(s);
        if (!*s) {
            finish_phrase(&segment, &previous);
            previous = NULL;
            continue;
        }
        if (segment.len && segment.data[segment.len-1] != ' ') append(&segment, ' ');
        while (*s) {
            if (strchr(",.!?", *s) || !strncmp(s, "…", 3)) {
                finish_phrase(&segment, &previous);
                s += (unsigned char)*s < 128 ? 1 : 3;
            } else if (isspace((unsigned char)*s)) {
                if (segment.len && segment.data[segment.len-1] != ' ') append(&segment, ' ');
                ++s;
            } else append(&segment, *s++);
        }
    }
    if (valid) finish_phrase(&segment, &previous);
    free(segment.data);
    free(line);
    if (!valid) return 0;
    if (ferror(file) || !feof(file)) { perror(path); return 0; }
    if (!first) { fprintf(stderr, "В файле %s нет фраз.\n", path); return 0; }

    /* Сначала сортируем уже имеющиеся (последовательные) связи */
    for (Phrase *p = first; p; p = p->in_order)
        if (p->count > 1) qsort(p->links, p->count, sizeof(Link), rank_links);

    /* Затем добавляем связи по смыслу */
    build_similarity_links();

    /* Финальная сортировка всех связей по силе */
    for (Phrase *p = first; p; p = p->in_order)
        if (p->count > 1) qsort(p->links, p->count, sizeof(Link), rank_links);
    return 1;
}

static Phrase *find_seed(const char *input) {
    char *key = make_key(input);
    size_t n = strlen(key);
    Phrase *best = *slot_for(key);
    if (!best && n)
        for (Phrase *p = first; p; p = p->in_order)
            if (!strncmp(p->key, key, n) && (!best || p->occurrences > best->occurrences))
                best = p;
    if (!best && n) {
        for (Phrase *p = first; p; p = p->in_order) {
            for (const char *w = p->key; w; ) {
                if (!strncmp(w, key, n) && (w[n] == 0 || w[n] == ' ')) {
                    if (!best || p->occurrences > best->occurrences) best = p;
                    break;
                }
                const char *space = strchr(w, ' ');
                w = space ? space + 1 : NULL;
            }
        }
    }
    free(key);
    return best;
}

static Phrase *similar_continuation(Phrase *source) {
    if (source->checked_fallback) return source->fallback;
    source->checked_fallback = 1;
    double best = 0;
    for (Phrase *p = first; p; p = p->in_order) {
        if (p == source || !p->count) continue;
        double score = jaccard(source, p);
        if (score > best) {
            best = score;
            source->fallback = p->links[0].to;
        }
    }
    return source->fallback;
}

static int predict(const char *input, long steps, int continuous) {
    Phrase *p = *input ? find_seed(input) : first;
    if (!p) { puts("Совпадений в тексте нет."); return 1; }
    Phrase *restart = p->next_start ? p->next_start : (last_start ? last_start->next_start : first);
    const struct timespec delay = {0, 600000000};
    int paced = continuous && isatty(STDOUT_FILENO);
    for (;;) {
        if (puts(p->text) == EOF) return 0;
        if (!continuous && !steps) break;
        if (continuous && fflush(stdout) == EOF) return 0;
        if (paced) nanosleep(&delay, NULL);
        if (p->count) {
            size_t choice = continuous ? p->cursor : 0;
            if (continuous) p->cursor = (choice + 1) % p->count;
            p = p->links[choice].to;
        } else {
            Phrase *next = similar_continuation(p);
            if (next) p = next;
            else {
                if (!continuous) break;
                if (putchar('\n') == EOF) return 0;
                p = restart;
                if (restart) restart = restart->next_start;
            }
        }
        if (!continuous) --steps;
    }
    return !ferror(stdout);
}

static void release(void) {
    while (first) {
        Phrase *p = first;
        first = p->in_order;
        free(p->terms.items); free(p->terms.storage);
        free(p->key); free(p->text); free(p->links); free(p);
    }
}

int main(int argc, char **argv) {
    const char *path = "data.txt";
    int arg = 1, force_continuous = 0;
    while (arg < argc && argv[arg][0] == '-') {
        const char *option = argv[arg++];
        if (!strcmp(option, "--")) break;
        if (!strcmp(option, "--data") && arg < argc) path = argv[arg++];
        else if (!strcmp(option, "--continuous")) force_continuous = 1;
        else if (!strcmp(option, "--help")) {
            puts("./phrase_t9 [--data файл.txt] [--continuous] [\"фраза\" [число продолжений]]");
            return 0;
        } else { fputs("Проверьте параметры запуска (--help).\n", stderr); return 2; }
    }
    const char *seed = arg < argc ? argv[arg++] : NULL;
    long steps = 0;
    int continuous = arg == argc;
    if (!continuous) {
        char *end;
        errno = 0;
        steps = strtol(argv[arg++], &end, 10);
        if (force_continuous || arg != argc || errno || *end || steps < 1) {
            fputs("Укажите либо число продолжений, либо непрерывный режим.\n", stderr);
            return 2;
        }
    }
    FILE *file = fopen(path, "rb");
    if (!file) { perror(path); return 1; }
    int ok = train(file, path);
    fclose(file);
    if (ok && seed) ok = predict(seed, steps, continuous);
    else if (ok) {
        char *line = NULL;
        size_t cap = 0;
        puts("Введите фразу или слово. Enter — начать с первой фразы. Ctrl+C — остановить.");
        while (ok) {
            fputs("> ", stdout); fflush(stdout);
            if (getline(&line, &cap, stdin) < 0) break;
            ok = predict(trim(line), steps, continuous);
        }
        if (ferror(stdin)) ok = 0;
        free(line);
    }
    release();
    return ok ? 0 : 1;
}
