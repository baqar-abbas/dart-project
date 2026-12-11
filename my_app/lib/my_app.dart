import 'dart:io';

import 'src/task_manager.dart';
import 'src/task_store.dart';

export 'src/task.dart';
export 'src/task_manager.dart';
export 'src/task_store.dart';

Future<int> runCommand(
  List<String> arguments, {
  TaskStore? store,
  StringSink? output,
  DateTime Function()? clock,
}) async {
  final sink = output ?? stdout;
  final manager = TaskManager(store ?? TaskStore(), clock: clock);

  if (arguments.isEmpty || arguments.first == 'help') {
    _printHelp(sink);
    return 0;
  }

  switch (arguments.first) {
    case 'add':
      final title = arguments.skip(1).join(' ').trim();
      if (title.isEmpty) {
        sink.writeln('Give your task a title.');
        sink.writeln('Usage: dart run my_app add <task title>');
        return 64;
      }

      final task = await manager.addTask(title);
      sink.writeln('Added task: ${task.title}');
      return 0;

    case 'list':
      final tasks = await manager.listTasks();
      if (tasks.isEmpty) {
        sink.writeln('No tasks yet. Add one with: dart run my_app add <task title>');
        return 0;
      }

      for (var index = 0; index < tasks.length; index++) {
        final task = tasks[index];
        final marker = task.isComplete ? 'x' : ' ';
        sink.writeln('${index + 1}. [$marker] ${task.title}');
      }
      return 0;

    case 'done':
      final position = _readPosition(arguments, sink, 'done');
      if (position == null) {
        return 64;
      }

      final task = await manager.completeTask(position);
      if (task == null) {
        sink.writeln('No task at position $position.');
        return 1;
      }
      sink.writeln('Completed: ${task.title}');
      return 0;

    case 'delete':
      final position = _readPosition(arguments, sink, 'delete');
      if (position == null) {
        return 64;
      }

      final task = await manager.deleteTask(position);
      if (task == null) {
        sink.writeln('No task at position $position.');
        return 1;
      }
      sink.writeln('Deleted: ${task.title}');
      return 0;

    default:
      sink.writeln('Unknown command: ${arguments.first}');
      _printHelp(sink);
      return 64;
  }
}

int? _readPosition(List<String> arguments, StringSink output, String command) {
  if (arguments.length != 2) {
    output.writeln('Usage: dart run my_app $command <task number>');
    return null;
  }

  final position = int.tryParse(arguments[1]);
  if (position == null || position < 1) {
    output.writeln('Task number must be a positive whole number.');
    return null;
  }

  return position;
}

void _printHelp(StringSink output) {
  output
    ..writeln('Dart Task Tracker')
    ..writeln('Usage:')
    ..writeln('  dart run my_app add <task title>')
    ..writeln('  dart run my_app list')
    ..writeln('  dart run my_app done <task number>')
    ..writeln('  dart run my_app delete <task number>')
    ..writeln('  dart run my_app help')
    ..writeln()
    ..writeln('Tasks are saved in .dart_tasks.json in the current directory.');
}
