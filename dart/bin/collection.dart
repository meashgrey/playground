void main() {
  var variableArray = [1, 2, 3];
  final finalArray = List<int>.filled(4, 0);
  const constArray = [1, 2, 3];

  variableArray.add(333);
  // constArray.add(1);
  // finalArray.add(1);
  // Unhandled exception:
  // Unsupported operation: Cannot add to an unmodifiable list
  // #0      UnmodifiableListMixin.add (dart:_internal/list.dart:112:5)
  // #1      main (file:///home/ashgrey/Projects/playground/dart/bin/collection.dart:7:14)
  // #2      _delayEntrypointInvocation.<anonymous closure> (dart:isolate-patch/isolate_patch.dart:313:19)
  // #3      _RawReceivePort._handleMessage (dart:isolate-patch/isolate_patch.dart:192:12)

  print(variableArray); // [1, 2, 3, 333]
  print(finalArray); // [0, 0, 0, 0]
  print(constArray); // [1, 2, 3]

  variableArray.addAll([1, 0]);
  print(variableArray); // [1, 2, 3, 333, 1, 0], add at the end of array
  variableArray.insert(0, -1);
  // insert(int index, int element)
  print(variableArray); // [-1, 1, 2, 3, 333, 1, 0]
  variableArray.remove(333);
  print(variableArray); // [-1, 1, 2, 3, 1, 0]
  variableArray.removeAt(0);
  print(variableArray); // [1, 2, 3, 1, 0]
  // variableArray.removeAt(-1);
  // Unhandled exception:
  // RangeError (length): Invalid value: Not in inclusive range 0..4: -1
  // #0      List.[] (dart:core-patch/growable_array.dart)
  // #1      List.removeAt (dart:core-patch/growable_array.dart:23:22)
  // #2      main (file:///home/ashgrey/Projects/playground/dart/bin/collection.dart:29:17)
  // #3      _delayEntrypointInvocation.<anonymous closure> (dart:isolate-patch/isolate_patch.dart:313:19)
  // #4      _RawReceivePort._handleMessage (dart:isolate-patch/isolate_patch.dart:192:12)
  print(variableArray.length); // 5
  print("${variableArray.first} ${variableArray.last}"); // 1 0
  print(variableArray.contains(0)); // true
  print(variableArray.indexOf(1)); // 0
  print(variableArray.lastIndexOf(1)); // 3

  print(constArray.map((e) => e * 2).toList()); // [2, 4, 6]
  print(constArray.where((element) => (element.isOdd)).toList()); // [1, 3]
  // map and where method will return lazy iterator, we should use
  // toList method to convert them to List
  print(constArray.fold<int>(0, (sum, x) => sum + x)); // 6
  print(
    constArray.fold<String>("", (sum, x) => sum + x.toString() + ","),
  ); // 1,2,3,
  // T fold<T>(T initialValue, T combine(T previousValue, E element)) {
  //   var value = initialValue;
  //   for (E element in this) value = combine(value, element);
  //   return value;
  // }
  print(constArray.any((element) => (element > 2))); // true
  print(constArray.every((element) => (element > 1))); // false
  print(constArray.reduce((value, element) => (value + element))); // 6
  // 'fold<T>' needs the initial value, reduces use array's first element
  // as its initial value.

  final sortArray = [3, 4, 2, 6];
  sortArray.sort();
  print(sortArray); // [2, 3, 4, 6]
  sortArray.sort((a, b) => b - a);
  print(sortArray); // [6, 4, 3, 2]

  final subSlice = sortArray.sublist(0, 2);
  print(subSlice); // [6, 4]
  final copySlice = [...subSlice];
  print(copySlice); // [6, 4]

  final firstThree = sortArray.take(3).toList();
  print(firstThree); // [6, 4, 3]

  var variableSet = {1, 2, 3};
  variableSet.add(2);
  print(variableSet); // {1, 2, 3}
  variableSet.add(4);
  print(variableSet); // {1, 2, 3, 4}
  print(variableSet.length); // 4
  print(variableSet.contains(2)); // true
  print(variableSet.containsAll({1, 3})); // true

  final unique = finalArray.toSet();
  print(unique); // {0}
  print(unique.union({1, 2}).toList()); // [0, 1, 2]
  print(variableSet.intersection({2, 3, 5}).toList()); // [2, 3]
  print(variableSet.difference({2}).toList()); // [1, 3, 4]

  var variableMap = {"a": 1, "b": 2};
  variableMap["c"] = 3;
  print(variableMap["z"]); // null
  print(variableMap["c"]); // 3
  print(variableMap.containsKey("a")); // true
  print(variableMap.containsValue(2)); // true
  print(variableMap.keys.toList()); // [a, b, c]
  print(variableMap.values.toList()); // [1, 2, 3]

  for (final entry in variableMap.entries) {
    print("variableMap: ${entry.key} <-> ${entry.value}");
  }

  // we should explicitly annotate the type
  var emptyArray = <int>[];
  var emptySet = <String>{};
  var emptyMap = <String, int>{};
  emptyArray.add(1);
  emptySet.add("not empty");
  emptyMap.addAll({"id": 1});

  var exercise1 = [3, 1, 2, 3, 1];
  var exercise1RmDuplicated = exercise1.toSet().toList();
  exercise1RmDuplicated.sort();
  print(exercise1RmDuplicated);

  var exercise2 = List<int>.generate(10, (index) => index + 1);
  var exercise2Processed = exercise2
      .where((element) => (element.isEven))
      .map((e) => e * e)
      .toList();
  print(exercise2Processed);
}
