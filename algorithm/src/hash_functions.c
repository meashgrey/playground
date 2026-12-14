#include "hash_functions.h"

/* TODO: implement every function declared in include/hash_functions.h.
 *
 * Start with hash_fnv1a, then hash_djb2 and hash_sdbm, then hash_mix64, and
 * finish with hash_string_to_bucket. See .classroom/02-hash-functions.md for
 * the exact constants and the known-answer values the tests expect.
 *
 * The file is left in this shape on purpose: it compiles and links, and the
 * tests fail one assertion at a time as you fill in the bodies.
 */

uint64_t hash_fnv1a(const void *data, size_t length) {
  (void)data;
  (void)length;
  return 0;
}

uint64_t hash_djb2(const void *data, size_t length) {
  (void)data;
  (void)length;
  return 0;
}

uint64_t hash_sdbm(const void *data, size_t length) {
  (void)data;
  (void)length;
  return 0;
}

uint64_t hash_mix64(uint64_t value) {
  (void)value;
  return 0;
}

size_t hash_string_to_bucket(const char *text, size_t bucket_count,
                             uint64_t (*hash)(const void *, size_t)) {
  (void)text;
  (void)bucket_count;
  (void)hash;
  return 0;
}