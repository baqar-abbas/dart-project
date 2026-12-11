import 'dart:io';

import 'package:my_app/my_app.dart';

Future<void> main(List<String> arguments) async {
  exitCode = await runCommand(arguments);
}
