CC ?= cc
CFLAGS ?= -std=c11 -O2 -Wall -Wextra -Wpedantic -Iinclude -pthread
LDFLAGS ?= -pthread -lm
all: lnnr lnnr_validate lnnr_queue lnnr_placement_test lnnr_placement_bench lnnr_sensitivity
lnnr: src/lnnr.c src/main.c include/lnnr.h
	$(CC) $(CFLAGS) src/lnnr.c src/main.c -o $@ $(LDFLAGS)
lnnr_validate: src/lnnr.c src/validate.c include/lnnr.h
	$(CC) $(CFLAGS) src/lnnr.c src/validate.c -o $@ $(LDFLAGS)
lnnr_queue: src/lnnr.c src/queue.c include/lnnr.h
	$(CC) $(CFLAGS) src/lnnr.c src/queue.c -o $@ $(LDFLAGS)
lnnr_placement_test: src/lnnr.c src/placement.c src/placement_test.c include/lnnr.h include/lnnr_placement.h
	$(CC) $(CFLAGS) src/lnnr.c src/placement.c src/placement_test.c -o $@ $(LDFLAGS)
lnnr_placement_bench: src/lnnr.c src/placement.c src/placement_bench.c include/lnnr.h include/lnnr_placement.h
	$(CC) $(CFLAGS) src/lnnr.c src/placement.c src/placement_bench.c -o $@ $(LDFLAGS)
test: all
	./lnnr test
	./lnnr_validate
	./lnnr_placement_test
sanitizers:
	$(MAKE) clean
	$(MAKE) CFLAGS='-std=c11 -O1 -g -fsanitize=address,undefined -fno-omit-frame-pointer -Wall -Wextra -Wpedantic -Iinclude -pthread' LDFLAGS='-pthread -lm -fsanitize=address,undefined'
	./lnnr test
	./lnnr_validate
	./lnnr_placement_test
clean:
	rm -f lnnr_fast_test lnnr_fast_bench lnnr_early_test lnnr_early_bench lnnr lnnr_validate lnnr_queue lnnr_placement_test lnnr_placement_bench lnnr_sensitivity
.PHONY: all test sanitizers clean
lnnr_sensitivity: src/lnnr.c src/placement.c src/sensitivity.c include/lnnr.h include/lnnr_placement.h
	$(CC) $(CFLAGS) src/lnnr.c src/placement.c src/sensitivity.c -o $@ $(LDFLAGS)

# Linux-only research prototype; precise FP32 operation order is intentional.
EARLY_CFLAGS = $(CFLAGS) -ffp-contract=off -fno-fast-math -frounding-math
lnnr_early_test: src/early.c src/early_test.c include/lnnr_early.h
	$(CC) $(EARLY_CFLAGS) src/early.c src/early_test.c -o $@ $(LDFLAGS)
lnnr_early_bench: src/early.c src/early_bench.c include/lnnr_early.h
	$(CC) $(EARLY_CFLAGS) src/early.c src/early_bench.c -o $@ $(LDFLAGS)
reverse_test: lnnr_early_test lnnr_early_bench
	./lnnr_early_test
	./lnnr_early_bench 8 2
.PHONY: reverse_test

lnnr_fast_test: src/early.c src/early_fast.c src/fast_test.c include/lnnr_early_fast.h
	$(CC) $(EARLY_CFLAGS) src/early.c src/early_fast.c src/fast_test.c -o $@ $(LDFLAGS)
lnnr_fast_bench: src/early.c src/early_fast.c src/fast_bench.c include/lnnr_early_fast.h
	$(CC) $(EARLY_CFLAGS) src/early.c src/early_fast.c src/fast_bench.c -o $@ $(LDFLAGS)
fast_test: lnnr_fast_test
	./lnnr_fast_test
.PHONY: fast_test
