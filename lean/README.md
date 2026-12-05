# Lean 4 playground

A Lean 4 sandbox with the official **Lean 4 VSCodium extension**, the **Lean
compiler** (`lean`, `lake`, `leanc`, …) and **elan** as the toolchain
front-end — all from one Nix flake.

```sh
nix develop            # elan + lean + codium (with the Lean 4 extension)
lake build             # compiles Main.lean and Playground/
lake exe playground    # runs the example: prints "hello from Lean 4"
codium .               # open in VSCodium; Infoview + diagnostics + completion
```

## What's inside

```
flake.nix              devShell, `lean` and `vscodium-lean` packages
lakefile.toml          Lake project: Playground lib + `playground` exe
lean-toolchain         pins the Lean version (leanprover/lean4:v4.35.0)
Playground/Basic.lean  a small library (a def and two theorems)
Main.lean              the executable entry point
.vscode/               settings, tasks; Lean-only LSP setup
```

Versions come from the pinned nixpkgs (`flake.lock`):

| Piece | Version |
| --- | --- |
| Lean | 4.35.0 |
| Lake | 5.0.0 (ships with Lean) |
| elan | 4.3.0 |
| Lean 4 extension | `leanprover.lean4` 0.0.240 |
| VSCodium | 1.143.x |

## How elan is wired up

`elan` normally downloads Lean releases on demand into `~/.elan`. Here it is
the *front-end* to a Lean that Nix already built:

- The devShell sets `ELAN_HOME=~/.elan` and links the Nix Lean into elan's
  toolchain layout as `toolchains/leanprover--lean4---v4.35.0`, with a
  `settings.toml` naming it the default.
- `~/.elan/bin` holds the elan shims (`lean`, `lake`, `leanc`, …), which
  dispatch to that toolchain. Nothing is fetched, so this works offline.

Using the standard `~/.elan` location is what makes **desktop-launched
VSCodium** work: the extension unconditionally does
`PATH += ~/.elan/bin` when it activates, so it finds the shims even though
`nix develop`'s PATH is absent. That is why `lake serve` can start with no
shell involved.

`lean-toolchain` names `leanprover/lean4:v4.35.0`, matching the linked
toolchain, so elan selects it without downloading.

The result in `elan dump-state` is a normal, fully installed toolchain:

```json
{"installed": [{"resolved_name": "leanprover/lean4:v4.35.0", "path": "..."}],
 "default": {"resolved": {"live": {"Ok": "leanprover/lean4:v4.35.0"}}}}
```

That is what the Lean 4 extension reads, so its startup checks pass and it
reports no missing or out-of-date elan.

## The editor

`codium` in the devShell is stock VSCodium with `leanprover.lean4`
pre-installed. The extension starts the language server itself:

- in a project with a `lakefile.toml` it runs `lake serve --`,
- for a lone `.lean` file it runs `lean --server`.

Both are elan shims in `~/.elan/bin`, which the extension adds to `PATH`
on activation. That means the editor works whether you start it from
`nix develop` or from the desktop menu.

> **Two extension directories.** `nix develop`'s `codium` forces
> `--extensions-dir` to a Nix store path with the extension built by Nix;
> a desktop VSCodium uses `~/.vscode-oss/extensions`. They do not see each
> other's extensions. Both work for Lean, because both resolve `lake` from
> elan.

The Infoview shows goals as you move the cursor — open `Playground/Basic.lean`
and put the cursor inside the proof of `two_mul_eq`, then press
`Ctrl+Shift+Enter`.

## Adding code

- New library modules: add files under `Playground/` and `import Playground.X`.
  `lake build` finds them through the `lean_lib` target's default globs.
- Another executable: add a root module and a `[[lean_exe]]` block in
  `lakefile.toml`.
- Dependencies: add `[[require]]` entries and run `lake update`. Dependencies
  are fetched into `.lake/` from the network.

## Using another Lean version

Because elan is the front-end, per-project versions work the usual way:

```sh
elan toolchain install leanprover/lean4:v4.34.0   # downloads into ELAN_HOME
echo leanprover/lean4:v4.34.0 > lean-toolchain
lake build
```

The Nix-built 4.35.0 stays installed alongside it. To go back, restore
`lean-toolchain` to `leanprover/lean4:v4.35.0`.

To move the *Nix* default version, update the flake input:

```sh
nix flake update        # newest nixpkgs-unstable
```

## Troubleshooting

- **No syntax highlighting at all** — the extension is not loaded in that
  window. A window opened *before* the extension was installed will not load
  it; run **Developer: Reload Window** (or restart VSCodium).

- **Highlighting is plain, no Infoview / diagnostics** — the Lean server did
  not start. Check `~/.elan/bin` exists and `lake serve` runs:
  `PATH="$HOME/.elan/bin:$PATH" lake serve -- </dev/null`.
  If the extension says "Lean is not installed", it could not find `lean`;
  entering `nix develop` once recreates `~/.elan/bin`.

- **"Lean is not installed" / no diagnostics after a `nix flake update`** —
  the linked toolchain name changed. Re-enter `nix develop` (it re-links
  `~/.elan/toolchains/...-v<new version>`) and update `lean-toolchain` to
  match.

- **Stale `.olean` files after changing the toolchain** — `lake clean` then
  `lake build`.

- **Infoview blank** — the extension needs a *project* (with `lakefile.toml`)
  for full features; a single `.lean` file runs in a restricted mode.
