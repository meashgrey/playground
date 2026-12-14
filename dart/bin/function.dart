void greet({required String name, int times = 1}) {
  // {...} is named parameter, we should use name: value to assign the
  // value to parameter. 'required' parameter must be assigned when we call it and
  // it can't have a default value. Other normal parameters can have compile-time
  // constant value.
  for (var i = 0; i < times; i++) {
    print("hello, $name");
  }
}

void log(String message, [String? prefix]) {
  // use [] to wrap positional parameter and it must put at the end of parameter
  // list.
  print("${prefix ?? ''}$message");
}

void apply(List<int> xs, int Function(int) fn) {
  // int Function(int) is a function type, it receives a int parameter and will
  // return a int value.
  for (final x in xs) {
    print(fn(x));
  }
}

double area({required double width, required double height}) {
  return width * height;
}

// closure
int Function() counter() {
  var n = 0;
  // closure captures the variable n
  return () => n++;
}

void main() {
  int inlineAdd(int a, int b) => a + b;
  // => expr is the abbr of { return expr; }
  print(inlineAdd(1, 3));
  greet(name: "ada");
  greet(name: "ashgrey", times: 3);
  log("function log called", "[info] ");

  int twice(int x) => x * 2;
  final f = twice; // int Function(int x) f
  print(f(8)); // 16

  apply([1, 3, 4], twice);
  apply([1, 3, 4], (x) => x + 1);

  final c1 = counter(); // c1 is a function
  final c2 = counter();
  print("c1: ${c1()}"); // c1: 0
  print("c1: ${c1()}"); // c1: 1
  print("c2: ${c2()}"); // c2: 0
}