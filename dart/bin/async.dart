import 'dart:async';

Future<String> fetchName() async {
  await Future.delayed(Duration(seconds: 1));
  return "Ada";
}

Future<String> risky() async {
  await Future.delayed(Duration(seconds: 2));
  throw Exception("something went wrong");
}

Future<String> slow() async {
  await Future.delayed(Duration(seconds: 2));
  return "slow";
}

Future<int> square(int x) async {
  if (x < 0) throw ArgumentError("negative");
  await Future.delayed(Duration(milliseconds: 500));
  return x * x;
}

Future<void> print1to3Square() async {
  for (int i = 1; i <= 3; i++) {
    final r = await square(i);
    print(r);
  }
}

Future<void> print1to3SquareParallel() async {
  List<Future<int>> squareList = [];
  for (int i = 1; i <= 3; i++) {
    squareList.add(square(i));
  }
  final result = await Future.wait(squareList);
  for (final r in result) {
    print(r);
  }
}

Future<void> main() async {
  print("start");
  final name = await fetchName();
  print(name);
  print("end");

  fetchName()
      .then((name) => (print("then 1. ${name}")))
      .catchError((e) => (print("error: ${e}")));

  final nameA = await fetchName();
  final nameB = await fetchName();
  print("Print two names serially: ${nameA} + ${nameB}");

  final nameC = fetchName();
  final nameD = fetchName();
  final results = await Future.wait([nameC, nameD]);
  print("Print two names in parallel: ${results[0]} + ${results[1]}");

  try {
    final v = await risky();
    print(v);
  } catch (e) {
    print("caught the error: $e");
  } finally {
    print("finally clause runs anytime");
  }

  try {
    final v = await slow().timeout(Duration(seconds: 1));
    print(v);
  } on TimeoutException {
    print("too slow!");
  }

  try {
    print("Exercise:");
    print(await square(3));
    print1to3Square();
    print1to3SquareParallel();
    print(await square(-3));
  } catch (e) {
    print("error: $e");
  }
}
