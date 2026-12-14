{
  description = "Go playground: go toolchain + gopls + delve";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      eachSystem = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      packages = eachSystem (pkgs: {
        default = pkgs.go;
      });

      devShells = eachSystem (pkgs: {
        default = pkgs.mkShell {
          name = "go-playground";

          packages = [
            pkgs.go
            pkgs.gopls
            pkgs.delve
            pkgs.gotools # goimports, gorename, ...

            # Plain VSCodium: no forced --extensions-dir, so it uses your
            # usual ~/.vscode-oss extensions (vim, themes, ...). Install the
            # Go extension once from the Extensions view; it finds `go` and
            # `gopls` on this shell's PATH.
            pkgs.vscodium
          ];

          shellHook = ''
            # Keep the Go module cache and build cache inside the project so
            # nothing leaks into a shared $HOME, and so they are easy to wipe.
            export GOMODCACHE="$PWD/.gocache/mod"
            export GOCACHE="$PWD/.gocache/build"
            export GOPATH="$PWD/.gocache"
            export GOFLAGS="-mod=mod"

            if [[ $- == *i* ]]; then
              echo "go playground | $(go version | awk '{print $3}') | gopls $(gopls version | head -n1 | awk '{print $2}')"
              echo "  go run ./cmd/demo   # run the demo"
              echo "  go test ./...       # run tests"
              echo "  codium .            # VSCodium (install the Go extension once)"
            fi
          '';
        };
      });

      formatter = eachSystem (pkgs: pkgs.nixfmt);
    };
}
