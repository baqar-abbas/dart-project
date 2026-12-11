# Dart Task Tracker

A small command-line task tracker for practicing Dart. It saves tasks in
`.dart_tasks.json` in the directory where you run the commands, so tasks are
still there the next time you launch the app.

## Run it

Open a terminal in the `my_app` directory and run:

```powershell
dart pub get
dart run
```

Running without a command displays the help. Add a task, show your tasks,
complete one, or delete one:

```powershell
dart run my_app add "Practice Dart collections"
dart run my_app add "Write a unit test"
dart run my_app list
dart run my_app done 1
dart run my_app delete 2
dart run my_app list
```

Task numbers are the positions shown by `list`. The JSON data file is created
when you add your first task. Delete `.dart_tasks.json` if you want to reset
your practice data.

## Where to learn from the code

1. **`bin/my_app.dart` — program entry point.** Dart calls `main` first.
   `List<String> arguments` receives the words typed after `dart run`, and
   `await` lets the program finish its asynchronous work before it exits.
2. **`lib/my_app.dart` — command-line interface.** `runCommand` checks the
   command and its arguments, calls the task manager, and prints results.
   Its optional store/output/clock parameters also make it easy to test
   without touching your real task file or terminal.
3. **`lib/src/task.dart` — data model.** `Task` groups related values into a
   class. `toJson` and `fromJson` convert between a Dart object and JSON data;
   `copyWith` makes a changed copy while keeping the other values.
4. **`lib/src/task_store.dart` — persistence.** `Future`, `async`, and `await`
   are used for file operations. JSON lets the app save a list of tasks and
   load it back on the next run. Invalid saved data raises a clear format error.
5. **`lib/src/task_manager.dart` — task behavior.** This class owns the
   operations for adding, completing, deleting, and listing tasks. Its
   `TaskStore` dependency keeps file handling separate from task rules.
6. **`test/my_app_test.dart` — automated checks.** The tests use a temporary
   file and a fixed clock, so they are repeatable and do not alter your actual
   task list.

## Test and analyze

From the `my_app` directory:

```powershell
dart test
dart analyze
```

## Try extending it

- Add a `dueDate` field and include it in JSON serialization.
- Add a `clear` command to remove every task.
- Add a `pending` filter to only show unfinished tasks.
- Add a test before each feature, then run `dart test` again.
