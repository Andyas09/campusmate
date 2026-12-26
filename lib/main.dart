import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'core/services/local_cache_service.dart';
import 'core/services/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'providers/note_provider.dart';
import 'providers/schedule_provider.dart';
import 'providers/task_provider.dart';
import 'screens/main_navigation.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('id_ID', null);

  final cache = await LocalCacheService.create();
  await NotificationService.instance.init();

  final scheduleProvider = ScheduleProvider(cache);
  final taskProvider = TaskProvider(cache);
  final noteProvider = NoteProvider(cache);

  if (!cache.isInitialized) {
    await scheduleProvider.seedInitialData();
    await taskProvider.seedInitialData();
    await noteProvider.seedInitialData();
    await cache.markInitialized();
  } else {
    scheduleProvider.load();
    taskProvider.load();
    noteProvider.load();
  }

  runApp(
    CampusMateApp(
      cache: cache,
      scheduleProvider: scheduleProvider,
      taskProvider: taskProvider,
      noteProvider: noteProvider,
    ),
  );
}

class CampusMateApp extends StatefulWidget {
  final LocalCacheService cache;
  final ScheduleProvider scheduleProvider;
  final TaskProvider taskProvider;
  final NoteProvider noteProvider;

  const CampusMateApp({
    super.key,
    required this.cache,
    required this.scheduleProvider,
    required this.taskProvider,
    required this.noteProvider,
  });

  @override
  State<CampusMateApp> createState() => _CampusMateAppState();
}

class _CampusMateAppState extends State<CampusMateApp> {
  late bool _isDarkMode;

  @override
  void initState() {
    super.initState();
    _isDarkMode = widget.cache.isDarkMode;
  }

  Future<void> _toggleDarkMode(bool value) async {
    setState(() => _isDarkMode = value);
    await widget.cache.setDarkMode(value);
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: widget.scheduleProvider),
        ChangeNotifierProvider.value(value: widget.taskProvider),
        ChangeNotifierProvider.value(value: widget.noteProvider),
      ],
      child: MaterialApp(
        title: 'CampusMate',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
        home: MainNavigation(
          isDarkMode: _isDarkMode,
          onToggleDarkMode: _toggleDarkMode,
        ),
      ),
    );
  }
}
