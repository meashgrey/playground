/// A tiny example library used by `bin/main.dart` and the tests.
library;

class Greeter {
  Greeter(this.name);

  final String name;

  /// Returns a greeting for [who].
  String greet(String who) => 'hello, $who! (from $name)';
}

/// Reports how many values it was given.
int count(List<Object?> values) => values.length;