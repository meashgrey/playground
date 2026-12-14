#include "test.h"

#include <stdio.h>
#include <string.h>

static int checks_run = 0;
static int checks_failed = 0;

void test_check(int condition, const char *file, int line, const char *expr) {
  checks_run++;
  if (!condition) {
    checks_failed++;
    fprintf(stderr, "FAIL %s:%d: %s\n", file, line, expr);
  }
}

void test_check_int(long long actual, long long expected, const char *file,
                    int line, const char *expr) {
  checks_run++;
  if (actual != expected) {
    checks_failed++;
    fprintf(stderr, "FAIL %s:%d: %s\n  expected %lld, got %lld\n", file, line,
            expr, expected, actual);
  }
}

void test_check_u64(unsigned long long actual, unsigned long long expected,
                    const char *file, int line, const char *expr) {
  checks_run++;
  if (actual != expected) {
    checks_failed++;
    fprintf(stderr, "FAIL %s:%d: %s\n  expected 0x%016llx, got 0x%016llx\n",
            file, line, expr, expected, actual);
  }
}

void test_check_str(const char *actual, const char *expected, const char *file,
                    int line, const char *expr) {
  checks_run++;
  if (actual == NULL || expected == NULL) {
    if (actual != expected) {
      checks_failed++;
      fprintf(stderr, "FAIL %s:%d: %s\n  one side is NULL\n", file, line, expr);
    }
    return;
  }
  if (strcmp(actual, expected) != 0) {
    checks_failed++;
    fprintf(stderr, "FAIL %s:%d: %s\n  expected \"%s\", got \"%s\"\n", file,
            line, expr, expected, actual);
  }
}

int test_summary(void) {
  if (checks_failed == 0) {
    printf("OK  %d checks passed\n", checks_run);
    return 0;
  }
  fprintf(stderr, "FAILED %d of %d checks\n", checks_failed, checks_run);
  return 1;
}
