String describe(int n) => switch (n) {
  0 => "zero",
  > 0 && <= 100 => "small",
  > 100 => "big",
  < 0 => "negative",
  _ => "unknown",
};

void handle(Object x) {
  switch (x) {
    case int i:
      print("int $i");
    case String s when s.isNotEmpty:
      print("non-empty string: $s");
    default:
      print("default");
  }
}

void main() {
  print("[pattern match: destructure]:");
  final [int first, ...(List<int> rest)] = [1, 2, 3];
  // type annotation is allowed
  print(first); // int
  print(rest); // List<int>

  // final {"name": String? n} = {"names": "Ada"};
  // Unhandled exception:
  // Bad state: Pattern matching error
  // #0      main (file:///home/ashgrey/Projects/playground/dart/bin/pattern_match.dart:7:3)
  // #1      _delayEntrypointInvocation.<anonymous closure> (dart:isolate-patch/isolate_patch.dart:313:19)
  // #2      _RawReceivePort._handleMessage (dart:isolate-patch/isolate_patch.dart:192:12)
  final {"name": String? n} = {"name": "Ada"};
  print(n);

  print("[pattern match: switch]:");
  print(describe(-1));
  print(describe(1000));
  print("[pattern match: switch (type)]:");
  handle(3);
  handle("string");
}
