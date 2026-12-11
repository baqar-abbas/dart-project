import 'task.dart';
import 'task_store.dart';

class TaskManager {
  TaskManager(this.store, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final TaskStore store;
  final DateTime Function() _clock;

  Future<List<Task>> listTasks() => store.load();

  Future<Task> addTask(String title) async {
    final normalizedTitle = title.trim();
    if (normalizedTitle.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Must not be empty.');
    }

    final tasks = await store.load();
    final createdAt = _clock();
    var idValue = createdAt.microsecondsSinceEpoch;
    while (tasks.any((task) => task.id == idValue.toString())) {
      idValue++;
    }

    final task = Task(
      id: idValue.toString(),
      title: normalizedTitle,
      createdAt: createdAt,
    );
    await store.save([...tasks, task]);
    return task;
  }

  Future<Task?> completeTask(int position) async {
    final tasks = await store.load();
    if (!_isValidPosition(position, tasks)) {
      return null;
    }

    final task = tasks[position - 1].copyWith(isComplete: true);
    tasks[position - 1] = task;
    await store.save(tasks);
    return task;
  }

  Future<Task?> deleteTask(int position) async {
    final tasks = await store.load();
    if (!_isValidPosition(position, tasks)) {
      return null;
    }

    final deletedTask = tasks.removeAt(position - 1);
    await store.save(tasks);
    return deletedTask;
  }

  bool _isValidPosition(int position, List<Task> tasks) {
    return position >= 1 && position <= tasks.length;
  }
}
