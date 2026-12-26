import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/utils/ui_feedback.dart';
import '../../models/task_model.dart';
import '../../providers/schedule_provider.dart';
import '../../providers/task_provider.dart';

class HomeScreen extends StatelessWidget {
  final bool isDarkMode;
  final ValueChanged<bool> onToggleDarkMode;
  final ValueChanged<int> onNavigateTab;

  const HomeScreen({
    super.key,
    required this.isDarkMode,
    required this.onToggleDarkMode,
    required this.onNavigateTab,
  });

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 11) return 'Selamat Pagi';
    if (hour < 15) return 'Selamat Siang';
    if (hour < 18) return 'Selamat Sore';
    return 'Selamat Malam';
  }

  @override
  Widget build(BuildContext context) {
    final scheduleProvider = context.watch<ScheduleProvider>();
    final taskProvider = context.watch<TaskProvider>();
    final todaySchedules = scheduleProvider.todaySchedules;
    final urgentTasks = taskProvider.urgentTasks;
    final theme = Theme.of(context);
    final dateStr = DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(DateTime.now());

    return Scaffold(
      appBar: AppBar(
        title: const Text('CampusMate'),
        actions: [
          IconButton(
            tooltip: isDarkMode ? 'Mode Terang' : 'Mode Gelap',
            icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => onToggleDarkMode(!isDarkMode),
          ),
        ],
      ),
      body: ResponsiveContainer(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          // Sapaan & Tanggal
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.secondary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_greeting()}, Mahasiswa!',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dateStr,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _StatPill(
                        label: 'Belum Selesai',
                        value: taskProvider.incompleteCount.toString(),
                        icon: Icons.pending_actions,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _StatPill(
                        label: 'Selesai',
                        value: taskProvider.completedCount.toString(),
                        icon: Icons.check_circle_outline,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Ringkasan Hari Ini
          _SectionHeader(
            title: 'Kuliah Hari Ini',
            actionLabel: 'Lihat Jadwal',
            onAction: () => onNavigateTab(1),
          ),
          const SizedBox(height: 8),
          if (todaySchedules.isEmpty)
            _EmptyCard(
              icon: Icons.event_available,
              message: 'Tidak ada jadwal kuliah hari ini. Nikmati waktumu!',
            )
          else
            ...todaySchedules.map(
              (s) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: Container(
                    width: 6,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Color(s.colorHex),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  title: Text(
                    s.courseName,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    '${s.startTime} - ${s.endTime} • ${s.room.isEmpty ? "Ruang belum diatur" : s.room}',
                  ),
                  trailing: s.isReminderActive
                      ? Icon(
                          Icons.notifications_active,
                          size: 20,
                          color: theme.colorScheme.primary,
                        )
                      : null,
                ),
              ),
            ),
          const SizedBox(height: 20),

          // Tugas Mendesak (Maksimal 3)
          _SectionHeader(
            title: 'Tugas Mendesak',
            actionLabel: 'Semua Tugas',
            onAction: () => onNavigateTab(2),
          ),
          const SizedBox(height: 8),
          if (urgentTasks.isEmpty)
            _EmptyCard(
              icon: Icons.task_alt,
              message: 'Semua tugas sudah selesai! Kerja bagus.',
            )
          else
            ...urgentTasks.map((task) {
              final isOverdue = task.isOverdue;
              final isUrgent = task.isUrgent;
              final badgeColor = isOverdue
                  ? Colors.red
                  : isUrgent
                  ? Colors.orange
                  : theme.colorScheme.primary;

              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  leading: IconButton(
                    icon: Icon(
                      task.status == TaskStatus.inProgress
                          ? Icons.timelapse
                          : Icons.radio_button_unchecked,
                      color: badgeColor,
                    ),
                    onPressed: () {
                      taskProvider.updateTaskStatus(task.id, TaskStatus.done);
                    },
                    tooltip: 'Tandai Selesai',
                  ),
                  title: Text(
                    task.title,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    '${task.courseName} • ${DateFormat('d MMM, HH:mm', 'id_ID').format(task.deadline)}',
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: badgeColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      isOverdue
                          ? 'Terlewat'
                          : isUrgent
                          ? '< 24 Jam'
                          : task.status.label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: badgeColor,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatPill({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white, size: 22),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        TextButton(onPressed: onAction, child: Text(actionLabel)),
      ],
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final IconData icon;
  final String message;

  const _EmptyCard({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(icon, size: 32, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                message,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
