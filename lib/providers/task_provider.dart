import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../core/services/local_cache_service.dart';
import '../core/services/notification_service.dart';
import '../models/task_model.dart';

class TaskProvider extends ChangeNotifier {
  final LocalCacheService _cache;
  final NotificationService _notifications;
  final _uuid = const Uuid();

  List<TaskModel> _tasks = [];
  TaskStatus? _statusFilter;
  String? _courseFilter;

  TaskProvider(this._cache, [NotificationService? notifications])
    : _notifications = notifications ?? NotificationService.instance;

  List<TaskModel> get allTasks => List.unmodifiable(_tasks);
  TaskStatus? get statusFilter => _statusFilter;
  String? get courseFilter => _courseFilter;

  List<TaskModel> get filteredTasks {
    final list = _tasks.where((t) {
      if (_statusFilter != null && t.status != _statusFilter) return false;
      if (_courseFilter != null &&
          _courseFilter!.isNotEmpty &&
          t.courseName != _courseFilter) {
        return false;
      }
      return true;
    }).toList();
    list.sort((a, b) => a.deadline.compareTo(b.deadline));
    return list;
  }

  List<TaskModel> get urgentTasks {
    final incomplete = _tasks
        .where((t) => t.status != TaskStatus.done)
        .toList()
      ..sort((a, b) => a.deadline.compareTo(b.deadline));
    return incomplete.take(3).toList();
  }

  int get completedCount =>
      _tasks.where((t) => t.status == TaskStatus.done).length;

  int get incompleteCount =>
      _tasks.where((t) => t.status != TaskStatus.done).length;

  List<String> get availableCourses {
    final courses = _tasks
        .map((t) => t.courseName)
        .where((c) => c.isNotEmpty)
        .toSet()
        .toList();
    courses.sort();
    return courses;
  }

  List<TaskModel> tasksForDate(DateTime date) {
    return _tasks.where((t) {
      return t.deadline.year == date.year &&
          t.deadline.month == date.month &&
          t.deadline.day == date.day;
    }).toList();
  }

  void load() {
    _tasks = _cache.loadTasks();
    notifyListeners();
  }

  Future<void> seedInitialData() async {
    final now = DateTime.now();
    _tasks = [
      TaskModel(
        id: _uuid.v4(),
        title: 'Implementasi UI Flutter',
        courseName: 'Pemrograman Mobile',
        description: 'Buat halaman dashboard dan integrasikan Provider.',
        deadline: now.add(const Duration(hours: 18)),
        status: TaskStatus.inProgress,
        isReminderActive: true,
      ),
      TaskModel(
        id: _uuid.v4(),
        title: 'Normalisasi Skema ERD',
        courseName: 'Basis Data Lanjut',
        description: 'Selesaikan hingga bentuk normal ke-3 (3NF).',
        deadline: now.add(const Duration(days: 2)),
        status: TaskStatus.todo,
        isReminderActive: true,
      ),
      TaskModel(
        id: _uuid.v4(),
        title: 'Review Dokumen SRS',
        courseName: 'Rekayasa Perangkat Lunak',
        description: 'Periksa use case diagram dan kebutuhan non-fungsional.',
        deadline: now.subtract(const Duration(days: 1)),
        status: TaskStatus.done,
        isReminderActive: false,
      ),
    ];
    await _cache.saveTasks(_tasks);
    notifyListeners();
  }

  void setStatusFilter(TaskStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setCourseFilter(String? course) {
    _courseFilter = course;
    notifyListeners();
  }

  Future<void> addTask({
    required String title,
    required String courseName,
    required String description,
    required DateTime deadline,
    TaskStatus status = TaskStatus.todo,
    bool isReminderActive = true,
  }) async {
    final task = TaskModel(
      id: _uuid.v4(),
      title: title,
      courseName: courseName,
      description: description,
      deadline: deadline,
      status: status,
      isReminderActive: isReminderActive,
    );
    _tasks.add(task);
    await _cache.saveTasks(_tasks);
    await _notifications.scheduleTaskReminder(task);
    notifyListeners();
  }

  Future<void> updateTask(TaskModel updated) async {
    final index = _tasks.indexWhere((t) => t.id == updated.id);
    if (index == -1) return;
    _tasks[index] = updated;
    await _cache.saveTasks(_tasks);
    if (updated.status == TaskStatus.done || !updated.isReminderActive) {
      await _notifications.cancelTaskReminder(updated.id);
    } else {
      await _notifications.scheduleTaskReminder(updated);
    }
    notifyListeners();
  }

  Future<void> updateTaskStatus(String id, TaskStatus status) async {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index == -1) return;
    final updated = _tasks[index].copyWith(status: status);
    await updateTask(updated);
  }

  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((t) => t.id == id);
    await _cache.saveTasks(_tasks);
    await _notifications.cancelTaskReminder(id);
    notifyListeners();
  }
}
