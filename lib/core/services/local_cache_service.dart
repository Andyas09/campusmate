import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/academic_event_model.dart';
import '../../models/note_model.dart';
import '../../models/schedule_model.dart';
import '../../models/task_model.dart';

class LocalCacheService {
  static const String _schedulesKey = 'campusmate_schedules';
  static const String _tasksKey = 'campusmate_tasks';
  static const String _notesKey = 'campusmate_notes';
  static const String _eventsKey = 'campusmate_academic_events';
  static const String _initializedKey = 'campusmate_initialized';
  static const String _darkModeKey = 'campusmate_dark_mode';

  final SharedPreferences _prefs;

  LocalCacheService(this._prefs);

  static Future<LocalCacheService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return LocalCacheService(prefs);
  }

  bool get isInitialized => _prefs.getBool(_initializedKey) ?? false;

  Future<void> markInitialized() => _prefs.setBool(_initializedKey, true);

  bool get isDarkMode => _prefs.getBool(_darkModeKey) ?? false;

  Future<void> setDarkMode(bool value) => _prefs.setBool(_darkModeKey, value);

  List<ScheduleModel> loadSchedules() =>
      _loadList(_schedulesKey, ScheduleModel.fromJson);

  Future<void> saveSchedules(List<ScheduleModel> schedules) =>
      _saveList(_schedulesKey, schedules.map((e) => e.toJson()).toList());

  List<TaskModel> loadTasks() => _loadList(_tasksKey, TaskModel.fromJson);

  Future<void> saveTasks(List<TaskModel> tasks) =>
      _saveList(_tasksKey, tasks.map((e) => e.toJson()).toList());

  List<NoteModel> loadNotes() => _loadList(_notesKey, NoteModel.fromJson);

  Future<void> saveNotes(List<NoteModel> notes) =>
      _saveList(_notesKey, notes.map((e) => e.toJson()).toList());

  List<AcademicEventModel> loadAcademicEvents() =>
      _loadList(_eventsKey, AcademicEventModel.fromJson);

  Future<void> saveAcademicEvents(List<AcademicEventModel> events) =>
      _saveList(_eventsKey, events.map((e) => e.toJson()).toList());

  List<T> _loadList<T>(
    String key,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final raw = _prefs.getString(key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((item) => fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _saveList(String key, List<Map<String, dynamic>> items) async {
    await _prefs.setString(key, jsonEncode(items));
  }
}
