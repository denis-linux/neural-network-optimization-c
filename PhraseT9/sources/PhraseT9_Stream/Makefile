CFLAGS = -O2 -std=c11 -Wall -Wextra -Wpedantic
phrase_t9: phrase_t9.c
	$(CC) $(CFLAGS) -o $@ $<
test: phrase_t9
	sh test.sh
.PHONY: test
