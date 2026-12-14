#include <stdint.h>

#include "hash_functions.h"
#include "test.h"

/* Known-answer tests for the hash functions.
 *
 * Every expected value below was computed from the specification, not from
 * this repository's code, so they catch a wrong constant or a wrong loop
 * order. "abc" is the standard test vector for each algorithm.
 *
 * Implement src/hash_functions.c until this suite passes, then move on to the
 * hash table suites.
 */
int main(void) {
  /* --- FNV-1a: https://datatracker.ietf.org/doc/html/draft-eastlake-fnv --- */
  CHECK_U64(hash_fnv1a("", 0), 0xcbf29ce484222325ULL);
  CHECK_U64(hash_fnv1a("a", 1), 0xaf63dc4c8601ec8cULL);
  CHECK_U64(hash_fnv1a("ab", 2), 0x089c4407b545986aULL);
  CHECK_U64(hash_fnv1a("abc", 3), 0xe71fa2190541574bULL);
  CHECK_U64(hash_fnv1a("hello", 5), 0xa430d84680aabd0bULL);

  /* --- djb2: https://the-algorithms.com/algorithm/djb2-hashing --- */
  CHECK_U64(hash_djb2("", 0), 0x1505ULL);
  CHECK_U64(hash_djb2("a", 1), 0x2b606ULL);
  CHECK_U64(hash_djb2("ab", 2), 0x597728ULL);
  CHECK_U64(hash_djb2("abc", 3), 0xb885c8bULL);
  CHECK_U64(hash_djb2("hello", 5), 0x310f923099ULL);

  /* --- sdbm: http://www.cse.yorku.ca/~oz/hash.html --- */
  CHECK_U64(hash_sdbm("", 0), 0x0ULL);
  CHECK_U64(hash_sdbm("a", 1), 0x61ULL);
  CHECK_U64(hash_sdbm("ab", 2), 0x611841ULL);
  CHECK_U64(hash_sdbm("abc", 3), 0x613025f862ULL);
  CHECK_U64(hash_sdbm("hello", 5), 0x66eb1bb328d19932ULL);

  /* --- splitmix64 finalizer --- *
   * Bijection checks: distinct inputs stay distinct, and the output is the
   * value the reference implementation produces. */
  CHECK_U64(hash_mix64(0), 0xe220a8397b1dcdafULL);
  CHECK_U64(hash_mix64(1), 0x910a2dec89025cc1ULL);
  CHECK_U64(hash_mix64(2), 0x975835de1c9756ceULL);
  CHECK(hash_mix64(0) != hash_mix64(1));
  CHECK(hash_mix64(1) != hash_mix64(2));

  /* --- reduction modulo the bucket count --- *
   * hash_string_to_bucket must call the chosen hash and take it modulo
   * bucket_count. With 16 buckets, FNV-1a("abc") ends in 0xb, so bucket 11. */
  CHECK_INT(hash_string_to_bucket("abc", 16, hash_fnv1a), 11);
  CHECK_INT(hash_string_to_bucket("abc", 16, hash_djb2), 11);
  CHECK_INT(hash_string_to_bucket("", 16, hash_fnv1a), 5);

  return test_summary();
}
