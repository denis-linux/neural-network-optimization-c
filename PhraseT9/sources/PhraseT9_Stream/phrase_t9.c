#define _POSIX_C_SOURCE 200809L
#include <errno.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

enum { BUCKETS = 4096, DEFAULT_STEPS = 10 };

typedef struct {
    char *data;
    size_t len, cap;
} Buffer;

typedef struct Word Word;
typedef struct Edge {
    Word *target;
    size_t count;
    struct Edge *next;
} Edge;

struct Word {
    char *text;
    Edge *edges;
    Word *best;
    Word *next_start;
    Word *next;
};

static Word *table[BUCKETS];
static Word *last_start;

static void *allocate(void *old, size_t bytes) {
    void *p = realloc(old, bytes);
    if (!p) { fputs("Недостаточно памяти.\n", stderr); exit(1); }
    return p;
}

static void append(Buffer *b, unsigned byte) {
    if (b->cap - b->len < 2) {
        if (b->cap > SIZE_MAX / 2) { fputs("Слишком длинная строка.\n", stderr); exit(1); }
        b->cap = b->cap ? b->cap * 2 : 64;
        b->data = allocate(b->data, b->cap);
    }
    b->data[b->len++] = (char)byte;
    b->data[b->len] = 0;
}

static int read_line(FILE *f, Buffer *line) {
    int c;
    line->len = 0;
    if (line->data) line->data[0] = 0;
    while ((c = fgetc(f)) != EOF && c != '\n')
        append(line, (unsigned)c);
    return c != EOF || line->len != 0;
}

/* ASCII and UTF-8. Unsupported characters separate words. */
static unsigned codepoint(const unsigned char **cursor) {
    const unsigned char *p = *cursor;
    unsigned c = *p++;
    *cursor = p;
    if (c < 128) return c;
    if (c < 0xc2 || c > 0xf4) return 0xfffd;
    int n = c < 0xe0 ? 1 : c < 0xf0 ? 2 : 3;
    c &= (1u << (6 - n)) - 1;
    for (int i = 0; i < n; ++i) {
        if ((*p & 0xc0) != 0x80) return 0xfffd;
        c = (c << 6) | (*p++ & 63);
    }
    *cursor = p;
    return c;
}

static int next_word(const unsigned char **p, Buffer *word, int *boundary) {
    word->len = 0;
    *boundary = 0;
    while (**p) {
        const unsigned char *start = *p;
        unsigned c = codepoint(p);
        if (c >= 'A' && c <= 'Z') c += 'a' - 'A';
        if (c >= 0x410 && c <= 0x42f) c += 32;
        if (c == 0x401) c = 0x451;
        if ((c >= 'a' && c <= 'z') || (c >= '0' && c <= '9')) {
            append(word, c);
        } else if ((c >= 0x430 && c <= 0x44f) || c == 0x451) {
            append(word, 0xc0 | (c >> 6));
            append(word, 0x80 | (c & 63));
        } else if (word->len) {
            *p = start;
            break;
        } else if (c == '.' || c == '?' || c == '!' || c == 0x2026 || c == '\r') {
            *boundary = 1;
        }
    }
    return word->len != 0;
}

static Word *lookup(const char *text, int create) {
    uint32_t hash = 2166136261u;
    for (const unsigned char *p = (const unsigned char *)text; *p; ++p)
        hash = (hash ^ *p) * 16777619u;
    Word **slot = &table[hash % BUCKETS];
    while (*slot && strcmp((*slot)->text, text)) slot = &(*slot)->next;
    if (!*slot && create) {
        Word *w = allocate(NULL, sizeof *w);
        *w = (Word){0};
        w->text = allocate(NULL, strlen(text) + 1);
        strcpy(w->text, text);
        *slot = w;
    }
    return *slot;
}

static void observe(Word *from, Word *to) {
    Edge **slot = &from->edges;
    while (*slot && (*slot)->target != to) slot = &(*slot)->next;
    if (!*slot) {
        *slot = allocate(NULL, sizeof **slot);
        **slot = (Edge){ .target = to };
    }
    ++(*slot)->count;
}

/* Circular list of distinct sentence starters in first-occurrence order. */
static void remember_start(Word *word) {
    if (word->next_start) return;
    if (last_start) {
        word->next_start = last_start->next_start;
        last_start->next_start = word;
    } else {
        word->next_start = word;
    }
    last_start = word;
}

static int train(FILE *file) {
    Buffer line = {0}, token = {0};
    int have_words = 0;
    while (read_line(file, &line)) {
        Word *previous = NULL;
        const unsigned char *p = (const unsigned char *)(line.len ? line.data : "");
        int boundary;
        while (next_word(&p, &token, &boundary)) {
            Word *current = lookup(token.data, 1);
            if (previous && !boundary) observe(previous, current);
            else remember_start(current);
            previous = current;
            have_words = 1;
        }
    }
    free(line.data);
    free(token.data);
    if (ferror(file)) { perror("data.txt"); return 0; }
    if (!have_words) { fputs("В data.txt нет слов.\n", stderr); return 0; }
    for (int i = 0; i < BUCKETS; ++i)
        for (Word *w = table[i]; w; w = w->next) {
            size_t maximum = 0;
            for (Edge *e = w->edges; e; e = e->next)
                if (e->count > maximum) {
                    maximum = e->count;
                    w->best = e->target;
                }
        }
    return 1;
}

static int predict(const char *input, long steps, int continuous) {
    const unsigned char *p = (const unsigned char *)input;
    Buffer token = {0};
    int boundary;
    if (!next_word(&p, &token, &boundary)) {
        puts("Введите одно слово.");
        return 0;
    }
    Word *current = lookup(token.data, 0);
    int extra = next_word(&p, &token, &boundary);
    free(token.data);
    if (extra) { puts("Введите одно слово."); return 0; }
    if (!current) { puts("Такого слова нет в data.txt."); return 1; }
    Word *restart = current->next_start ? current->next_start : last_start->next_start;
    int paced = continuous && isatty(STDOUT_FILENO);
    const struct timespec delay = {0, 160000000};
    fputs(current->text, stdout);
    while (continuous || steps > 0) {
        if (!current->best && !continuous) break;
        if (continuous && fflush(stdout) == EOF) return 0;
        if (paced) nanosleep(&delay, NULL);
        if (current->best) {
            current = current->best;
            printf(" → %s", current->text);
        } else {
            current = restart;
            restart = restart->next_start;
            printf(".\n%s", current->text);
        }
        if (!continuous) --steps;
    }
    putchar('\n');
    if (!current->best) puts("В базе нет продолжения.");
    return 1;
}

static void release(void) {
    for (int i = 0; i < BUCKETS; ++i) {
        Word *w = table[i];
        while (w) {
            Word *next = w->next;
            Edge *e = w->edges;
            while (e) { Edge *after = e->next; free(e); e = after; }
            free(w->text);
            free(w);
            w = next;
        }
    }
}

int main(int argc, char **argv) {
    int continuous = argc >= 2 && !strcmp(argv[1], "--continuous");
    if (argc > 3 || (argc == 2 && !strcmp(argv[1], "--help"))) {
        puts("Запуск: ./phrase_t9 [слово [число следующих слов]]\n        ./phrase_t9 --continuous [слово]");
        return argc > 3 ? 2 : 0;
    }
    long steps = DEFAULT_STEPS;
    if (argc == 3 && !continuous) {
        char *end;
        errno = 0;
        steps = strtol(argv[2], &end, 10);
        if (errno || *end || steps < 1) {
            fputs("Укажите положительное целое число в диапазоне long.\n", stderr);
            return 2;
        }
    }
    FILE *f = fopen("data.txt", "rb");
    if (!f) { perror("data.txt"); return 1; }
    int ok = train(f);
    fclose(f);
    int status = ok ? 0 : 1;
    const char *seed = argc > 1 + continuous ? argv[1 + continuous] : NULL;
    if (ok && seed) status = predict(seed, steps, continuous) ? 0 : 2;
    if (ok && !seed) {
        Buffer line = {0};
        puts("Введите начальное слово. Пустая строка завершает программу.");
        for (;;) {
            fputs("> ", stdout);
            fflush(stdout);
            if (!read_line(stdin, &line) || !line.len || !strcmp(line.data, "\r")) break;
            predict(line.data, steps, continuous);
        }
        if (ferror(stdin)) status = 1;
        free(line.data);
    }
    release();
    return status;
}
