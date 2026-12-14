# Dart playground

A Dart sandbox from one Nix flake: the Dart SDK and VSCodium. Install the
**Dart** extension once from the Extensions view. No Flutter.

```sh
nix develop
dart run               # run bin/playground.dart
dart test              # run test/
dart analyze           # static analysis
dart format .          # format
codium .               # VSCodium (Dart extension: install once)
```

## Layout

```
flake.nix                 dart SDK + VSCodium(Dart)
pubspec.yaml              package playground, sdk ^3.14
bin/playground.dart       the entry point (`dart run` finds bin/<package>.dart)
lib/playground.dart       the library
test/playground_test.dart tests (package:test)
.vscode/                  Dart extension settings (SDK found via PATH)
.classroom/               local course notes (not committed)
```

## Conventions

- Entries under `bin/`, libraries under `lib/`, tests under `test/`.
- `pub`'s cache is `PUB_CACHE=.dartcache`, set by the devShell.
- The extension finds the SDK by scanning `PATH` for `bin/dart` and validating
  the directory it lives in, so `nix develop`'s PATH is enough. No store path
  is hard-coded, so a `nix flake update` keeps working.

### If the editor cannot find the SDK

The extension only searches `PATH`. If you start VSCodium from the desktop
menu (no `nix develop`), `dart` is not on `PATH` and the analyzer will prompt
for an SDK. Two fixes:

1. Start it from the shell: `nix develop -c codium .`
2. Or set `dart.getDartSdkCommand` in `.vscode/settings.json` (it takes an
   object, not a string):

   ```jsonc
   "dart.getDartSdkCommand": {
     "executable": "sh",
     "args": ["-c", "dirname $(dirname $(readlink -f $(command -v dart)))"]
   }
   ```

   This needs `dart` to be resolvable in the desktop session's `PATH`.

`dart.sdkPath` also works but must be an absolute store path, which changes on
every `nix flake update`; prefer PATH discovery.

## Adding code

- New entry point: `dart create` puts `bin/<name>.dart`; or add a file and run
  it with `dart run bin/<name>.dart`.
- New library file: `lib/src/<thing>.dart`, exported from `lib/playground.dart`.
- New dependency: add it to `pubspec.yaml`, run `dart pub get`.

## Classroom

`./.classroom/` holds a numbered Dart course written locally. It is in
`.gitignore` and stays on this machine. See `.classroom/README.md`.
