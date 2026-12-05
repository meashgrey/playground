{
  description = "Lean 4 playground: elan (pointing at the Nix toolchain) + Lean 4 VSCodium extension";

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
      packages = eachSystem (
        pkgs:
        let
          lean = pkgs.lean4;

          vscodium-lean = pkgs.vscode-with-extensions.override {
            vscode = pkgs.vscodium;
            vscodeExtensions = [ pkgs.vscode-extensions.leanprover.lean4 ];
          };
        in
        {
          inherit lean vscodium-lean;

          default = lean;
        }
      );

      devShells = eachSystem (
        pkgs:
        let
          lean = pkgs.lean4;
          inherit (self.packages.${pkgs.stdenv.hostPlatform.system}) vscodium-lean;
        in
        {
          default = pkgs.mkShell {
            name = "lean4-playground";

            packages = [
              # elan shims for lean/lake/leanc, plus the real toolchain below.
              # elan must come first so its shims win in PATH.
              pkgs.elan
              lean

              # editor with the Lean 4 extension pre-installed
              vscodium-lean
            ];

            shellHook = ''
              # Use elan's standard home, ~/.elan. This matters: the Lean 4
              # extension hardcodes `addToProcessEnvPATH(~/.elan/bin)` when it
              # activates, so a ~/.elan/bin holding the shims is what makes
              # `lake serve` work in a VSCodium launched from the desktop,
              # where nix develop's PATH is not present.
              #
              # Nothing is written into the Nix store. Everything elan installs
              # later (other Lean versions) also goes under ~/.elan.
              export ELAN_HOME="$HOME/.elan"
              mkdir -p "$ELAN_HOME/bin" "$ELAN_HOME/toolchains"

              # Link the Nix-built Lean as an elan toolchain (idempotent; keeps
              # working across a `nix flake update` to a new Lean version).
              ln -sfn ${lean} "$ELAN_HOME/toolchains/leanprover--lean4---v${lean.version}"

              # Only write settings.toml the first time, so a toolchain the user
              # picked with `elan default ...` is never clobbered.
              if [[ ! -f $ELAN_HOME/settings.toml ]]; then
                cat > "$ELAN_HOME/settings.toml" <<EOF
              default_toolchain = "leanprover/lean4:v${lean.version}"
              telemetry = false
              version = "12"

              [overrides]
              EOF
              fi

              # elan shims: these are what the extension (and the user) run as
              # `lean`, `lake`, ... They dispatch on argv[0] to the toolchain
              # selected above.
              for _tool in elan lean lake leanc leanchecker leanmake leanpkg; do
                ln -sfn ${pkgs.elan}/bin/elan "$ELAN_HOME/bin/$_tool"
              done
              unset _tool

              export PATH="$ELAN_HOME/bin:${vscodium-lean}/bin:$PATH"

              if [[ $- == *i* ]]; then
                echo "lean4 playground | $(lean --version) | elan $(elan --version | awk '{print $2}')"
                echo "  lake build            # build Main.lean + Playground/"
                echo "  lake exe playground   # run the example"
                echo "  codium .              # VSCodium with the Lean 4 extension"
                echo "  elan toolchain install leanprover/lean4:vX.Y.Z   # extra versions"
                echo "  elan home: $ELAN_HOME (on PATH as ~/.elan/bin)"
              fi
            '';
          };
        }
      );

      formatter = eachSystem (pkgs: pkgs.nixfmt);
    };
}
