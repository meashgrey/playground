import 'dart:io';

import 'package:playground/mixin.dart';

class Animal {
  final String name;
  Animal(this.name);

  String sound() => "...";
  @override
  String toString() => "Animal($name)";
}

class Dog extends Animal {
  // Dart doesn't have multiple inheritance, you cannot use A extends B, C ...
  Dog(super.name);

  @override
  String sound() => "woof";
}

abstract class Shape {
  double area(); // with no implementation
  // abstract class cannot be instantiated, it can be only inherited
}

class Square extends Shape {
  final double side;
  Square(this.side);

  @override
  double area() => side * side;
}

class Logger {
  void log(String message) => print(message);
}

class FileLogger implements Logger {
  // implements can only access function signature of method, 'FileLogger' cannot
  // inherit the implementations. In Dart, any class can be implemented for its
  // interface
  @override
  void log(String message) async {
    final file = File("log.txt");
    await file.writeAsString("[info] hello\n");
  }
}

// class TerminalLogger extends PureLogger {}
// The class 'PureLogger' can't be extended outside of its library because it's an interface class.
class ConsoleLogger implements PureLogger {
  @override
  void log(String message) => print(message);
}

mixin Swimmable {
  void swim() => print("swimming");
}

mixin Flyable {
  void fly() => print("flying");
}

class Duck extends Animal with Swimmable, Flyable {
  // 'with' can use multiple 'mixin', 'mixin' can have fields and methods.
  // Their relationship is more like 'can-do', "duck can fly", "duck can swim"
  Duck(super.name);

  // mixins are applied in linear order, if multiple mixins define a method with
  // the same signature, the rightmost mixin overrides the methods of the mixins
  // applied before it.
}

void main() {
  final dog1 = Dog("peter");
  print(dog1.name); // peter
  print(dog1.sound()); // woof
  print(dog1.toString()); // Animal(peter)

  final duck1 = Duck("donald");
  duck1.swim();
  duck1.fly();
}
