#define _POSIX_C_SOURCE 200809L
/* C11 decision kernel. POSIX is used only by the Linux benchmark clock. */
#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

enum { NONE = 0, ONE = 1, MANY = 2 };
enum { FULL = 0, ROW = 1, GROUP = 2, SPARSE = 3, GROUP_SPARSE = 4, MODES = 5 };
typedef struct {
    size_t n, nw;
    unsigned nf;
    uint64_t *features, *postings;
    uint32_t *answers;
    size_t counts[64];
} Index;
typedef struct { int status; uint32_t answer; size_t witness; } Result;
typedef struct { uint64_t required, forbidden; } Query;
typedef struct { uint64_t filters, words, probes, probe_words; } Stats;
typedef struct { unsigned feature, negative; size_t estimate; } Clause;
static volatile uint64_t sink;
static uint64_t rng_state = UINT64_C(0x78e0a614c965b372);
static uint64_t random64(void) {
    uint64_t x = rng_state;
    x ^= x >> 12; x ^= x << 25; x ^= x >> 27;
    rng_state = x;
    return x * UINT64_C(2685821657736338717);
}
/* Defined only for x != 0; no compiler-specific intrinsics. */
static unsigned first_bit(uint64_t x) {
    unsigned r = 0;
    if (!(x & UINT64_C(0xffffffff))) { r += 32; x >>= 32; }
    if (!(x & UINT64_C(0xffff))) { r += 16; x >>= 16; }
    if (!(x & UINT64_C(0xff))) { r += 8; x >>= 8; }
    if (!(x & UINT64_C(0xf))) { r += 4; x >>= 4; }
    if (!(x & UINT64_C(3))) { r += 2; x >>= 2; }
    if (!(x & UINT64_C(1))) ++r;
    return r;
}
static unsigned last_bit(uint64_t x) {
    unsigned r = 0;
    if (x >> 32) { r += 32; x >>= 32; }
    if (x >> 16) { r += 16; x >>= 16; }
    if (x >> 8) { r += 8; x >>= 8; }
    if (x >> 4) { r += 4; x >>= 4; }
    if (x >> 2) { r += 2; x >>= 2; }
    if (x >> 1) ++r;
    return r;
}
static uint64_t low_mask(unsigned n) {
    return n == 64 ? UINT64_MAX : ((UINT64_C(1) << n) - 1);
}
static void destroy(Index *ix) {
    free(ix->features); free(ix->postings); free(ix->answers);
    memset(ix, 0, sizeof(*ix));
}
static int build(Index *ix, size_t n, unsigned nf,
                 const uint64_t *features, const uint32_t *answers) {
    memset(ix, 0, sizeof(*ix));
    if (!nf || nf > 64 || n > SIZE_MAX - 63) return 0;
    ix->n = n; ix->nf = nf; ix->nw = (n + 63) / 64;
    if (ix->nw > SIZE_MAX / nf / sizeof(uint64_t) ||
        n > SIZE_MAX / sizeof(uint64_t)) return 0;
    ix->features = calloc(n ? n : 1, sizeof(uint64_t));
    ix->answers = calloc(n ? n : 1, sizeof(uint32_t));
    ix->postings = calloc(ix->nw ? ix->nw * nf : 1, sizeof(uint64_t));
    if (!ix->features || !ix->answers || !ix->postings) { destroy(ix); return 0; }
    for (size_t i = 0; i < n; ++i) {
        if ((features[i] & ~low_mask(nf)) || (i && answers[i] < answers[i-1])) {
            destroy(ix); return 0;
        }
        ix->features[i] = features[i]; ix->answers[i] = answers[i];
        uint64_t bits = features[i];
        while (bits) {
            unsigned f = first_bit(bits); bits &= bits - 1;
            ix->postings[f * ix->nw + i / 64] |= UINT64_C(1) << (i % 64);
            ++ix->counts[f];
        }
    }
    return 1;
}
static int matches(uint64_t features, Query q) {
    return (features & q.required) == q.required && !(features & q.forbidden);
}
static Result result(int status, uint32_t answer, size_t witness) {
    Result r = { status, answer, witness }; return r;
}
static Result reference(const Index *ix, Query q) {
    Result r = result(NONE, 0, 0);
    for (size_t i = 0; i < ix->n; ++i) if (matches(ix->features[i], q)) {
        if (r.status == NONE) r = result(ONE, ix->answers[i], i);
        else if (r.answer != ix->answers[i]) return result(MANY, 0, i);
    }
    return r;
}
/* Stronger baseline: after the rarest posting, validate candidate rows locally;
   ambiguity is already proven when two different full-valid answers are found.
   GROUP_SPARSE additionally uses a homogeneous answer interval as a certificate. */
static Result recheck(const Index *ix, const uint64_t *scratch, Query q,
                      size_t first, size_t last, int homogeneous, Stats *st) {
    Result r = result(NONE, 0, 0);
    for (size_t w = first / 64; w <= last / 64; ++w) {
        uint64_t b = scratch[w]; if (st) ++st->probe_words;
        while (b) {
            size_t row = w * 64 + first_bit(b); b &= b - 1;
            if (st) ++st->probes;
            if (matches(ix->features[row], q)) {
                if (homogeneous) return result(ONE, ix->answers[row], row);
                if (r.status == NONE) r = result(ONE, ix->answers[row], row);
                else if (r.answer != ix->answers[row]) return result(MANY, 0, row);
            }
        }
    }
    return r;
}
/* Every mode shares the index, predicate order and bitmap loop.
   FULL: all predicates; ROW: a single remaining row + full validation;
   GROUP: one remaining answer group + up to four full witness probes. */
static Result search(const Index *ix, uint64_t *scratch, Query q,
                     int mode, Stats *st) {
    if (st) memset(st, 0, sizeof(*st));
    if (!ix->n || (q.required & q.forbidden) ||
        (q.required & ~low_mask(ix->nf))) return result(NONE, 0, 0);
    Clause cs[64]; unsigned nc = 0;
    for (unsigned f = 0; f < ix->nf; ++f) {
        uint64_t bit = UINT64_C(1) << f;
        if ((q.required | q.forbidden) & bit) {
            Clause c = { f, (unsigned)!!(q.forbidden & bit),
                q.forbidden & bit ? ix->n - ix->counts[f] : ix->counts[f] };
            unsigned j = nc++;
            while (j && cs[j-1].estimate > c.estimate) { cs[j] = cs[j-1]; --j; }
            cs[j] = c;
        }
    }
    size_t first = 0, last = ix->n - 1;
    for (unsigned ci = 0; ci < nc; ++ci) {
        size_t fw = ix->nw, lw = 0; uint64_t fb = 0, lb = 0;
        const uint64_t *p = ix->postings + cs[ci].feature * ix->nw;
        for (size_t w = 0; w < ix->nw; ++w) {
            uint64_t b = cs[ci].negative ? ~p[w] : p[w];
            if (ci) b &= scratch[w];
            if (w == ix->nw - 1 && ix->n % 64) b &= low_mask((unsigned)(ix->n % 64));
            scratch[w] = b;
            if (b) { if (fw == ix->nw) { fw = w; fb = b; } lw = w; lb = b; }
        }
        if (st) { ++st->filters; st->words += ix->nw; }
        if (fw == ix->nw) return result(NONE, 0, 0);
        first = fw * 64 + first_bit(fb); last = lw * 64 + last_bit(lb);
        if (mode == SPARSE || mode == GROUP_SPARSE) {
            int homogeneous = mode == GROUP_SPARSE && ix->answers[first] == ix->answers[last];
            return recheck(ix, scratch, q, first, last, homogeneous, st);
        }
        if (ci + 1 == nc) break;
        if (mode == ROW && first == last) {
            if (st) ++st->probes;
            return matches(ix->features[first], q) ? result(ONE, ix->answers[first], first) : result(NONE, 0, 0);
        }
        if (mode == GROUP && ix->answers[first] == ix->answers[last]) {
            unsigned probes = 0;
            for (size_t w = fw; w <= lw && probes < 4; ++w) {
                uint64_t b = scratch[w]; if (st) ++st->probe_words;
                while (b && probes < 4) {
                    size_t row = w * 64 + first_bit(b); b &= b - 1;
                    ++probes; if (st) ++st->probes;
                    if (matches(ix->features[row], q)) return result(ONE, ix->answers[row], row);
                }
            }
            if (probes < 4) return result(NONE, 0, 0);
        }
    }
    if (ix->answers[first] == ix->answers[last]) return result(ONE, ix->answers[first], first);
    return result(MANY, 0, first);
}
#define CHECK(x) do { if (!(x)) { fprintf(stderr, "FAIL line %d: %s\n", __LINE__, #x); exit(1); } } while (0)
static void compare_query(const Index *ix, uint64_t *scratch, Query q) {
    Result expected = reference(ix, q);
    for (int mode = FULL; mode < MODES; ++mode) {
        Stats st; Result got = search(ix, scratch, q, mode, &st);
        CHECK(got.status == expected.status);
        if (got.status == ONE) {
            CHECK(got.answer == expected.answer); CHECK(got.witness < ix->n);
            CHECK(matches(ix->features[got.witness], q));
        }
    }
}
static void tests(void) {
    const uint64_t masks[] = {1, 1, 3, 3, 3, 3, 3, 1};
    const uint32_t groups[] = {0, 0, 0, 0, 0, 1, 1, 2};
    Index ix; CHECK(build(&ix, 8, 2, masks, groups));
    uint64_t scratch[4];
    for (uint64_t r = 0; r < 4; ++r) for (uint64_t f = 0; f < 4; ++f)
        compare_query(&ix, scratch, (Query){r, f});
    destroy(&ix);
    /* A homogeneous partial candidate set is NOT proof of existence. */
    const uint64_t no_witness[] = {1, 1, 2};
    const uint32_t no_witness_groups[] = {0, 0, 1};
    CHECK(build(&ix, 3, 2, no_witness, no_witness_groups));
    compare_query(&ix, scratch, (Query){3, 0});
    CHECK(search(&ix, scratch, (Query){3, 0}, GROUP, NULL).status == NONE);
    destroy(&ix);
    /* Same numeric text with different units/entities must use distinct keys. */
    const uint64_t same_value[] = {1, 1};
    const uint32_t typed_groups[] = {0, 1};
    CHECK(build(&ix, 2, 1, same_value, typed_groups));
    CHECK(search(&ix, scratch, (Query){1, 0}, GROUP, NULL).status == MANY);
    destroy(&ix);
    const uint64_t late[8] = {1,1,1,1,1,1,1,3};
    const uint32_t one_group[8] = {0,0,0,0,0,0,0,0};
    CHECK(build(&ix, 8, 2, late, one_group));
    compare_query(&ix, scratch, (Query){3, 0}); destroy(&ix);
    const uint32_t unsorted[] = {1,0};
    CHECK(!build(&ix, 2, 1, same_value, unsorted));
    uint64_t queries = 0;
    for (unsigned dataset = 0; dataset < 250; ++dataset) {
        size_t n = (size_t)(random64() % 257); unsigned nf = 1 + (unsigned)(random64() % 64);
        uint64_t *fm = calloc(n ? n : 1, sizeof(*fm));
        uint32_t *am = calloc(n ? n : 1, sizeof(*am)); CHECK(fm && am);
        uint32_t a = 0;
        for (size_t i = 0; i < n; ++i) {
            fm[i] = random64() & low_mask(nf); if ((random64() & 3) == 0) ++a; am[i] = a;
        }
        CHECK(build(&ix, n, nf, fm, am));
        uint64_t *work = calloc(ix.nw ? ix.nw : 1, sizeof(*work)); CHECK(work);
        for (unsigned qi = 0; qi < 200; ++qi) {
            uint64_t r = 0, f = 0;
            unsigned clauses = (unsigned)(random64() % 12);
            for (unsigned j = 0; j < clauses; ++j) {
                uint64_t bit = UINT64_C(1) << (random64() % nf);
                if (random64() & 1) r |= bit; else f |= bit;
            }
            if (qi == 0) r |= UINT64_C(1) << 63;
            compare_query(&ix, work, (Query){r,f}); ++queries;
        }
        free(work); destroy(&ix); free(fm); free(am);
    }
    printf("PASS: %" PRIu64 " random queries, 5 modes; boundary and negative fixtures\n", queries);
}
static uint64_t now_ns(void) {
    struct timespec ts; CHECK(clock_gettime(CLOCK_MONOTONIC, &ts) == 0);
    return (uint64_t)ts.tv_sec * UINT64_C(1000000000) + (uint64_t)ts.tv_nsec;
}
static const char *mode_names[] = {"full", "row_shortcut", "answer_group", "sparse_recheck", "group_sparse"};
static const char *case_names[] = {"duplicate_support", "unique_answers", "conflicting_answers", "no_answer", "late_witness", "small_duplicate_support"};
static void benchmark(void) {
    puts("case,n,features,mode,round,position,calls,total_ns,ns_per_query,filters_per_query,words_per_query,probes_per_query,probe_words_per_query,index_and_scratch_bytes,build_ns,checksum");
    for (unsigned c = 0; c < 6; ++c) {
        size_t n = c == 5 ? 1024 : 65536; unsigned nf = 16;
        size_t group_size = c == 5 ? 64 : 1024;
        uint64_t *fm = calloc(n, sizeof(*fm)); uint32_t *am = calloc(n, sizeof(*am)); CHECK(fm && am);
        for (size_t i = 0; i < n; ++i) {
            am[i] = c == 1 ? (uint32_t)i : (uint32_t)(i / group_size);
            for (unsigned f = 1; f <= 14; ++f) if (random64() % 4) fm[i] |= UINT64_C(1) << f;
            if (i < group_size || (c == 2 && i < group_size * 2)) fm[i] |= 1;
            if (c == 3) { if (i < group_size) fm[i] &= ~UINT64_C(2); else fm[i] |= 2; }
        }
        if (c != 3) { fm[0] = UINT64_C(0x7fff); if (c == 2) fm[group_size] = UINT64_C(0x7fff); }
        if (c == 4) { for (size_t i = 0; i < 8; ++i) fm[i] = 1; fm[8] = UINT64_C(0x7fff); }
        Index ix; uint64_t before = now_ns(); CHECK(build(&ix, n, nf, fm, am)); uint64_t build_ns = now_ns() - before;
        free(fm); free(am);
        uint64_t *scratch = calloc(ix.nw, sizeof(*scratch)); CHECK(scratch);
        Query qs[128];
        for (unsigned j = 0; j < 128; ++j) {
            uint64_t required = 1;
            unsigned start = c == 3 ? 2 : 1;
            if (c == 3) required |= 2;
            for (unsigned f = start; f <= 14; ++f)
                if (f != start + j % (15-start) && f != start + (j/7 + 3) % (15-start)) required |= UINT64_C(1) << f;
            qs[j] = (Query){required, 0}; compare_query(&ix, scratch, qs[j]);
        }
        Stats totals[MODES] = {{0,0,0,0}};
        for (int m = 0; m < MODES; ++m) for (unsigned j = 0; j < 128; ++j) {
            Stats s; Result r = search(&ix, scratch, qs[j], m, &s); sink += (unsigned)r.status + r.answer;
            totals[m].filters += s.filters; totals[m].words += s.words;
            totals[m].probes += s.probes; totals[m].probe_words += s.probe_words;
        }
        const int orders[2][10] = {{0,1,2,3,4,4,3,2,1,0},{4,3,2,1,0,0,1,2,3,4}};
        for (unsigned round = 0; round < 3; ++round) for (unsigned pos = 0; pos < 10; ++pos) {
            int m = orders[round % 2][pos]; uint64_t sum = 0; const unsigned repeat = 8;
            before = now_ns();
            for (unsigned rep = 0; rep < repeat; ++rep) for (unsigned j = 0; j < 128; ++j) {
                Result r = search(&ix, scratch, qs[j], m, NULL); sum += (unsigned)r.status + r.answer;
            }
            uint64_t elapsed = now_ns() - before; sink += sum;
            size_t bytes = sizeof(ix) + n * (sizeof(uint64_t)+sizeof(uint32_t)) + (nf+1) * ix.nw * sizeof(uint64_t);
            printf("%s,%zu,%u,%s,%u,%u,%u,%" PRIu64 ",%.3f,%.5f,%.5f,%.5f,%.5f,%zu,%" PRIu64 ",%" PRIu64 "\n",
                case_names[c],n,nf,mode_names[m],round,pos,128*repeat,elapsed,(double)elapsed/(128*repeat),
                (double)totals[m].filters/128,(double)totals[m].words/128,
                (double)totals[m].probes/128,(double)totals[m].probe_words/128,bytes,build_ns,sum);
        }
        free(scratch); destroy(&ix);
    }
}
int main(int argc, char **argv) {
    if (argc == 1 || (argc == 2 && !strcmp(argv[1], "--test"))) tests();
    else if (argc == 2 && !strcmp(argv[1], "--bench")) benchmark();
    else { fprintf(stderr, "usage: %s [--test|--bench]\n", argv[0]); return 2; }
    return 0;
}
