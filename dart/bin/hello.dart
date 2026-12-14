void main() {
  print("Hello from meashgrey");
  var x = 1;
  // It will infer the type of 'x' automatically and 'x' cannot be modified
  // anymore
  final finalString = "final string";
  // Only assign once and it happen at runtime
  const constString = "const string";
  // const time = DateTime.now();
  // The constructor being called isn't a const constructor.
  // Try removing 'const' from the constructor invocation.

  // Dart doesn't have concept of primitive type like int, everything in Dart is
  // object, even 'bool', 'int'.

  int testInt1 = 42;
  int testInt2 = 0xFF;
  double testDouble1 = 3.14;
  double testDouble2 = 1e9;
  num testNumber = 42;
  // num is the father class of int and double
  bool testTrue = true;
  String testString = "a normal string from hello";
  List<int> testIntArray = [1, 2, 3];
  Set<int> testIntSet = {1, 2, 3};
  Map<String, double> testMap = {"a": 3.4, "b": 1.234};

  // int n = null;
  // A value of type 'Null' can't be assigned to a variable of type 'int'.
  // Try changing the type of the variable, or casting the right-hand type to 'int'.

  int? testNullInt = null;
  var testDynamic = null; // type: dynamic

  print(x);
  print(finalString);
  print(constString);
  print(testInt1);
  print(testInt2); // 255 (notice, not 0xFF)
  print(testDouble1 * 2);
  print(testDouble2);
  print(testNumber);
  print(testTrue); // true
  print(testString);
  print(testIntArray); // [1, 2, 3]
  print(testIntSet); // {1, 2, 3}
  print(testMap); // {a: 3.4, b: 1.234}
  print(testNullInt); // null
  print(testDynamic); // null
  print(testDynamic ?? 0); // 0
  print(testDynamic?.isNegative); // null

  testDynamic = 2;
  if (testDynamic != null) {
    testDynamic++;
  }
  print(testDynamic); // 3
  print(testDynamic?.isNegative); // false

  String? testAssertName = "Ada";
  // print(testAssertName!.length); // 3
  print(testAssertName.length); // 3

  late final int testLateAssign;
  testLateAssign = 40; // 40

  print(testLateAssign);

  dynamic testExplicitDynamic = 1;
  testExplicitDynamic = "now it's a string";
  // testExplicitDynamic.noSuchMethod();
  // Unhandled exception:
  // NoSuchMethodError: Class 'String' has no instance method 'noSuchMethod' with matching arguments.
  // Receiver: "now it's a string"
  // Tried calling: noSuchMethod()
  // Found: noSuchMethod(Invocation) => dynamic
  // #0      Object.noSuchMethod (dart:core-patch/object_patch.dart:38:5)
  // #1      main (file:///home/ashgrey/Projects/playground/dart/bin/hello.dart:71:23)
  // #2      _delayEntrypointInvocation.<anonymous closure> (dart:isolate-patch/isolate_patch.dart:313:19)
  // #3      _RawReceivePort._handleMessage (dart:isolate-patch/isolate_patch.dart:192:12)
  print(testExplicitDynamic); // now it's a string
  // avoid using 'dynamic' keyword, use safer 'Object?'
  Object? testTypeCheck = 1;
  if (testTypeCheck is int) {
    print("'testTypeCheck' is integer and its value is ${testTypeCheck}");
    // 'testTypeCheck' is integer and its value is 1
  }
  if (testTypeCheck is! String) {
    print("'testTypeCheck' is not string");
    // 'testTypeCheck' is not string
  }

  Object? testArrayTypeCheck = [1, 2, 3];
  if (testArrayTypeCheck is List) {
    // now 'testArrayTypeCheck's type is List<dynamic>
    print(
      "'testArrayTypeCheck' is List and its length is ${testArrayTypeCheck.length}",
    );
    // 'testArrayTypeCheck' is List and its length is 3
  }
}
