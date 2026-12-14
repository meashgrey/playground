import 'dart:math';

Future<void> main() async {
  final random = Random.secure();
  final fingerprint = List<int>.generate(
    32,
    (_) => random.nextInt(256),
  ).map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  print(fingerprint);
}
