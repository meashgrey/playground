#include "hash_table.h"

#include <stddef.h>
#include <stdio.h>

#include "test.h"

/* Behavioural tests for the separate chaining hash table.
 *
 * They are grouped roughly in the order you should implement things, so you
 * can run this file after each step and watch the failure count drop.
 *
 * A deliberate design point: every key here is a string literal or a local
 * buffer that the table must copy. If your implementation stores the caller's
 * pointer instead of a copy, `test_copies_keys` fails.
 */

static void test_empty_table(void) {
  hash_table *table = hash_table_create(8);
  long long value = -1;

  CHECK(table != NULL);
  CHECK_INT(hash_table_size(table), 0);
  CHECK_INT(hash_table_bucket_count(table), 8);
  CHECK(!hash_table_get(table, "missing", &value));
  CHECK_INT(value, -1); /* get must not touch the output on a miss */
  CHECK(!hash_table_remove(table, "missing"));

  hash_table_destroy(table);
  hash_table_destroy(NULL); /* must be a no-op */
}

static void test_put_and_get(void) {
  hash_table *table = hash_table_create(8);
  long long value = 0;

  CHECK(hash_table_put(table, "one", 1));
  CHECK(hash_table_put(table, "two", 2));
  CHECK(hash_table_put(table, "three", 3));
  CHECK_INT(hash_table_size(table), 3);

  CHECK(hash_table_get(table, "one", &value));
  CHECK_INT(value, 1);
  CHECK(hash_table_get(table, "two", &value));
  CHECK_INT(value, 2);
  CHECK(hash_table_get(table, "three", &value));
  CHECK_INT(value, 3);

  CHECK(!hash_table_get(table, "four", &value));

  hash_table_destroy(table);
}

static void test_overwrite(void) {
  hash_table *table = hash_table_create(4);
  long long value = 0;

  CHECK(hash_table_put(table, "k", 1));
  CHECK(hash_table_put(table, "k", 2));
  CHECK_INT(hash_table_size(table), 1); /* overwrite, not a second entry */
  CHECK(hash_table_get(table, "k", &value));
  CHECK_INT(value, 2);

  hash_table_destroy(table);
}

static void test_remove(void) {
  hash_table *table = hash_table_create(4);
  long long value = 0;

  CHECK(hash_table_put(table, "a", 10));
  CHECK(hash_table_put(table, "b", 20));
  CHECK(hash_table_put(table, "c", 30));

  CHECK(hash_table_remove(table, "b"));
  CHECK_INT(hash_table_size(table), 2);
  CHECK(!hash_table_get(table, "b", &value));
  CHECK(hash_table_get(table, "a", &value));
  CHECK_INT(value, 10);
  CHECK(hash_table_get(table, "c", &value));
  CHECK_INT(value, 30);

  CHECK(!hash_table_remove(table, "b")); /* already gone */

  /* Remove the rest, then confirm the bucket count is unchanged. */
  CHECK(hash_table_remove(table, "a"));
  CHECK(hash_table_remove(table, "c"));
  CHECK_INT(hash_table_size(table), 0);
  CHECK_INT(hash_table_bucket_count(table), 4);

  hash_table_destroy(table);
}

static void test_copies_keys(void) {
  hash_table *table = hash_table_create(4);
  char buffer[16];
  long long value = 0;

  /* Put with a mutable buffer, then overwrite the buffer. If the table did
   * not copy, the stored key now points at "other". */
  buffer[0] = 'k';
  buffer[1] = 'e';
  buffer[2] = 'y';
  buffer[3] = '\0';
  CHECK(hash_table_put(table, buffer, 7));
  buffer[0] = 'o';
  buffer[1] = 't';
  buffer[2] = 'h';
  buffer[3] = 'e';
  buffer[4] = 'r';
  buffer[5] = '\0';

  CHECK(hash_table_get(table, "key", &value));
  CHECK_INT(value, 7);
  CHECK(!hash_table_get(table, "other", &value));

  hash_table_destroy(table);
}

static void test_collisions_survive(void) {
  /* One bucket forces every key into the same chain, so this exercises the
   * linked-list path without depending on how a hash distributes keys. */
  hash_table *table = hash_table_create(1);
  long long value = 0;
  int i;

  for (i = 0; i < 100; i++) {
    char key[16];
    /* snprintf is fine in a test; the point is unique keys, not speed. */
    int n = snprintf(key, sizeof key, "k%d", i);
    CHECK(n > 0);
    CHECK(hash_table_put(table, key, i));
  }
  CHECK_INT(hash_table_size(table), 100);
  CHECK_INT(hash_table_longest_chain(table), 100);

  for (i = 0; i < 100; i++) {
    char key[16];
    snprintf(key, sizeof key, "k%d", i);
    CHECK(hash_table_get(table, key, &value));
    CHECK_INT(value, i);
  }

  /* Delete every other key, then re-check the survivors. */
  for (i = 0; i < 100; i += 2) {
    char key[16];
    snprintf(key, sizeof key, "k%d", i);
    CHECK(hash_table_remove(table, key));
  }
  CHECK_INT(hash_table_size(table), 50);
  for (i = 1; i < 100; i += 2) {
    char key[16];
    snprintf(key, sizeof key, "k%d", i);
    CHECK(hash_table_get(table, key, &value));
    CHECK_INT(value, i);
  }
  for (i = 0; i < 100; i += 2) {
    char key[16];
    snprintf(key, sizeof key, "k%d", i);
    CHECK(!hash_table_get(table, key, &value));
  }

  hash_table_destroy(table);
}

struct sum_state {
  long long sum;
  size_t count;
};

static void accumulate(const char *key, long long value, void *context) {
  struct sum_state *state = context;
  (void)key;
  state->sum += value;
  state->count++;
}

static void test_foreach(void) {
  hash_table *table = hash_table_create(8);
  struct sum_state state = {0, 0};
  int i;

  for (i = 1; i <= 10; i++) {
    char key[16];
    snprintf(key, sizeof key, "n%d", i);
    CHECK(hash_table_put(table, key, i));
  }

  hash_table_foreach(table, accumulate, &state);
  CHECK_INT(state.count, 10);
  CHECK_INT(state.sum, 55); /* 1 + 2 + ... + 10 */

  hash_table_destroy(table);
}

int main(void) {
  /* A NULL table means src/hash_table.c is still the stub. Say so once and
   * stop, instead of crashing inside the first test. */
  hash_table *probe = hash_table_create(8);
  if (probe == NULL) {
    fprintf(stderr,
            "hash_table_create returned NULL; implement src/hash_table.c\n");
    return 1;
  }
  hash_table_destroy(probe);

  test_empty_table();
  test_put_and_get();
  test_overwrite();
  test_remove();
  test_copies_keys();
  test_collisions_survive();
  test_foreach();
  return test_summary();
}
