{
  description = "Dart playground: Dart SDK + dart analyzer";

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
        default = pkgs.dart;
      });

      devShells = eachSystem (
        pkgs:
        let
          dart = pkgs.dart;
        in
        {
          default = pkgs.mkShell {
            name = "dart-playground";

            packages = [
              dart

              # Plain VSCodium: no forced --extensions-dir, so it uses your
              # usual ~/.vscode-oss extensions. Install "Dart" once from the
              # Extensions view; it finds the SDK by scanning PATH for
              # `bin/dart` and validating the directory it lives in.
              pkgs.vscodium
            ];

            shellHook = ''
              # Keep pub's cache inside the project.
              export PUB_CACHE="$PWD/.dartcache"

              # The Dart extension finds the SDK by scanning PATH, so having
              # `dart` on PATH (it is, via this shell's packages) is enough.
              # DART_SDK is not read by the extension; keep it only as a helper
              # for scripts you write yourself.
              export DART_SDK="${dart}"

              if [[ $- == *i* ]]; then
                echo "dart playground | $(dart --version 2>&1 | cut -d' ' -f4) | sdk ${dart}"
                echo "  dart run          # run bin/playground.dart"
                echo "  dart test         # run test/"
                echo "  dart analyze      # static analysis"
                echo "  codium .          # VSCodium (install the Dart extension once)"
              fi
            '';
          };
        }
      );

      formatter = eachSystem (pkgs: pkgs.nixfmt);
    };
}
