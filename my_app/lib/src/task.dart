class Task {
  const Task({
    required this.id,
    required this.title,
    required this.createdAt,
    this.isComplete = false,
  });

  final String id;
  final String title;
  final DateTime createdAt;
  final bool isComplete;

  Task copyWith({bool? isComplete}) {
    return Task(
      id: id,
      title: title,
      createdAt: createdAt,
      isComplete: isComplete ?? this.isComplete,
    );
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'title': title,
      'createdAt': createdAt.toIso8601String(),
      'isComplete': isComplete,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final title = json['title'];
    final createdAtValue = json['createdAt'];
    final isComplete = json['isComplete'];

    if (id is! String ||
        title is! String ||
        createdAtValue is! String ||
        isComplete is! bool) {
      throw const FormatException('Task data is missing a valid field.');
    }

    final createdAt = DateTime.tryParse(createdAtValue);
    if (createdAt == null) {
      throw const FormatException('Task data has an invalid creation date.');
    }

    return Task(
      id: id,
      title: title,
      createdAt: createdAt,
      isComplete: isComplete,
    );
  }
}
