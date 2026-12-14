import 'dart:math';

class Point1 {
  double x = 0;
  double y = 0;
  // field are public by default, there is no 'private' keyword, in practice, we
  // use _xxx to represent private field. But it can be still accessed in this file,
  // cannot be accessed in other libraries or files.
  double _private = 0;

  double distance() => sqrt(x * x + y * y);
}

class Point2 {
  final double x;
  final double y;

  double distance() => sqrt(x * x + y * y);

  Point2(
    this.x,
    this.y,
  ); // simplified, it will assign the parameters to fields automatically
}

class Rectangle {
  final double width, height;
  late final double area;

  Rectangle(this.width, this.height);

  // It can access 'this'
  void computeArea() => area = width * height;
}

class User {
  final String name;
  // this is a private named constructor function. It cannot be accessed from outside.
  User._(this.name);

  // factory constructor. We cannot use 'this' in factory constructor, so it must
  // return an instance implicitly, that's why we use '_' as a private named
  // constructor function to help this factory constructor.
  factory User([String? name]) {
    if (name == null || name.isEmpty) {
      return User._("anonymous");
    }
    return User._(name);
  }
}

class Circle {
  double radius;
  Circle(this.radius);

  // 'get' annotated function (getter) can be accessed by .getter and return value
  double get area => pi * radius * radius;
  // 'set' annotated function (setter) can be assigned by .setter and call this
  // function
  void set diameter(double d) => radius = d / 2;
}

class Animal {
  final String name;
  Animal(this.name);

  String sound() => "...";
}

class Dog extends Animal {
  Dog(super.name);
  @override
  String sound() => "woof";
}

class Email {
  final String address;
  Email._(this.address);

  factory Email(String raw) {
    if (!raw.contains("@")) {
      return Email._("email@example.com");
    }
    return Email._(raw);
  }
}

void main() {
  final p1 = Point1();
  // no constructor function defined
  p1.x = 3;
  p1.y = 4;
  print(p1.distance);
  // Closure: () => double from Function 'distance':.
  print(p1.distance()); // 5.0
  print(p1._private); // 0.0

  final p2 = Point2(1, 3);
  print(p2.distance()); // 3.1622776601683795

  final user1 = User();
  final user2 = User("Peter");
  print("user1: ${user1.name}"); // anonymous
  print("user2: ${user2.name}"); // Peter

  final circle1 = Circle(3.0);
  print(circle1.area); // 28.274333882308138
  circle1.diameter = 4.0;
  print(circle1.radius); // 2.0

  final dog1 = Dog("puppy");
  print(dog1.sound()); // woof
}
