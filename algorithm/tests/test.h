#ifndef ALGORITHM_TEST_H
#define ALGORITHM_TEST_H

/* Minimal test harness, no external framework.
 *
 * tests/harness.c owns the counters. Each tests/test_*.c file has its own
 * main, calls one suite, then returns test_summary(). That keeps every suite
 * buildable and runnable on its own, so you can implement one header at a
 * time instead of waiting for the whole project to link.
 *
 * A failed check prints file, line, expected and actual. The summary returns
 * a process exit code: 0 when all checks passed.
 */

void test_check(int condition, const char *file, int line, const char *expr);
void test_check_int(long long actual, long long expected, const char *file,
                    int line, const char *expr);
void test_check_u64(unsigned long long actual, unsigned long long expected,
                    const char *file, int line, const char *expr);
void test_check_str(const char *actual, const char *expected, const char *file,
                    int line, const char *expr);

/* Print the result and return 0 on success, 1 on any failure. */
int test_summary(void);

#define CHECK(cond) test_check((cond) ? 1 : 0, __FILE__, __LINE__, #cond)
#define CHECK_INT(actual, expected)                                            \
  test_check_int((long long)(actual), (long long)(expected), __FILE__,         \
                 __LINE__, #actual)
/* Compare 64-bit hash values; printed in hex, which is how the textbook
 * writes them. */
#define CHECK_U64(actual, expected)                                            \
  test_check_u64((unsigned long long)(actual), (unsigned long long)(expected), \
                 __FILE__, __LINE__, #actual)
#define CHECK_STR(actual, expected)                                            \
  test_check_str((actual), (expected), __FILE__, __LINE__, #actual)

#endif /* ALGORITHM_TEST_H */
