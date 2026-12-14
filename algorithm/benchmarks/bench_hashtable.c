/* clock_gettime and CLOCK_MONOTONIC are POSIX, not ISO C17, so they are hidden
 * unless this is defined before the first system header. With -Wpedantic the
 * build fails without it; clice's lint also reports it. This must precede every
 * include, including the standard ones. */
#if defined(__unix__) || defined(__APPLE__)
#define _POSIX_C_SOURCE 200809L
#endif

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>

#include "hash_functions.h"
#include "hash_table.h"

/* Benchmark: measure how the fixed-size table behaves as the load factor
 * grows. Run it with `make bench` (release build, so the timings mean
 * something). Read the numbers together with .classroom/05-performance.md.
 *
 * It inserts N pseudo-random keys, times the inserts and lookups, and prints
 * the load factor and the longest chain. Re-run after adding resizing in the
 * exercises to see the difference.
 */

static double now_seconds(void) {
  struct timespec ts;
  clock_gettime(CLOCK_MONOTONIC, &ts);
  return (double)ts.tv_sec + (double)ts.tv_nsec / 1e9;
}

/* xorshift64*: a tiny deterministic generator so every run uses the same keys
 * and the numbers are comparable between runs. */
static uint64_t rng_state = 0x9e3779b97f4a7c15ULL;
static uint64_t next_random(void) {
  uint64_t x = rng_state;
  x ^= x >> 12;
  x ^= x << 25;
  x ^= x >> 27;
  rng_state = x;
  return x * 0x2545F4914F6CDD1DULL;
}

static void make_key(char *buffer, size_t size, uint64_t value) {
  snprintf(buffer, size, "key-%016llx", (unsigned long long)value);
}

int main(int argc, char **argv) {
  size_t entry_count = 200000;
  size_t bucket_count = 1u << 15; /* 32768 buckets, load factor ~6 */
  hash_table *table;
  char key[32];
  double start;
  size_t i;
  size_t found = 0;

  if (argc > 1) {
    entry_count = (size_t)strtoul(argv[1], NULL, 10);
  }
  if (argc > 2) {
    bucket_count = (size_t)strtoul(argv[2], NULL, 10);
  }

  table = hash_table_create(bucket_count);
  if (table == NULL) {
    fprintf(stderr, "could not create the table\n");
    return 1;
  }

  printf("entries: %zu, buckets: %zu, load factor: %.2f\n", entry_count,
         bucket_count, (double)entry_count / (double)bucket_count);

  start = now_seconds();
  for (i = 0; i < entry_count; i++) {
    make_key(key, sizeof key, next_random());
    if (!hash_table_put(table, key, (long long)i)) {
      fprintf(stderr, "put failed at %zu\n", i);
      return 1;
    }
  }
  {
    double elapsed = now_seconds() - start;
    printf("insert: %.3f s, %.0f ns/op\n", elapsed,
           elapsed * 1e9 / (double)entry_count);
  }

  rng_state = 0x9e3779b97f4a7c15ULL; /* replay the same keys */
  start = now_seconds();
  for (i = 0; i < entry_count; i++) {
    long long value;
    make_key(key, sizeof key, next_random());
    if (hash_table_get(table, key, &value)) {
      found++;
    }
  }
  {
    double elapsed = now_seconds() - start;
    printf("lookup: %.3f s, %.0f ns/op, found %zu\n", elapsed,
           elapsed * 1e9 / (double)entry_count, found);
  }

  printf("longest chain: %zu (worst-case probes per lookup)\n",
         hash_table_longest_chain(table));

  hash_table_destroy(table);
  return 0;
}
