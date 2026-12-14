#ifndef ALGORITHM_HASH_TABLE_H
#define ALGORITHM_HASH_TABLE_H

/* Separate chaining hash table: string keys, 64-bit signed values.
 *
 * The table keeps its own copy of each key, so callers may free their buffers
 * after a put. Buckets hold singly linked lists; a collision is another node.
 *
 * Expected cost with n entries in m buckets (load factor alpha = n / m):
 *
 *   put / get / remove    O(1 + alpha)
 *   foreach               O(m + n)
 *
 * Worst case is O(n) when every key lands in one bucket, which is what the
 * textbook's collision discussion is about. Dynamic resizing is deliberately
 * out of scope for this first table; measure `longest_chain` at a fixed size
 * to see the effect of the load factor before adding growth.
 *
 * Implement all of this in src/hash_table.c. tests/suite_hash_table.c drives
 * it, including a leak check under `make test-asan`.
 */

#include <stdbool.h>
#include <stddef.h>

typedef struct hash_table hash_table;

/* Allocate a table with `initial_buckets` buckets, all empty.
 * Return NULL if initial_buckets is 0 or an allocation fails. */
hash_table *hash_table_create(size_t initial_buckets);

/* Release the table, every entry and every copied key.
 * Passing NULL does nothing, matching free(). */
void hash_table_destroy(hash_table *table);

/* Insert `key` with `value`, or overwrite the value if the key is present.
 * Return false only when allocating a new entry fails. */
bool hash_table_put(hash_table *table, const char *key, long long value);

/* Look up `key`. On success return true and write the value through `value`
 * when it is non-NULL; otherwise return false and leave `*value` untouched. */
bool hash_table_get(const hash_table *table, const char *key, long long *value);

/* Remove `key`. Return true if an entry was removed, false if it was absent. */
bool hash_table_remove(hash_table *table, const char *key);

/* Number of stored entries and number of buckets. */
size_t hash_table_size(const hash_table *table);
size_t hash_table_bucket_count(const hash_table *table);

/* Longest bucket chain. This is the worst-case number of key comparisons a
 * lookup may need, so it makes the load factor concrete. */
size_t hash_table_longest_chain(const hash_table *table);

/* Visit every entry once. `visit` must not modify the table. `context` is
 * forwarded unchanged, which lets the caller accumulate results. */
typedef void (*hash_table_visit)(const char *key, long long value,
                                 void *context);
void hash_table_foreach(const hash_table *table, hash_table_visit visit,
                        void *context);

#endif /* ALGORITHM_HASH_TABLE_H */
