# Go playground

A Go sandbox built from one Nix flake: the `go` toolchain, `gopls`, `delve`
and VSCodium. Install the **Go** extension once from the Extensions view.

```sh
nix develop
go run ./cmd/demo      # run the demo
go test ./...          # run tests and examples
go vet ./...
codium .               # VSCodium (Go extension: install once)
```

## Layout

```
flake.nix                    go + gopls + delve + gotools + VSCodium(Go)
go.mod                       module playground, go 1.27
cmd/demo/main.go             the demo program
internal/greeter/            a small library + tests + a runnable example
.vscode/                     Go extension settings
.classroom/                  local course notes (not committed)
```

## Conventions

- Module name is `playground`; import paths are `playground/internal/...`.
- One binary per `cmd/<name>`; libraries under `internal/`.
- Caches (`GOPATH`, `GOMODCACHE`, `GOCACHE`) live in `.gocache/`, set by the
  devShell, so nothing leaks into `$HOME`.
- Go uses tabs; the editor config enforces that.

## Adding code

- New program: `mkdir cmd/<name>`, add a `main` package there.
- New library: `internal/<pkg>/`, then `go test ./internal/<pkg>`.
- Add a dependency: `go get <module>`; `go.sum` and `go.mod` update.

## Classroom

`./.classroom/` holds a numbered Go course written locally. It is in
`.gitignore` and stays on this machine. See `.classroom/README.md` for the
table of contents.
