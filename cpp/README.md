# C++26 playground (xmake + clice)

A C++26 sandbox built with [xmake](https://xmake.io),
[clang 21](https://clang.llvm.org) and the
[clice](https://docs.clice.io) language server, all from one Nix flake.

## Quick start

```sh
nix develop        # clang, xmake, clice, lldb, and VSCodium
xmake              # configure + build every src/*.cpp as its own executable
xmake run perfect_forwarding   # run one experiment
xmake run move_semantics       # run another
codium .           # VSCodium (clice extension: install once)
```

## AST analysis

`xmake ast` dumps the Clang AST of a source, using the **same flags as the
real build** (read from `build/compile_commands.json`, so `-std=c++26`, `-I`,
`-D` all match — no hand-copied command line):

```sh
xmake ast                              # every target
xmake ast perfect_forwarding           # one target
xmake ast --dumpfilter=factory         # only declarations named like this
xmake ast --dumpfilter=factory move_semantics
xmake ast --extra="-Xclang -ast-dump-decl-types" perfect_forwarding
```

Compare with the raw command you were using:

```sh
clang++ -std=c++23 \
        -Xclang -ast-dump \
        -Xclang -ast-dump-filter=factory \
        -fsyntax-only src/perfect_forwarding.cpp
```

The task is `scripts/ast.lua` (loaded via `includes("scripts/*.lua")` in
`xmake.lua`). It drops `-c`, `-o` and dependency flags, adds
`-Xclang -ast-dump [-ast-dump-filter=…] -fsyntax-only`, and silences warnings
with `-w` so they don't interleave with the dump. Other useful Clang flags
you can pass through with `--extra`:

| Flag | What it adds |
| --- | --- |
| `-Xclang -ast-dump-decl-types` | the types of every declaration |
| `-Xclang -ast-dump-filter=<name>` | (what `--dumpfilter` already does) |
| `-Xclang -ast-dump-lookups` | lookup tables for namespaces/classes |

In VSCodium: **Run Task → `xmake: AST dump (current file)`** (or the
filtered variant). A plain `xmake` first keeps the database current.

## Adding an experiment

Every `.cpp` under `src/` and `quizzes/` becomes its own executable named
after the file, so any number of files may define `main`:

```
src/perfect_forwarding.cpp     ->  xmake run perfect_forwarding
quizzes/board_elimination.cpp  ->  xmake run board_elimination
```

Target names are the bare file stem, so `quizzes/board_elimination.cpp` and
`src/board_elimination.cpp` would collide — keep stems unique across those
directories.

- Add a file, run `xmake` — the target appears automatically, no
  `xmake.lua` edit needed.
- Shared code goes in `include/` (header-only) or `lib/` (compiled into every
  experiment; files there must not define `main`).
- In VSCodium: **Terminal → Run Task → `xmake: run (pick target)`**, or
  `xmake: run current file` for the file you are editing. F5 debugs the
  current file's target.

### Program-design course quizzes

`quizzes/` holds the small program-design quiz programs:

| Target | Input |
| --- | --- |
| `board_elimination` | stdin: `n m`, then an `n × m` grid |
| `checkpoint` | stdin: `n x y`, then `n` coordinate pairs |
| `inner_copy` | stdin: `n`, then `n` integers, then lines |
| `same_birthday` | stdin: `n`, then `n` lines of `name month day` |
| `input_find` | reads `input.txt`, writes the index to `output.txt` |

Run one with `xmake run <target>`. Since targets run from the project root
(`set_rundir("$(projectdir)")`), `input_find` looks for `input.txt` in the
project root, not in `quizzes/`.

```sh
cd cpp
echo "abcabcabcd
bcabcd" > input.txt
xmake run input_find
cat output.txt          # 4
```


After the first build, `build/compile_commands.json` exists and clice
indexes the project automatically when the editor starts. Pre-build the
index from the shell with:

```sh
clice index --workspace .
```

## VSCodium snippets

`.vscode/cpp11.code-snippets` holds 45 C++11 snippets. They are plain text
templates, scoped to `cpp` files: type the prefix in any `.cpp`/`.hpp` and
press Tab.

| Prefix | What it inserts |
| --- | --- |
| `c11main` | `int main()` with `<iostream>` |
| `c11includes` | a batch of common headers |
| `c11in` / `c11out` / `c11append` | read with `getline`, write, append |
| `c11readall` | slurp a whole file into a `std::string` |
| `c11readnum` / `c11csv` / `c11split` | `operator>>` loop, CSV line, token split |
| `c11inout` | `fstream` for read + write |
| `c11readbin` / `c11writebin` / `c11fopen` | binary I/O, C `FILE*` |
| `c11vector` / `c11map` / `c11umap` / `c11array` / `c11tuple` | containers |
| `c11unique` / `c11shared` / `c11weak` | smart pointers |
| `c11lambda` / `c11for` / `c11sort` / `c11find` / `c11transform` / `c11sum` / `c11count` | algorithms |
| `c11class` / `c11enum` / `c11override` / `c11assert` | classes and enums |
| `c11thread` / `c11lock` / `c11async` / `c11chrono` / `c11random` | concurrency, time, random |
| `c11try` / `c11throw` / `c11null` / `c11regex` | errors and misc |

The snippets stay within C++11 on purpose: no `std::make_unique` (C++14), no
`std::filesystem` (C++17), no generic lambdas. That also means they compile
unchanged under this project's `-std=c++26`, verified against clang.

Two things to know when using C++11 material under `-std=c++26`:

- Deprecated-but-present (`std::auto_ptr`, `std::bind1st`) compiles with a
  warning.
- Removed in C++17 (`throw(int)` dynamic exception specs) is a hard error.
  Use `c11throw`, which throws `std::runtime_error` instead.

## Layout

```
flake.nix              devShell + clice / cliceExtension packages
xmake.lua              C++26, clang toolchain, one target per src/*.cpp
scripts/ast.lua        `xmake ast` — Clang AST dump with the build's real flags
clice.toml             clice project configuration
include/playground/    shared headers
lib/                   optional shared sources (compiled into every target)
src/                   one experiment per file, each with its own main
tests/                 optional test target run by `xmake test`
.vscode/cpp11.code-snippets  C++11 snippets (file I/O, containers, algorithms, ...)
.vscode/               tasks, launch config, settings keeping clice the only C++ LSP
```

## How completion works

1. `xmake` compiles with `-std=c++26` and writes
   `build/compile_commands.json` (via
   `plugin.compile_commands.autoupdate`, `lsp = "clangd"`).
2. clice loads that database, queries the compiler for its system headers,
   and answers completion/hover/diagnostics in the editor.
3. Install the **clice** extension once from Open VSX (or the Marketplace).
   The devShell puts the Nix-built `clice` on `PATH`, so the extension runs
   that server instead of the copy it bundles (which needs nix-ld).

## C++26 flags

`set_languages("c++26")` becomes `-std=c++26`; clang 21 supports `#embed`,
deleted functions with diagnostic messages, etc. `src/main.cpp` prints
`__cplusplus == 202400`.

## Notes

- `nix flake update` refreshes nixpkgs; the clice binaries are pinned to
  v1.0.0 with their release hashes in `flake.nix`.
- If you add a second build directory, tag rules in `clice.toml` as build
  configurations; see `clice inspect config`.
- `bear` is in the shell for generating `compile_commands.json` from
  non-xmake builds.

## Troubleshooting

### `nix develop` fails with `.clice/server.sock has an unsupported type`

While a clice server is running it writes a unix socket (`server.sock`) into
its cache directory. With the default `cache_dir = ${workspace}/.clice`, that
socket ends up in the project tree. A **path** flake (`path:.`) copies the
whole directory, and Nix cannot copy a socket, so the flake input fetch fails.

This repo avoids it by pointing clice's cache outside the tree in
`clice.toml`:

```toml
cache_dir = "${env:HOME}/.cache/clice/projects/playground-cpp"
logging_dir = "${env:HOME}/.cache/clice/projects/playground-cpp/logs"
```

If you'd rather keep `.clice/` local, run `git init` in this directory: for a
git flake input Nix honours `.gitignore` (which already lists `.clice/`) and
never sees the socket.

