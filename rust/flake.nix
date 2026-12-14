{
  description = "Rust playground: cargo + rust-analyzer + clippy + rustfmt";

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
        default = pkgs.rustc;
      });

      devShells = eachSystem (pkgs: {
        default = pkgs.mkShell {
          name = "rust-playground";

          packages = [
            pkgs.cargo
            pkgs.rustc
            pkgs.clippy
            pkgs.rustfmt
            pkgs.rust-analyzer

            # Plain VSCodium: no forced --extensions-dir, so it uses your
            # usual ~/.vscode-oss extensions. Install "rust-analyzer" once
            # from the Extensions view; it uses the binary on this PATH.
            pkgs.vscodium
          ];

          # rustc needs a C linker for the final binary.
          nativeBuildInputs = [ pkgs.stdenv.cc ];

          shellHook = ''
            # rust-analyzer is a separate Nix package here; the extension
            # picks it up from PATH because .vscode/settings.json sets
            # `rust-analyzer.server.path` to "rust-analyzer".
            export RUST_SRC_PATH="$(rustc --print sysroot)/lib/rustlib/src/rust/library"

            if [[ $- == *i* ]]; then
              echo "rust playground | $(rustc --version | awk '{print $2}') | $(rust-analyzer --version 2>/dev/null | head -n1)"
              echo "  cargo run      # build and run"
              echo "  cargo test     # run tests"
              echo "  cargo clippy   # lints"
              echo "  cargo fmt      # format"
              echo "  codium .       # VSCodium (install rust-analyzer once)"
            fi
          '';
        };
      });

      formatter = eachSystem (pkgs: pkgs.nixfmt);
    };
}
