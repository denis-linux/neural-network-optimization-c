CC ?= cc
CFLAGS ?= -std=c11 -O2 -Wall -Wextra -Wpedantic -Werror
all: mini_ai
mini_ai: src/main.c
	$(CC) $(CFLAGS) $< -o $@
test: mini_ai
	python3 tests/test.py
san: src/main.c
	$(CC) -std=c11 -O1 -g -Wall -Wextra -fsanitize=address,undefined -fno-omit-frame-pointer $< -o mini_ai_san
clean:
	rm -f mini_ai mini_ai_san
.PHONY: all test san clean
