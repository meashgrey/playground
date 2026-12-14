{
  description = "C algorithm playground: gcc/clang + make + clice + gdb + valgrind";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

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
          inherit (pkgs) lib;

          # The clice release archive is not self-contained: bin/clice looks
          # for its Clang resource dir (lib/clang/23) beside the executable, so
          # the whole archive is kept together and only the ELF interpreter and
          # RPATH are patched. This mirrors the cpp playground's definition.
          cliceInfo =
            {
              x86_64-linux = {
                target = "x86_64-unknown-linux-gnu";
                hash = "sha256-ndGBqsnIHK52slXpU9ohyeYD/FtAZEfrJsler2ftlpo=";
              };
              aarch64-linux = {
                target = "aarch64-unknown-linux-gnu";
                hash = "sha256-t+ts5lr7nNxSKdrfGxpWFIXc2ykqBtaIV81gl3FvCLo=";
              };
            }
            .${pkgs.stdenv.hostPlatform.system};

          clice = pkgs.stdenvNoCC.mkDerivation {
            pname = "clice";
            version = "1.0.0";

            src = pkgs.fetchurl {
              url = "https://github.com/clice-io/clice/releases/download/v1.0.0/clice-1.0.0.${cliceInfo.target}.tar.gz";
              hash = cliceInfo.hash;
            };

            sourceRoot = "clice";

            nativeBuildInputs = [ pkgs.autoPatchelfHook ];
            buildInputs = [ pkgs.stdenv.cc.cc.lib ]; # libc, libm, libstdc++

            # This is the exact binary upstream CI tested: only fix the loader.
            dontStrip = true;

            installPhase = ''
              runHook preInstall
              mkdir -p $out
              cp -r bin lib clice.toml LICENSE $out/
              runHook postInstall
            '';

            meta = {
              description = "A C/C++ language server and toolkit built on Clang";
              homepage = "https://github.com/clice-io/clice";
              license = lib.licenses.asl20;
              platforms = [
                "x86_64-linux"
                "aarch64-linux"
              ];
              mainProgram = "clice";
            };
          };
        in
        {
          inherit clice;
          default = pkgs.gcc;
        }
      );

      devShells = eachSystem (
        pkgs:
        let
          clice = self.packages.${pkgs.stdenv.hostPlatform.system}.clice;
          # Use the same Clang that clice was built against so the resource dir
          # and the driver agree. gcc stays available as CC.
          clang = pkgs.llvmPackages_21.clang;
        in
        {
          default = pkgs.mkShell {
            name = "c-algorithm-playground";

            packages = [
              pkgs.gcc
              clang
              pkgs.llvmPackages_21.clang-tools # clang-format, clang-tidy
              pkgs.gnumake
              pkgs.bear # writes compile_commands.json for clice
              pkgs.gdb
              pkgs.valgrind
              clice
              pkgs.vscodium
            ];

            shellHook = ''
              export CC="''${CC:-gcc}"

              # The clice extension runs `clice serve` from PATH. Keeping the
              # Nix-built binary here means we do not rely on the copy the
              # extension ships.
              export PATH="${clice}/bin:$PATH"

              if [[ $- == *i* ]]; then
                echo "c algorithm playground | $(gcc --version | head -n1) | clice $(clice --version | awk '{print $3}')"
                echo "  make compile-commands  # regenerate compile_commands.json for clice/clangd"
                echo "  make test              # build and run the hash table tests"
                echo "  make demo              # interactive demo"
                echo "  make bench             # benchmark (release build)"
                echo "  codium .               # VSCodium (install the clice extension once)"
              fi
            '';
          };
        }
      );

      formatter = eachSystem (pkgs: pkgs.nixfmt);
    };
}