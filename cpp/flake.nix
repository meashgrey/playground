{
  description = "C++26 playground: xmake + clang + clice (LSP) + VSCodium";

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
          inherit (pkgs) lib;

          # The release archive is not self-contained: bin/clice looks for its
          # Clang resource dir (lib/clang/23) beside the executable, so the
          # whole archive is kept together and only the ELF interpreter and
          # RPATH are patched (the binary itself is left untouched).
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

          # The Open VSX build (VSCodium cannot use the MS Marketplace) bundles
          # its own server; that copy is replaced by the patched build above so
          # the extension needs neither an FHS environment nor nix-ld.
          clicePlatform =
            {
              x86_64-linux = {
                arch = "linux-x64";
                hash = "sha256-3h5uOq2EKVfTIK2trjNLcMhTqvEmXoEn5/XyKGB5PO8=";
              };
              aarch64-linux = {
                arch = "linux-arm64";
                hash = "sha256-qsd9y2hrlqTzhvcFg35CFZcjUo3Opj7G9hcSCB5HMvE=";
              };
            }
            .${pkgs.stdenv.hostPlatform.system};

          cliceExtension = pkgs.vscode-utils.buildVscodeMarketplaceExtension {
            mktplcRef = {
              name = "clice";
              publisher = "clice-io";
              version = "1.0.0";
              arch = clicePlatform.arch;
            };

            vsix = pkgs.fetchurl {
              name = "clice-io.clice-1.0.0-${clicePlatform.arch}.vsix";
              url = "https://open-vsx.org/api/clice-io/clice/${clicePlatform.arch}/1.0.0/file/clice-io.clice-1.0.0@${clicePlatform.arch}.vsix";
              hash = clicePlatform.hash;
            };

            postInstall = ''
              rm -rf "$out/$installPrefix/clice"
              ln -sT ${clice} "$out/$installPrefix/clice"
            '';

            meta = {
              description = "clice language server for C/C++ (VS Code / VSCodium)";
              homepage = "https://docs.clice.io";
              license = lib.licenses.asl20;
            };
          };

          # Keep the patched extension as a package so you *can* install it if
          # you want the bundled server, but the devShell no longer forces it
          # into a separate --extensions-dir (which hid all your own
          # extensions). See the devShell below.
          vscodium-clice = pkgs.vscode-with-extensions.override {
            vscode = pkgs.vscodium;
            vscodeExtensions = [ cliceExtension ];
          };
        in
        {
          inherit clice cliceExtension vscodium-clice;

          default = clice;
        }
      );

      devShells = eachSystem (
        pkgs:
        let
          inherit (pkgs) lib;

          clang = pkgs.llvmPackages_21.clang;
          clice = self.packages.${pkgs.stdenv.hostPlatform.system}.clice;
        in
        {
          default = pkgs.mkShell {
            name = "cpp26-playground";

            packages = [
              # build
              pkgs.xmake
              clang
              pkgs.cmake
              pkgs.ninja
              pkgs.bear # compile_commands.json for non-xmake builds

              # language tooling
              clice
              pkgs.llvmPackages_21.clang-tools # clangd / clang-format / clang-tidy
              pkgs.lldb

              # Plain VSCodium: no forced --extensions-dir, so it uses your
              # usual ~/.vscode-oss extensions (vim, themes, ...). Install the
              # clice extension once from Open VSX; it uses the `clice` binary
              # on this shell's PATH.
              pkgs.vscodium
            ];

            shellHook = ''
              export CC=clang
              export CXX=clang++

              # The clice extension runs `clice serve` from PATH. Keeping the
              # Nix-built binary here means we don't rely on the copy the
              # extension ships.
              export PATH="${clice}/bin:$PATH"

              if [[ $- == *i* ]]; then
                echo "cpp26 playground | clang $(clang++ -dumpversion) | clice $(clice --version | awk '{print $3}')"
                echo "  xmake      # configure + build (also refreshes build/compile_commands.json)"
                echo "  xmake run  # run the demo binary"
                echo "  codium .   # VSCodium (install the clice extension once)"
              fi
            '';
          };
        }
      );

      formatter = eachSystem (pkgs: pkgs.nixfmt);
    };
}
