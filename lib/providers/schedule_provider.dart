import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../core/services/local_cache_service.dart';
import '../core/services/notification_service.dart';
import '../models/academic_event_model.dart';
import '../models/schedule_model.dart';

class ScheduleProvider extends ChangeNotifier {
  final LocalCacheService _cache;
  final NotificationService _notifications;
  final _uuid = const Uuid();

  List<ScheduleModel> _schedules = [];
  List<AcademicEventModel> _events = [];

  ScheduleProvider(this._cache, [NotificationService? notifications])
    : _notifications = notifications ?? NotificationService.instance;

  List<ScheduleModel> get schedules => List.unmodifiable(_schedules);
  List<AcademicEventModel> get events => List.unmodifiable(_events);

  List<String> get courseNames {
    final names = _schedules.map((s) => s.courseName).toSet().toList();
    names.sort();
    return names;
  }

  void load() {
    _schedules = _cache.loadSchedules();
    _events = _cache.loadAcademicEvents();
    notifyListeners();
  }

  Future<void> seedInitialData() async {
    final now = DateTime.now();
    final todayWeekday = now.weekday;
    final tomorrowWeekday = todayWeekday == 7 ? 1 : todayWeekday + 1;

    _schedules = [
      ScheduleModel(
        id: _uuid.v4(),
        courseName: 'Pemrograman Mobile',
        lecturer: 'Dr. Budi Santoso, M.Kom',
        room: 'Lab Komputer 2',
        dayOfWeek: todayWeekday,
        startTime: '08:00',
        endTime: '10:30',
        colorHex: 0xFF2563EB,
        isReminderActive: true,
      ),
      ScheduleModel(
        id: _uuid.v4(),
        courseName: 'Basis Data Lanjut',
        lecturer: 'Siti Aminah, M.T.',
        room: 'Ruang R.304',
        dayOfWeek: todayWeekday,
        startTime: '13:00',
        endTime: '15:00',
        colorHex: 0xFF059669,
        isReminderActive: false,
      ),
      ScheduleModel(
        id: _uuid.v4(),
        courseName: 'Rekayasa Perangkat Lunak',
        lecturer: 'Ahmad Fauzi, M.Sc.',
        room: 'Ruang R.201',
        dayOfWeek: tomorrowWeekday,
        startTime: '09:30',
        endTime: '12:00',
        colorHex: 0xFF4F46E5,
        isReminderActive: true,
      ),
    ];

    _events = [
      AcademicEventModel(
        id: _uuid.v4(),
        title: 'Ujian Tengah Semester (UTS)',
        date: now.add(const Duration(days: 7)),
        description: 'Periode UTS Semester Berjalan',
      ),
      AcademicEventModel(
        id: _uuid.v4(),
        title: 'Batas Pengumpulan KRS',
        date: now.add(const Duration(days: 3)),
        description: 'Pastikan seluruh mata kuliah sudah disetujui dosen wali.',
      ),
    ];

    await _cache.saveSchedules(_schedules);
    await _cache.saveAcademicEvents(_events);
    notifyListeners();
  }

  List<ScheduleModel> schedulesForDay(int dayOfWeek) {
    final list = _schedules.where((s) => s.dayOfWeek == dayOfWeek).toList();
    list.sort((a, b) => a.startTime.compareTo(b.startTime));
    return list;
  }

  List<ScheduleModel> get todaySchedules =>
      schedulesForDay(DateTime.now().weekday);

  List<AcademicEventModel> eventsForDate(DateTime date) {
    return _events.where((e) {
      return e.date.year == date.year &&
          e.date.month == date.month &&
          e.date.day == date.day;
    }).toList();
  }

  Future<void> addSchedule({
    required String courseName,
    required String lecturer,
    required String room,
    required int dayOfWeek,
    required String startTime,
    required String endTime,
    required int colorHex,
    bool isReminderActive = false,
  }) async {
    final item = ScheduleModel(
      id: _uuid.v4(),
      courseName: courseName,
      lecturer: lecturer,
      room: room,
      dayOfWeek: dayOfWeek,
      startTime: startTime,
      endTime: endTime,
      colorHex: colorHex,
      isReminderActive: isReminderActive,
    );
    _schedules.add(item);
    await _cache.saveSchedules(_schedules);
    await _notifications.scheduleClassReminder(item);
    notifyListeners();
  }

  Future<void> updateSchedule(ScheduleModel updated) async {
    final index = _schedules.indexWhere((s) => s.id == updated.id);
    if (index == -1) return;
    _schedules[index] = updated;
    await _cache.saveSchedules(_schedules);
    await _notifications.scheduleClassReminder(updated);
    notifyListeners();
  }

  Future<void> deleteSchedule(String id) async {
    _schedules.removeWhere((s) => s.id == id);
    await _cache.saveSchedules(_schedules);
    await _notifications.cancelClassReminder(id);
    notifyListeners();
  }

  Future<void> addEvent({
    required String title,
    required DateTime date,
    String description = '',
  }) async {
    final event = AcademicEventModel(
      id: _uuid.v4(),
      title: title,
      date: date,
      description: description,
    );
    _events.add(event);
    await _cache.saveAcademicEvents(_events);
    notifyListeners();
  }

  Future<void> deleteEvent(String id) async {
    _events.removeWhere((e) => e.id == id);
    await _cache.saveAcademicEvents(_events);
    notifyListeners();
  }
}
