import 'package:campusmate/core/services/local_cache_service.dart';
import 'package:campusmate/core/theme/app_theme.dart';
import 'package:campusmate/main.dart';
import 'package:campusmate/models/task_model.dart';
import 'package:campusmate/providers/note_provider.dart';
import 'package:campusmate/providers/schedule_provider.dart';
import 'package:campusmate/providers/task_provider.dart';
import 'package:campusmate/screens/notes/add_edit_note_screen.dart';
import 'package:campusmate/screens/schedule/add_edit_schedule_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID', null);
  });

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Happy Path: LocalCacheService & Providers persist CRUD data', () async {
    final cache = await LocalCacheService.create();
    final scheduleProvider = ScheduleProvider(cache);
    final taskProvider = TaskProvider(cache);
    final noteProvider = NoteProvider(cache);

    await scheduleProvider.addSchedule(
      courseName: 'Algoritma',
      lecturer: 'Dr. Andi',
      room: 'R.101',
      dayOfWeek: 1,
      startTime: '08:00',
      endTime: '10:00',
      colorHex: 0xFF2563EB,
    );
    await taskProvider.addTask(
      title: 'Tugas 1',
      courseName: 'Algoritma',
      description: 'Kerjakan soal sorting',
      deadline: DateTime.now().add(const Duration(days: 1)),
    );
    await noteProvider.addNote(
      title: 'Catatan Merge Sort',
      courseName: 'Algoritma',
      content: 'Kompleksitas waktu O(n log n)',
    );

    final reloadedSchedule = ScheduleProvider(cache)..load();
    final reloadedTask = TaskProvider(cache)..load();
    final reloadedNote = NoteProvider(cache)..load();

    expect(reloadedSchedule.schedules.length, 1);
    expect(reloadedSchedule.schedules.first.courseName, 'Algoritma');

    expect(reloadedTask.allTasks.length, 1);
    expect(reloadedTask.allTasks.first.title, 'Tugas 1');
    expect(reloadedTask.allTasks.first.status, TaskStatus.todo);

    expect(reloadedNote.allNotes.length, 1);
    expect(reloadedNote.allNotes.first.title, 'Catatan Merge Sort');

    // Update & Filter
    await reloadedTask.updateTaskStatus(
      reloadedTask.allTasks.first.id,
      TaskStatus.done,
    );
    expect(reloadedTask.completedCount, 1);
    expect(reloadedTask.incompleteCount, 0);

    reloadedNote.setSearchQuery('merge');
    expect(reloadedNote.filteredNotes.length, 1);
    reloadedNote.setSearchQuery('tidak-ada');
    expect(reloadedNote.filteredNotes, isEmpty);
  });

  testWidgets('Happy Path: CampusMateApp renders 4 navigation tabs', (
    tester,
  ) async {
    final cache = await LocalCacheService.create();
    final scheduleProvider = ScheduleProvider(cache);
    final taskProvider = TaskProvider(cache);
    final noteProvider = NoteProvider(cache);
    await scheduleProvider.seedInitialData();
    await taskProvider.seedInitialData();
    await noteProvider.seedInitialData();

    await tester.pumpWidget(
      CampusMateApp(
        cache: cache,
        scheduleProvider: scheduleProvider,
        taskProvider: taskProvider,
        noteProvider: noteProvider,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('CampusMate'), findsOneWidget);
    expect(find.text('Beranda'), findsOneWidget);
    expect(find.text('Jadwal'), findsOneWidget);
    expect(find.text('Tugas'), findsOneWidget);
    expect(find.text('Catatan'), findsOneWidget);

    await tester.tap(find.text('Tugas'));
    await tester.pumpAndSettle();
    expect(find.text('Daftar Tugas'), findsOneWidget);

    await tester.tap(find.text('Catatan'));
    await tester.pumpAndSettle();
    expect(find.text('Catatan Perkuliahan'), findsOneWidget);
  });

  testWidgets('Negative Testing: Empty state CTA & form validation work', (
    tester,
  ) async {
    final cache = await LocalCacheService.create();
    final scheduleProvider = ScheduleProvider(cache);
    final taskProvider = TaskProvider(cache);
    final noteProvider = NoteProvider(cache);

    await tester.pumpWidget(
      CampusMateApp(
        cache: cache,
        scheduleProvider: scheduleProvider,
        taskProvider: taskProvider,
        noteProvider: noteProvider,
      ),
    );
    await tester.pumpAndSettle();

    // Empty state CTA on Tugas tab
    await tester.tap(find.text('Tugas'));
    await tester.pumpAndSettle();
    expect(find.text('Tambah Tugas Pertama'), findsOneWidget);

    // Open AddEditTaskScreen and submit empty form
    await tester.tap(find.text('Tambah Tugas Pertama'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Simpan Tugas'));
    await tester.tap(find.text('Simpan Tugas'));
    await tester.pumpAndSettle();
    expect(find.text('Wajib diisi'), findsNWidgets(2));
    expect(taskProvider.allTasks, isEmpty);
  });

  testWidgets('Negative Testing: Schedule & Note form validation', (
    tester,
  ) async {
    final cache = await LocalCacheService.create();
    final scheduleProvider = ScheduleProvider(cache);
    final noteProvider = NoteProvider(cache);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: scheduleProvider),
          ChangeNotifierProvider.value(value: noteProvider),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const AddEditScheduleScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Simpan Jadwal'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan Jadwal'));
    await tester.pumpAndSettle();
    expect(find.text('Wajib diisi'), findsOneWidget);
    expect(scheduleProvider.schedules, isEmpty);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: scheduleProvider),
          ChangeNotifierProvider.value(value: noteProvider),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          home: const AddEditNoteScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Simpan Catatan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan Catatan'));
    await tester.pumpAndSettle();
    expect(find.text('Wajib diisi'), findsNWidgets(3));
    expect(noteProvider.allNotes, isEmpty);
  });
}
