# C++26 playground (xmake + clice)

A C++26 sandbox built with [xmake](https://xmake.io),
[clang 21](https://clang.llvm.org) and the
[clice](https://docs.clice.io) language server, all from one Nix flake.

## Quick start

```sh
nix develop        # clang, xmake, clice, lldb, and VSCodium + clice extension
xmake              # configure + build every src/*.cpp as its own executable
xmake run perfect_forwarding   # run one experiment
xmake run move_semantics       # run another
codium .           # open in VSCodium with clice completion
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

Each `src/*.cpp` becomes its own executable named after the file, so any
number of files may define `main`:

```
src/perfect_forwarding.cpp  ->  xmake run perfect_forwarding
src/move_semantics.cpp      ->  xmake run move_semantics
```

- Add a file, run `xmake` — the target appears automatically, no
  `xmake.lua` edit needed.
- Shared code goes in `include/` (header-only) or `lib/` (compiled into every
  experiment; files there must not define `main`).
- In VSCodium: **Terminal → Run Task → `xmake: run (pick target)`**, or
  `xmake: run current file` for the file you are editing. F5 debugs the
  current file's target.


After the first build, `build/compile_commands.json` exists and clice
indexes the project automatically when the editor starts. Pre-build the
index from the shell with:

```sh
clice index --workspace .
```

## Layout

```
flake.nix              devShell + clice/cliceExtension/vscodium-clice packages
xmake.lua              C++26, clang toolchain, one target per src/*.cpp
scripts/ast.lua        `xmake ast` — Clang AST dump with the build's real flags
clice.toml             clice project configuration
include/playground/    shared headers
lib/                   optional shared sources (compiled into every target)
src/                   one experiment per file, each with its own main
tests/                 optional test target run by `xmake test`
.vscode/               tasks, launch config, settings keeping clice the only C++ LSP
```

## How completion works

1. `xmake` compiles with `-std=c++26` and writes
   `build/compile_commands.json` (via
   `plugin.compile_commands.autoupdate`, `lsp = "clangd"`).
2. clice loads that database, queries the compiler for its system headers,
   and answers completion/hover/diagnostics in the editor.
3. The flake's `codium` is stock VSCodium with the Open VSX clice extension
   pre-installed, and the extension's bundled server is swapped for the Nix
   build (patched for the NixOS loader), so it works without nix-ld or an FHS
   environment.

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

