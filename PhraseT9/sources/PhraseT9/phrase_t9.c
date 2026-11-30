#include <ctype.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

enum { MAX_PHRASES = 1024, MAX_STEPS = 32768, WIDTH = 512, TOP = 3 };
typedef struct { char display[WIDTH], key[WIDTH]; } Phrase;
typedef struct { int first, last, next; } Step;
static Phrase phrases[MAX_PHRASES];
static Step steps[MAX_STEPS];
static int phrase_count, step_count;

/* Case folding for Russian UTF-8 and ASCII. Ignore common sentence punctuation. */
static void normalize(const char *text, char *out) {
    const unsigned char *p = (const unsigned char *)text;
    size_t n = 0;
    int space = 0;
    while (*p) {
        unsigned a = *p++;
        if (a < 128 && (isspace((int)a) || strchr(".,!?:;", (int)a))) {
            space = n > 0;
            continue;
        }
        if (space) out[n++] = ' ';
        space = 0;
        if (a == 0xd0 && *p >= 0x90 && *p <= 0xaf) {
            unsigned b = *p++;
            out[n++] = (char)(b < 0xa0 ? 0xd0 : 0xd1);
            out[n++] = (char)(b < 0xa0 ? b + 32 : b - 32);
        } else if (a == 0xd0 && *p == 0x81) {
            ++p;
            out[n++] = (char)0xd1;
            out[n++] = (char)0x91;
        } else out[n++] = (char)(a < 128 ? tolower((int)a) : (int)a);
    }
    out[n] = 0;
}

static char *trim(char *s) {
    while (*s && isspace((unsigned char)*s)) ++s;
    size_t n = strlen(s);
    while (n && isspace((unsigned char)s[n-1])) s[--n] = 0;
    return s;
}

static int lookup(const char *key) {
    for (int i = 0; i < phrase_count; ++i)
        if (!strcmp(key, phrases[i].key)) return i;
    return -1;
}

/* Each row is a separate observed sequence, with | between phrases. */
static int train(FILE *file) {
    char line[8192];
    unsigned row = 0;
    while (fgets(line, sizeof line, file)) {
        ++row;
        if (!strchr(line, '\n') && !feof(file)) goto invalid;
        char *field = trim(line);
        if (!*field || *field == '#') continue;
        int first = -1, last = -1;
        for (;;) {
            char *sep = strchr(field, '|');
            if (sep) *sep = 0;
            char *display = trim(field), key[WIDTH];
            if (strlen(display) >= WIDTH || step_count == MAX_STEPS) goto invalid;
            normalize(display, key);
            if (!*key) goto invalid;
            int id = lookup(key);
            if (id < 0) {
                if (phrase_count == MAX_PHRASES) goto invalid;
                id = phrase_count++;
                strcpy(phrases[id].display, display);
                strcpy(phrases[id].key, key);
            }
            steps[step_count++] = (Step){first, last, id};
            first = last;
            last = id;
            if (!sep) break;
            field = sep + 1;
        }
    }
    if (!ferror(file) && step_count) return 1;
invalid:
    fprintf(stderr, "Ошибка чтения, формата или размера базы (строка %u).\n", row);
    return 0;
}

static int predict(int first, int last, const char *prefix, int best[TOP]) {
    int counts[MAX_PHRASES] = {0};
    /* Prefer two known phrases, then one. Global fallback only for a prefix. */
    for (int depth = 2; depth >= 0; --depth) {
        if (!depth && !*prefix) break;
        int found = 0;
        for (int i = 0; i < step_count; ++i) {
            Step s = steps[i];
            if (depth >= 1 && s.last != last) continue;
            if (depth == 2 && s.first != first) continue;
            if (strncmp(phrases[s.next].key, prefix, strlen(prefix))) continue;
            ++counts[s.next];
            found = 1;
        }
        if (found) break;
    }
    int n = 0;
    while (n < TOP) {
        int winner = -1;
        for (int i = 0; i < phrase_count; ++i)
            if (counts[i] && (winner < 0 || counts[i] > counts[winner])) winner = i;
        if (winner < 0) break;
        best[n++] = winner;
        counts[winner] = 0;
    }
    return n;
}

int main(int argc, char **argv) {
    if (argc > 2) { fprintf(stderr, "phrase_t9 [phrases.txt]\n"); return 2; }
    FILE *file = fopen(argc == 2 ? argv[1] : "phrases.txt", "r");
    if (!file) { perror("База"); return 1; }
    int ok = train(file);
    fclose(file);
    if (!ok) return 1;
    puts("Введите фразу, 1–3 для выбора, /первые буквы для фильтра, /new для начала, /q для выхода.");
    int first = -1, last = -1;
    char line[WIDTH], prefix[WIDTH] = "";
    for (;;) {
        int best[TOP], n = predict(first, last, prefix, best);
        for (int i = 0; i < n; ++i) printf("%d. %s\n", i+1, phrases[best[i]].display);
        if (!n) puts("Нет подсказок.");
        fputs("> ", stdout);
        fflush(stdout);
        if (!fgets(line, sizeof line, stdin)) break;
        if (!strchr(line, '\n') && !feof(stdin)) {
            int ch;
            while ((ch = getchar()) != EOF && ch != '\n') {}
            puts("Слишком длинный ввод.");
            continue;
        }
        char *s = trim(line);
        if (!strcmp(s, "/q")) break;
        if (!strcmp(s, "/new")) { first = last = -1; prefix[0] = 0; continue; }
        if (*s == '/') { normalize(s + 1, prefix); continue; }
        if (!*s) continue;
        int id;
        if (!s[1] && *s >= '1' && *s <= '3') {
            int k = *s - '1';
            if (k >= n) { puts("Такого варианта нет."); continue; }
            id = best[k];
            printf("Выбрано: %s\n", phrases[id].display);
        } else {
            char key[WIDTH];
            normalize(s, key);
            id = lookup(key);
            if (id < 0) id = -2; /* distinct from start of sequence */
        }
        first = last;
        last = id;
        prefix[0] = 0;
    }
    return ferror(stdin) ? 1 : 0;
}
