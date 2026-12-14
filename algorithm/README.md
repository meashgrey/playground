# C algorithm playground

A pure-C sandbox for building classic data structures and algorithms by hand.
The first module is a **hash table**, written one function at a time against a
test suite and a printed textbook.

The split is deliberate:

- **The repository provides** the contract (`include/`), the tests (`tests/`),
  the build (`Makefile`), a demo (`demo/`), a benchmark (`benchmarks/`) and a
  written course (`.classroom/`).
- **You write** the implementations in `src/`. The files start as stubs with
  `TODO` notes and failing tests.

```sh
nix develop            # gcc, clang, make, clice, gdb, valgrind, codium
make compile-commands  # write compile_commands.json so clice resolves headers
make test              # build and run the test suites
make test-asan         # same tests under AddressSanitizer + UBSan
make demo              # interactive put/get/del session
make bench             # release-build benchmark
```

Then run `codium .` from the dev shell and install the **clice** extension once
from Open VSX.

## Layout

```
include/hash_functions.h   contract for the hash functions
include/hash_table.h       contract for the separate chaining table
src/hash_functions.c       TODO: FNV-1a, djb2, sdbm, splitmix64
src/hash_table.c           TODO: create, put, get, remove, foreach
tests/test_hash_functions.c known-answer vectors for each hash
tests/test_hash_table.c     behavioural tests, including key copying
tests/harness.c             tiny CHECK harness, no framework
demo/main.c                 finished interactive program
benchmarks/bench_hashtable.c measure load factor against longest chain
Makefile                    build, test, asan, demo, bench, format
clice.toml                  keep clice's cache out of the tree
.classroom/                 the written course (not committed)
```

## What the tests define as correct

The tests are the specification. A few that are easy to get wrong:

| Test | Requires |
| --- | --- |
| `test_copies_keys` | The table owns copies of keys, not caller pointers |
| `test_overwrite` | `put` on an existing key replaces the value and keeps size |
| `test_empty_table` | `get` on a miss leaves `*value` untouched; `destroy(NULL)` is safe |
| `test_collisions_survive` | One bucket with 100 keys still inserts, finds and deletes correctly |
| `hash_fnv1a("abc")` | `0xe71fa2190541574b`; a wrong constant fails immediately |

## Conventions

- C17, `-Wall -Wextra -Wpedantic -Wshadow -Wconversion` and strict prototypes.
- 2-space indentation, 80-column limit; `make format` runs clang-format.
- One header plus one source per module, public API in `include/`.
- Tests link the real `src/*.c`, so a suite fails until the code is real.

## Classroom

`./.classroom/` holds the hash table course, numbered 01–10. It is in
`.gitignore` and stays on this machine. Start at
`.classroom/README.md` for the table of contents and the study route.

## Editor setup (clice)

clice needs a `compile_commands.json` to know the include paths; without it the
editor reports `stdio.h file not found`. Run `make compile-commands` once, and
again after changing compiler flags or adding a file. `clice.toml` moves the
server cache out of the tree so `nix develop` never tries to copy a unix
socket. `clice lint` works headless and is a quick check that the whole module
still parses.
