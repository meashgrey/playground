#include <stdio.h>
#include <string.h>

#include "hash_functions.h"
#include "hash_table.h"

/* Interactive demo: type commands, see the table respond.
 *
 * This file is finished; it only uses the API you implement in src/. Build it
 * with `make demo` once the tests pass, or earlier to see which call fails
 * first. Commands:
 *
 *   put <key> <value>     insert or overwrite
 *   get <key>             look up
 *   del <key>             remove
 *   size                  entry count and bucket count
 *   chain                 longest bucket chain
 *   list                  dump every entry
 *   quit
 */

struct dump_context {
  size_t index;
};

static void print_entry(const char *key, long long value, void *context) {
  struct dump_context *state = context;
  printf("  [%zu] %-24s -> %lld\n", state->index++, key, value);
}

static void print_buckets(const char *text, size_t bucket_count) {
  printf("  fnv1a(\"%s\") %% %zu = %zu\n", text, bucket_count,
         hash_string_to_bucket(text, bucket_count, hash_fnv1a));
}

int main(void) {
  hash_table *table = hash_table_create(16);
  char line[512];

  if (table == NULL) {
    fprintf(stderr, "could not create the table\n");
    return 1;
  }

  printf("hash table demo: 16 buckets, string keys, integer values\n");
  printf("type `help` for commands\n");

  for (;;) {
    char command[32];
    char key[256];
    long long value;
    int scanned;

    printf("> ");
    fflush(stdout);
    if (fgets(line, sizeof line, stdin) == NULL) {
      break;
    }

    scanned = sscanf(line, "%31s", command);
    if (scanned != 1) {
      continue;
    }

    if (strcmp(command, "quit") == 0 || strcmp(command, "exit") == 0) {
      break;
    } else if (strcmp(command, "help") == 0) {
      printf("  put <key> <value>   get <key>   del <key>\n");
      printf("  size   chain   list   quit\n");
    } else if (strcmp(command, "put") == 0) {
      if (sscanf(line, "%*s %255s %lld", key, &value) == 2) {
        if (hash_table_put(table, key, value)) {
          printf("  ok\n");
        } else {
          printf("  out of memory\n");
        }
      } else {
        printf("  usage: put <key> <value>\n");
      }
    } else if (strcmp(command, "get") == 0) {
      if (sscanf(line, "%*s %255s", key) == 1) {
        if (hash_table_get(table, key, &value)) {
          printf("  %lld\n", value);
        } else {
          printf("  (missing)\n");
        }
      } else {
        printf("  usage: get <key>\n");
      }
    } else if (strcmp(command, "del") == 0) {
      if (sscanf(line, "%*s %255s", key) == 1) {
        printf(hash_table_remove(table, key) ? "  removed\n" : "  (missing)\n");
      } else {
        printf("  usage: del <key>\n");
      }
    } else if (strcmp(command, "size") == 0) {
      printf("  entries: %zu, buckets: %zu\n", hash_table_size(table),
             hash_table_bucket_count(table));
    } else if (strcmp(command, "chain") == 0) {
      printf("  longest chain: %zu\n", hash_table_longest_chain(table));
    } else if (strcmp(command, "list") == 0) {
      struct dump_context state = {0};
      hash_table_foreach(table, print_entry, &state);
      printf("  %zu entries\n", state.index);
    } else if (strcmp(command, "hash") == 0) {
      if (sscanf(line, "%*s %255s", key) == 1) {
        print_buckets(key, hash_table_bucket_count(table));
      } else {
        printf("  usage: hash <key>\n");
      }
    } else {
      printf("  unknown command `%s`\n", command);
    }
  }

  hash_table_destroy(table);
  printf("bye\n");
  return 0;
}
