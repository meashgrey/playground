# Makefile for the C algorithm playground.
#
#   make test        build and run every test suite (debug, sanitizers optional)
#   make test-asan   same tests built with AddressSanitizer + UBSan
#   make demo        build and run the interactive hash table demo
#   make bench       build and run the benchmark in release mode
#   make format      clang-format every .c and .h in place
#   make format-check  fail if any file is not formatted
#   make clean       remove build/
#
# Override the compiler with CC=clang or CC=gcc. Debug builds run with the
# sanitizers off by default so you can also run them under gdb and valgrind.

CC ?= cc
CFLAGS_COMMON := -std=c17 -Wall -Wextra -Wpedantic -Wshadow -Wconversion \
                 -Wstrict-prototypes -Wmissing-prototypes -Iinclude -Itests
LDFLAGS_COMMON :=

# -Og keeps the debug build debuggable while giving Nix's gcc an optimizing
# level, so _FORTIFY_SOURCE does not warn.
CFLAGS_DEBUG := $(CFLAGS_COMMON) -g -Og
CFLAGS_RELEASE := $(CFLAGS_COMMON) -O2 -DNDEBUG
CFLAGS_ASAN := $(CFLAGS_COMMON) -g -O1 -fsanitize=address,undefined \
               -fno-omit-frame-pointer

BUILD := build
LIB_SOURCES := $(wildcard src/*.c)
TEST_HARNESS := tests/harness.c

# One test binary per tests/test_*.c. The name is derived from the file, so
# adding tests/test_foo.c automatically creates build/test_foo.
TEST_SOURCES := $(wildcard tests/test_*.c)
TEST_BINS := $(patsubst tests/%.c,$(BUILD)/%,$(TEST_SOURCES))

.PHONY: all test test-asan demo bench compile-commands format format-check clean help

all: test

$(BUILD)/%: tests/%.c $(LIB_SOURCES) $(TEST_HARNESS) | $(BUILD)
	$(CC) $(CFLAGS_DEBUG) $^ -o $@ $(LDFLAGS_COMMON)

# AddressSanitizer build reuses the same object set but different flags, so it
# gets its own directory rather than invalidating the debug binaries.
$(BUILD)/asan/%: tests/%.c $(LIB_SOURCES) $(TEST_HARNESS) | $(BUILD)/asan
	$(CC) $(CFLAGS_ASAN) $^ -o $@ $(LDFLAGS_COMMON)

$(BUILD) $(BUILD)/asan:
	mkdir -p $@

test: $(TEST_BINS)
	@status=0; \
	for bin in $(TEST_BINS); do \
	  echo "== $$bin"; \
	  ./$$bin || status=1; \
	done; \
	exit $$status

test-asan: $(patsubst tests/%.c,$(BUILD)/asan/%,$(TEST_SOURCES))
	@status=0; \
	for bin in $(patsubst tests/%.c,$(BUILD)/asan/%,$(TEST_SOURCES)); do \
	  echo "== $$bin"; \
	  ./$$bin || status=1; \
	done; \
	exit $$status

# clice (and clangd) read compile_commands.json from the project root. bear
# records the exact compiler invocations of a build, so the flags there always
# match what `make` uses. CC=clang keeps the commands in the form clice expects;
# regenerate after changing CFLAGS or adding files.
compile-commands:
	-bear -- make -k clean test demo bench CC=clang
	@echo "✅ compile_commands.json written to $(CURDIR)"

$(BUILD)/demo: demo/main.c $(LIB_SOURCES) | $(BUILD)
	$(CC) $(CFLAGS_DEBUG) $^ -o $@ $(LDFLAGS_COMMON)

demo: $(BUILD)/demo
	./$(BUILD)/demo

$(BUILD)/bench: benchmarks/bench_hashtable.c $(LIB_SOURCES) | $(BUILD)
	$(CC) $(CFLAGS_RELEASE) $^ -o $@ $(LDFLAGS_COMMON)

bench: $(BUILD)/bench
	./$(BUILD)/bench

FORMAT_FILES := $(wildcard src/*.c include/*.h tests/*.c tests/*.h demo/*.c benchmarks/*.c)

format:
	clang-format -i $(FORMAT_FILES)

format-check:
	@status=0; \
	for f in $(FORMAT_FILES); do \
	  clang-format --dry-run --Werror "$$f" || status=1; \
	done; \
	exit $$status

clean:
	rm -rf $(BUILD)

help:
	@echo "make test         build and run all test suites"
	@echo "make test-asan    run tests under AddressSanitizer + UBSan"
	@echo "make demo         interactive hash table demo"
	@echo "make bench        benchmark in release mode"
	@echo "make compile-commands  regenerate compile_commands.json (bear)"
	@echo "make format       clang-format sources in place"
	@echo "make format-check verify formatting without writing"
