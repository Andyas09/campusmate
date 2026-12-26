enum TaskStatus {
  todo,
  inProgress,
  done;

  String get label {
    switch (this) {
      case TaskStatus.todo:
        return 'Belum Dikerjakan';
      case TaskStatus.inProgress:
        return 'Sedang Dikerjakan';
      case TaskStatus.done:
        return 'Selesai';
    }
  }

  static TaskStatus fromString(String value) {
    return TaskStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => TaskStatus.todo,
    );
  }
}

class TaskModel {
  final String id;
  final String title;
  final String courseName;
  final String description;
  final DateTime deadline;
  final TaskStatus status;
  final bool isReminderActive;

  TaskModel({
    required this.id,
    required this.title,
    required this.courseName,
    required this.description,
    required this.deadline,
    this.status = TaskStatus.todo,
    this.isReminderActive = true,
  });

  bool get isOverdue =>
      status != TaskStatus.done && deadline.isBefore(DateTime.now());

  bool get isUrgent {
    if (status == TaskStatus.done) return false;
    final diff = deadline.difference(DateTime.now());
    return !diff.isNegative && diff.inHours < 24;
  }

  TaskModel copyWith({
    String? id,
    String? title,
    String? courseName,
    String? description,
    DateTime? deadline,
    TaskStatus? status,
    bool? isReminderActive,
  }) {
    return TaskModel(
      id: id ?? this.id,
      title: title ?? this.title,
      courseName: courseName ?? this.courseName,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      status: status ?? this.status,
      isReminderActive: isReminderActive ?? this.isReminderActive,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'courseName': courseName,
    'description': description,
    'deadline': deadline.toIso8601String(),
    'status': status.name,
    'isReminderActive': isReminderActive,
  };

  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id'] as String,
      title: json['title'] as String,
      courseName: json['courseName'] as String? ?? '',
      description: json['description'] as String? ?? '',
      deadline: DateTime.parse(json['deadline'] as String),
      status: TaskStatus.fromString(json['status'] as String? ?? 'todo'),
      isReminderActive: json['isReminderActive'] as bool? ?? true,
    );
  }
}
