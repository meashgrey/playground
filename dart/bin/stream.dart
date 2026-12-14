Stream<int> square(int n) async* {
  for (int i = 1; i <= n; i++) {
    yield i * i;
  }
}

Stream<int> countTo(int n) async* {
  for (int i = 1; i <= n; i++) {
    yield i;
  }
}

Stream<int> riskySquare(int n) async* {
  if (n < 0) throw ArgumentError("negative");
  for (int i = 1; i <= n; i++) {
    yield i * i;
  }
}

Future<void> main() async {
  final sFromIterable = Stream.fromIterable([1, 2, 3]);

  print("[stream from iterable]:");
  // use 'await for' to consume the Stream
  await for (final v in sFromIterable) {
    print(v);
  }

  print("[stream created manually]:");
  await for (final v in square(4)) {
    print(v);
  }

  print("[stream consumed by listen]:");
  await square(3)
      .listen(
        (v) => print("value: $v"),
        onError: (e) => print("error: $e"),
        onDone: () => print("done"),
        cancelOnError: true,
      )
      .asFuture();
  // for those risky stream (cancelOnError: true), asFuture method should be called carefully.

  print("[stream consumed by chain methods]:");
  // Stream<int> where(bool Function(int event) test)
  await countTo(5)
      .where((x) => x.isEven)
      .map((x) => x * 10)
      .listen(print)
      .asFuture();

  print(
    "[stream consumed by listen and converted to Future, but with risky cancelOnError]:",
  );
  try {
    await riskySquare(-3)
        .listen(
          (v) => print("value: $v"),
          onError: (e) => print("error: $e"),
          onDone: () => print("done"),
          cancelOnError: true,
        )
        .asFuture();
  } on ArgumentError {
    print("argument error");
  }
  // [stream consumed by listen and converted to Future, but with risky cancelOnError]:
  // Unhandled exception:
  // Invalid argument(s): negative
  // #0      riskySquare (file:///home/ashgrey/Projects/playground/dart/bin/stream.dart:14:14)
  // <asynchronous suspension>
  // #1      main.<anonymous closure> (file:///home/ashgrey/Projects/playground/dart/bin/stream.dart:58:9)
  // <asynchronous suspension>

  // default stream can only be subscribed once
  print("[stream as broadcast]");
  final broadcast = square(4).asBroadcastStream();
  broadcast.listen(
    (e) => print("A: $e @${DateTime.now().millisecondsSinceEpoch}"),
  );
  broadcast.listen(
    (e) => print("B: $e @${DateTime.now().millisecondsSinceEpoch}"),
  );
}
