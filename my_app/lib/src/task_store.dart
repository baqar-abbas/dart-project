import 'dart:convert';
import 'dart:io';

import 'task.dart';

class TaskStore {
  TaskStore({this.filePath = '.dart_tasks.json'});

  final String filePath;

  Future<List<Task>> load() async {
    final file = File(filePath);
    if (!await file.exists()) {
      return [];
    }

    final contents = await file.readAsString();
    final decoded = jsonDecode(contents);
    if (decoded is! List) {
      throw const FormatException('The task file must contain a JSON list.');
    }

    return decoded.map((item) {
      if (item is! Map<String, dynamic>) {
        throw const FormatException('The task file contains an invalid task.');
      }
      return Task.fromJson(item);
    }).toList();
  }

  Future<void> save(List<Task> tasks) async {
    final file = File(filePath);
    await file.parent.create(recursive: true);

    final json = const JsonEncoder.withIndent('  ').convert(
      tasks.map((task) => task.toJson()).toList(),
    );
    await file.writeAsString(json);
  }
}
