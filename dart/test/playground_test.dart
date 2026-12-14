import 'package:playground/playground.dart';
import 'package:test/test.dart';

void main() {
  test('greet signs the message', () {
    final g = Greeter('tests');
    expect(g.greet('world'), 'hello, world! (from tests)');
  });

  test('count reports the number of values', () {
    expect(count([1, 2.0, 'three']), 3);
  });
}
