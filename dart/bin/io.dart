import 'dart:io';

Future<void> main() async {
  final file = File("input.txt");
  if (!await file.exists()) {
    print("missing file input.txt");
    return;
  }

  final content = await file.readAsString();
  print(content);

  await File("output.txt").writeAsString("hello\n");
}
