(String, int) parse(String s) {
  final parts = s.split(":");
  return (parts[0], int.parse(parts[1]));
}

(T, T) minMax<T extends Comparable<T>>(List<T> xs) {
  // .. can return the type of caller [...xs] but not void
  final sorted = [...xs]..sort();
  return (sorted.first, sorted.last);
}

void main() {
  print("[record]:");
  // record is an anonymous and destructurable multiple values
  final pr = ("Ada", 30); // type of 'pr': (String, int)
  final (ps, pi) = pr;
  print("ps: $ps, pi: $pi");
  print("pr.\$1: ${pr.$1}, pr.\$2: ${pr.$2}");

  final (k, v) = parse("age: 3");
  print("$k:$v");

  final (minx, maxx) = minMax([3, 2.0, 2.1, 4.9]);
  print("$minx, $maxx");
}
