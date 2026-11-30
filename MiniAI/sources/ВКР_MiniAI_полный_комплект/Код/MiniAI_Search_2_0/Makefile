CC ?= cc
CFLAGS ?= -O2 -std=c11 -Wall -Wextra -Wpedantic -Werror
LDLIBS ?= -lm
.PHONY: all test clean sanitizers benchmark
all: mini_search
mini_search: src/mini_search.c
	$(CC) $(CFLAGS) $< -o $@ $(LDLIBS)
test: mini_search
	python3 tests/test_search.py
	python3 tests/test_answer_stop.py
benchmark: mini_search
	python3 tests/benchmark_engines.py
sanitizers:
	$(CC) -O1 -g -std=c11 -Wall -Wextra -fsanitize=address,undefined -fno-omit-frame-pointer src/mini_search.c -o mini_search_san -lm
	ASAN_OPTIONS=detect_leaks=0 python3 tests/test_search.py ./mini_search_san
	ASAN_OPTIONS=detect_leaks=0 python3 tests/test_answer_stop.py ./mini_search_san
clean:
	rm -f mini_search mini_search_san
