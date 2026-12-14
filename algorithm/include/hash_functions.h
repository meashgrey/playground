#ifndef ALGORITHM_HASH_FUNCTIONS_H
#define ALGORITHM_HASH_FUNCTIONS_H

/* Hash functions: turn a byte string (or an integer) into a 64-bit value that
 * looks random. A hash table then reduces that value modulo the bucket count.
 *
 * This header is the contract. You implement every function declared here in
 * src/hash_functions.c. The tests in tests/suite_hash_functions.c pin down the
 * exact values for a few inputs, so read the textbook chapter before writing
 * code: the constants matter.
 */

#include <stddef.h>
#include <stdint.h>

/* FNV-1a over `length` bytes at `data`.
 *
 * One pass, one multiply and one XOR per byte. The 64-bit offset basis and
 * prime are fixed by the FNV specification; do not change them or the
 * known-answer tests will fail.
 */
uint64_t hash_fnv1a(const void *data, size_t length);

/* djb2 over `length` bytes at `data`: the classic x * 33 + byte recurrence.
 * Write the multiply as shifts and an add so the compiler emits cheap code.
 */
uint64_t hash_djb2(const void *data, size_t length);

/* sdbm over `length` bytes at `data`: x * 65599 + byte. The large multiplier
 * pushes entropy from short keys into the high bits.
 */
uint64_t hash_sdbm(const void *data, size_t length);

/* splitmix64 finalizer for a single 64-bit integer.
 *
 * Each step is a bijection, so equal inputs stay distinct; the goal is to
 * spread structured keys (0, 1, 2, ...) across the whole 64-bit range.
 */
uint64_t hash_mix64(uint64_t value);

/* Hash a NUL-terminated string and reduce it to [0, bucket_count).
 *
 * `bucket_count` is never zero at a call site, but returning 0 for it keeps
 * the function total instead of trapping. `hash` lets the caller choose the
 * algorithm, which the tests use to compare distributions.
 */
size_t hash_string_to_bucket(const char *text, size_t bucket_count,
                             uint64_t (*hash)(const void *, size_t));

#endif /* ALGORITHM_HASH_FUNCTIONS_H */