// generic class
class Box<T> {
  final T value;
  Box(this.value);

  T get() => value;
}

// generic function
T first<T>(List<T> xs) {
  if (xs.isEmpty) {
    throw StateError("empty");
  }
  return xs.first;
}

// generic constraints, f-bounds
class ComparableBox<T extends Comparable<T>> {
  final T value;
  ComparableBox(this.value);

  bool greaterThan(T other) => value.compareTo(other) > 0;
}

class Pair<A, B> {
  final A first;
  final B second;
  Pair(this.first, this.second);

  Pair<B, A> swap() => Pair(second, first);
}

T? firstOrNull<T>(List<T> xs) => xs.isEmpty ? null : xs.first;

void main() {
  print("[generic class]");
  final genericA = Box<int>(43);
  print(genericA.get());

  print("[generic function]");
  // notice, Dart doesn't have an union type, so the inferred type is List<Object>
  final xs = [1, "str"];
  // Object? Function(List<Object?>)
  print(first(xs));

  final genericB = ComparableBox<String>("ab");
  print(genericB.greaterThan("aa")); // true

  print("[runtime type information]");
  // type information is reserved in JIT runtime
  print(xs is List<String>); // false
  print(xs is List<Object>); // true

  print("[multiple generic parameters]:");
  final p = Pair<String, int>("id", 12);
  print("${p.first}: ${p.second}");
  final ps = p.swap();
  print("swap: ${ps.first} (first) <- ${ps.second} (second)");

  print("[nullable first element of list]:");
  print(firstOrNull([]));
}
