# Rust playground

A Rust sandbox from one Nix flake: `cargo`, `rustc`, `clippy`, `rustfmt`,
`rust-analyzer` and VSCodium. Install **rust-analyzer** once from the
Extensions view.

```sh
nix develop
cargo run              # build and run
cargo test             # unit tests and doc tests
cargo clippy -- -D warnings
cargo fmt
codium .               # VSCodium (rust-analyzer: install once)
```

## Layout

```
flake.nix         cargo + rustc + clippy + rustfmt + rust-analyzer + VSCodium
Cargo.toml        package playground, edition 2024
src/lib.rs        the library + #[cfg(test)] unit tests
src/main.rs       the binary
.vscode/          rust-analyzer settings (server from PATH)
.classroom/       local course notes (not committed)
```

## Conventions

- The package is both a library (`lib.rs`) and a binary (`main.rs`); tests for
  the library live in `src/lib.rs`.
- rust-analyzer is pinned to the one on PATH via
  `rust-analyzer.server.path`, so it never downloads a version.
- Edition is 2024 (the default for this toolchain).

## Adding code

- New module: `src/<name>.rs` plus `mod <name>;` in `lib.rs` or `main.rs`.
- New binary: `src/bin/<name>.rs`; `cargo run --bin <name>` runs it.
- New dependency: `cargo add <crate>` (or edit `Cargo.toml`).

## Classroom

`./.classroom/` holds a numbered Rust course written locally. It is in
`.gitignore` and stays on this machine. See `.classroom/README.md`.
