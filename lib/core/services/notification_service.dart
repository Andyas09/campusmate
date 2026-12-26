import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../../models/schedule_model.dart';
import '../../models/task_model.dart';

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    tz.initializeTimeZones();
    try {
      // Default to Asia/Jakarta if local cannot be determined automatically
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: darwinSettings,
      macOS: darwinSettings,
    );

    try {
      await _plugin.initialize(settings: initSettings);
      await requestPermissions();
      _initialized = true;
    } catch (e) {
      debugPrint('NotificationService init skipped or failed: $e');
    }
  }

  Future<void> requestPermissions() async {
    final androidImpl = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    await androidImpl?.requestNotificationsPermission();
    await androidImpl?.requestExactAlarmsPermission();
  }

  int _taskNotifId(String taskId, int offsetIndex) {
    return (taskId.hashCode & 0x0FFFFFFF) + offsetIndex;
  }

  int _scheduleNotifId(String scheduleId) {
    return (scheduleId.hashCode & 0x0FFFFFFF) + 100000;
  }

  NotificationDetails _defaultDetails(String channelId, String channelName) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: 'Pengingat otomatis dari CampusMate',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
    );
  }

  /// Menjadwalkan pengingat H-1 (24 jam) dan 2 jam sebelum deadline tugas.
  Future<void> scheduleTaskReminder(TaskModel task) async {
    await cancelTaskReminder(task.id);
    if (!_initialized || !task.isReminderActive || task.status == TaskStatus.done) {
      return;
    }

    final now = DateTime.now();
    final oneDayBefore = task.deadline.subtract(const Duration(hours: 24));
    final twoHoursBefore = task.deadline.subtract(const Duration(hours: 2));

    if (oneDayBefore.isAfter(now)) {
      await _zonedSchedule(
        id: _taskNotifId(task.id, 1),
        title: 'Pengingat Tugas (H-1): ${task.title}',
        body: '${task.courseName} • Deadline besok!',
        scheduledDate: oneDayBefore,
        channelId: 'campusmate_tasks',
        channelName: 'Pengingat Tugas',
      );
    }

    if (twoHoursBefore.isAfter(now)) {
      await _zonedSchedule(
        id: _taskNotifId(task.id, 2),
        title: 'Tugas Segera Berakhir (2 Jam Lagi)!',
        body: '${task.title} (${task.courseName})',
        scheduledDate: twoHoursBefore,
        channelId: 'campusmate_tasks',
        channelName: 'Pengingat Tugas',
      );
    }
  }

  Future<void> cancelTaskReminder(String taskId) async {
    if (!_initialized) return;
    try {
      await _plugin.cancel(id: _taskNotifId(taskId, 1));
      await _plugin.cancel(id: _taskNotifId(taskId, 2));
    } catch (e) {
      debugPrint('Cancel task reminder error: $e');
    }
  }

  /// Menjadwalkan pengingat mingguan 20 menit sebelum kelas dimulai.
  Future<void> scheduleClassReminder(ScheduleModel schedule) async {
    await cancelClassReminder(schedule.id);
    if (!_initialized || !schedule.isReminderActive) return;

    final parts = schedule.startTime.split(':');
    if (parts.length != 2) return;
    final hour = int.tryParse(parts[0]) ?? 8;
    final minute = int.tryParse(parts[1]) ?? 0;

    final now = DateTime.now();
    var target = DateTime(now.year, now.month, now.day, hour, minute);
    while (target.weekday != schedule.dayOfWeek) {
      target = target.add(const Duration(days: 1));
    }
    var reminderTime = target.subtract(const Duration(minutes: 20));
    if (!reminderTime.isAfter(now)) {
      reminderTime = reminderTime.add(const Duration(days: 7));
    }

    try {
      await _plugin.zonedSchedule(
        id: _scheduleNotifId(schedule.id),
        title: 'Kelas Sebentar Lagi: ${schedule.courseName}',
        body:
            'Mulai pukul ${schedule.startTime} di ${schedule.room.isEmpty ? "Ruang Kuliah" : schedule.room}',
        scheduledDate: tz.TZDateTime.from(reminderTime, tz.local),
        notificationDetails: _defaultDetails(
          'campusmate_schedules',
          'Pengingat Jadwal Kuliah',
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    } catch (e) {
      debugPrint('Schedule class reminder error: $e');
    }
  }

  Future<void> cancelClassReminder(String scheduleId) async {
    if (!_initialized) return;
    try {
      await _plugin.cancel(id: _scheduleNotifId(scheduleId));
    } catch (e) {
      debugPrint('Cancel class reminder error: $e');
    }
  }

  Future<void> _zonedSchedule({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledDate,
    required String channelId,
    required String channelName,
  }) async {
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(scheduledDate, tz.local),
        notificationDetails: _defaultDetails(channelId, channelName),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint('Zoned schedule error: $e');
    }
  }
}
