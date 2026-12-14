// Dart cannot modify other's class but we can use 'extension' to add methods
extension StringIsEmail on String {
  bool get isEmail => contains("@") && contains(".");
}
// caller doesn't need to import extra library

extension IntSquared on int {
  int get squared => this * this;
}

void main() {
  print("[extensions on String]");
  print("a#b.com".isEmail);
  print("test@example.com".isEmail);
  print(5.squared);
}
