#include "hash_table.h"
#include <hash_functions.h>

/* TODO: implement the separate chaining hash table declared in
 * include/hash_table.h. The stubs below return "not available" so that this
 * file compiles and links; tests/test_hash_table.c stops immediately when
 * hash_table_create returns NULL.
 *
 * Suggested order, each step matching a group in tests/test_hash_table.c:
 *
 *   1. struct hash_table and struct hash_entry, plus create/destroy.
 *   2. put and get, ignoring collisions first, then handling them.
 *   3. remove.
 *   4. longest_chain and foreach.
 *
 * Read .classroom/03-separate-chaining.md and .classroom/04-collisions.md
 * before writing code. The struct layout is yours to choose; the tests only
 * use the functions declared in the header.
 */

hash_table *hash_table_create(size_t initial_buckets) {
  (void)initial_buckets;
  return NULL;
}

void hash_table_destroy(hash_table *table) {
  (void)table;
}

bool hash_table_put(hash_table *table, const char *key, long long value) {
  (void)table;
  (void)key;
  (void)value;
  return false;
}

bool hash_table_get(const hash_table *table, const char *key,
                    long long *value) {
  (void)table;
  (void)key;
  (void)value;
  return false;
}

bool hash_table_remove(hash_table *table, const char *key) {
  (void)table;
  (void)key;
  return false;
}

size_t hash_table_size(const hash_table *table) {
  (void)table;
  return 0;
}

size_t hash_table_bucket_count(const hash_table *table) {
  (void)table;
  return 0;
}

size_t hash_table_longest_chain(const hash_table *table) {
  (void)table;
  return 0;
}

void hash_table_foreach(const hash_table *table, hash_table_visit visit,
                        void *context) {
  (void)table;
  (void)visit;
  (void)context;
}