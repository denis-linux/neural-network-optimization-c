CC ?= cc
CFLAGS ?= -std=c11 -O2 -Wall -Wextra -Wpedantic -Iinclude -pthread
LDFLAGS ?= -pthread -lm
all: lnnr lnnr_validate lnnr_queue
lnnr: src/lnnr.c src/main.c include/lnnr.h
	$(CC) $(CFLAGS) src/lnnr.c src/main.c -o $@ $(LDFLAGS)
lnnr_validate: src/lnnr.c src/validate.c include/lnnr.h
	$(CC) $(CFLAGS) src/lnnr.c src/validate.c -o $@ $(LDFLAGS)
lnnr_queue: src/lnnr.c src/queue.c include/lnnr.h
	$(CC) $(CFLAGS) src/lnnr.c src/queue.c -o $@ $(LDFLAGS)
test: all
	./lnnr test
	./lnnr_validate
sanitizers:
	$(MAKE) clean
	$(MAKE) CFLAGS='-std=c11 -O1 -g -fsanitize=address,undefined -fno-omit-frame-pointer -Wall -Wextra -Wpedantic -Iinclude -pthread' LDFLAGS='-pthread -lm -fsanitize=address,undefined'
	./lnnr test
	./lnnr_validate
clean:
	rm -f lnnr lnnr_validate lnnr_queue
.PHONY: all test sanitizers clean
