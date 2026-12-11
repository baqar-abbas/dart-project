import 'dart:io';

import 'package:my_app/my_app.dart';
import 'package:test/test.dart';

void main() {
  late Directory temporaryDirectory;
  late TaskStore store;

  setUp(() async {
    temporaryDirectory = await Directory.systemTemp.createTemp(
      'dart_task_tracker_test_',
    );
    store = TaskStore(
      filePath: '${temporaryDirectory.path}${Platform.pathSeparator}tasks.json',
    );
  });

  tearDown(() async {
    await temporaryDirectory.delete(recursive: true);
  });

  test('adds, persists, and completes a task', () async {
    final manager = TaskManager(store, clock: _fixedClock);

    final addedTask = await manager.addTask('  Practice Dart classes  ');
    expect(addedTask.title, 'Practice Dart classes');
    expect(addedTask.isComplete, isFalse);

    final nextRunManager = TaskManager(store, clock: _fixedClock);
    final completedTask = await nextRunManager.completeTask(1);
    expect(completedTask?.isComplete, isTrue);

    final savedTasks = await nextRunManager.listTasks();
    expect(savedTasks, hasLength(1));
    expect(savedTasks.single.id, addedTask.id);
    expect(savedTasks.single.isComplete, isTrue);
  });

  test('deletes a task and rejects positions that do not exist', () async {
    final manager = TaskManager(store, clock: _fixedClock);
    await manager.addTask('Write a small test');

    expect(await manager.completeTask(2), isNull);
    expect((await manager.deleteTask(1))?.title, 'Write a small test');
    expect(await manager.listTasks(), isEmpty);
  });

  test('runs CLI commands and reports invalid task numbers', () async {
    final output = StringBuffer();

    final addResult = await runCommand(
      ['add', 'Learn', 'Dart'],
      store: store,
      output: output,
      clock: _fixedClock,
    );
    expect(addResult, 0);
    expect(output.toString(), contains('Added task: Learn Dart'));

    output.clear();
    final listResult = await runCommand(['list'], store: store, output: output);
    expect(listResult, 0);
    expect(output.toString(), contains('1. [ ] Learn Dart'));

    output.clear();
    final invalidResult = await runCommand(
      ['done', 'not-a-number'],
      store: store,
      output: output,
    );
    expect(invalidResult, 64);
    expect(output.toString(), contains('positive whole number'));
  });
}

DateTime _fixedClock() => DateTime.utc(2026, 1, 1);
