import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../core/utils/ui_feedback.dart';
import '../../models/schedule_model.dart';
import '../../providers/schedule_provider.dart';
import '../../providers/task_provider.dart';
import 'add_edit_schedule_screen.dart';

class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  bool _showCalendar = false;
  DateTime _focusedDay = DateTime.now();
  DateTime _selectedDay = DateTime.now();

  static const _dayNames = {
    1: 'Senin',
    2: 'Selasa',
    3: 'Rabu',
    4: 'Kamis',
    5: 'Jumat',
    6: 'Sabtu',
  };

  @override
  Widget build(BuildContext context) {
    final scheduleProvider = context.watch<ScheduleProvider>();
    final taskProvider = context.watch<TaskProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Jadwal & Kalender'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(
                  value: false,
                  icon: Icon(Icons.view_week_outlined, size: 18),
                  label: Text('Mingguan'),
                ),
                ButtonSegment(
                  value: true,
                  icon: Icon(Icons.calendar_month_outlined, size: 18),
                  label: Text('Kalender'),
                ),
              ],
              selected: {_showCalendar},
              onSelectionChanged: (val) {
                setState(() => _showCalendar = val.first);
              },
              showSelectedIcon: false,
            ),
          ),
        ],
      ),
      body: ResponsiveContainer(
        child: _showCalendar
            ? _buildCalendarView(context, scheduleProvider, taskProvider)
            : _buildWeeklyView(context, scheduleProvider),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_schedule',
        onPressed: () {
          if (_showCalendar) {
            _showAddEventDialog(context, scheduleProvider);
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const AddEditScheduleScreen(),
              ),
            );
          }
        },
        icon: const Icon(Icons.add),
        label: Text(_showCalendar ? 'Agenda' : 'Jadwal'),
      ),
    );
  }

  Widget _buildWeeklyView(
    BuildContext context,
    ScheduleProvider scheduleProvider,
  ) {
    if (scheduleProvider.schedules.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 64,
                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
              ),
              const SizedBox(height: 16),
              const Text(
                'Belum ada jadwal kuliah',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              const Text(
                'Ketuk tombol di bawah untuk menambahkan jadwal perkuliahanmu.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AddEditScheduleScreen(),
                  ),
                ),
                icon: const Icon(Icons.add),
                label: const Text('Tambah Jadwal Pertama'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      itemCount: _dayNames.length,
      itemBuilder: (context, index) {
        final day = index + 1;
        final daySchedules = scheduleProvider.schedulesForDay(day);
        final isToday = DateTime.now().weekday == day;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  Text(
                    _dayNames[day]!,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: isToday
                          ? Theme.of(context).colorScheme.primary
                          : null,
                    ),
                  ),
                  if (isToday) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'Hari Ini',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (daySchedules.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  'Tidak ada kelas',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Colors.grey,
                  ),
                ),
              )
            else
              ...daySchedules.map(
                (item) => _ScheduleCard(
                  schedule: item,
                  onEdit: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AddEditScheduleScreen(schedule: item),
                    ),
                  ),
                  onDelete: () async {
                    final confirmed = await confirmDeleteDialog(
                      context,
                      title: 'Hapus Jadwal',
                      message:
                          'Yakin ingin menghapus jadwal "${item.courseName}"?',
                    );
                    if (!confirmed || !context.mounted) return;
                    try {
                      await scheduleProvider.deleteSchedule(item.id);
                      if (context.mounted) {
                        showSuccessSnackBar(context, 'Jadwal berhasil dihapus.');
                      }
                    } catch (_) {
                      if (context.mounted) {
                        showErrorSnackBar(context, 'Gagal menghapus jadwal.');
                      }
                    }
                  },
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildCalendarView(
    BuildContext context,
    ScheduleProvider scheduleProvider,
    TaskProvider taskProvider,
  ) {
    final selectedEvents = scheduleProvider.eventsForDate(_selectedDay);
    final selectedTasks = taskProvider.tasksForDate(_selectedDay);

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
      children: [
        Card(
          child: TableCalendar(
            locale: 'id_ID',
            firstDay: DateTime.utc(2020, 1, 1),
            lastDay: DateTime.utc(2035, 12, 31),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
            },
            eventLoader: (day) {
              final events = scheduleProvider.eventsForDate(day);
              final tasks = taskProvider.tasksForDate(day);
              return [...events, ...tasks];
            },
            calendarStyle: CalendarStyle(
              todayDecoration: BoxDecoration(
                color: Theme.of(
                  context,
                ).colorScheme.primary.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
              selectedDecoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
              ),
              markerDecoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondary,
                shape: BoxShape.circle,
              ),
            ),
            headerStyle: const HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Agenda ${DateFormat('d MMMM yyyy', 'id_ID').format(_selectedDay)}',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        if (selectedEvents.isEmpty && selectedTasks.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Tidak ada agenda akademik atau deadline pada tanggal ini.'),
            ),
          ),
        ...selectedEvents.map(
          (e) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Theme.of(
                  context,
                ).colorScheme.secondary.withValues(alpha: 0.15),
                child: Icon(
                  Icons.event,
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ),
              title: Text(
                e.title,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: e.description.isNotEmpty ? Text(e.description) : null,
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  final confirmed = await confirmDeleteDialog(
                    context,
                    title: 'Hapus Agenda',
                    message: 'Yakin ingin menghapus agenda "${e.title}"?',
                  );
                  if (!confirmed || !context.mounted) return;
                  await scheduleProvider.deleteEvent(e.id);
                  if (context.mounted) {
                    showSuccessSnackBar(context, 'Agenda berhasil dihapus.');
                  }
                },
                tooltip: 'Hapus Agenda',
              ),
            ),
          ),
        ),
        ...selectedTasks.map(
          (t) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.orange.withValues(alpha: 0.15),
                child: const Icon(Icons.assignment_late, color: Colors.orange),
              ),
              title: Text(
                'Deadline: ${t.title}',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                '${t.courseName} • ${DateFormat('HH:mm').format(t.deadline)}',
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showAddEventDialog(
    BuildContext context,
    ScheduleProvider provider,
  ) async {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    var isSaving = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Tambah Agenda Akademik'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Judul Agenda (mis. UTS, Libur) *',
                  ),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Judul agenda wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: descCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Keterangan (opsional)',
                  ),
                  maxLines: 2,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: isSaving
                  ? null
                  : () async {
                      if (!formKey.currentState!.validate()) return;
                      setDialogState(() => isSaving = true);
                      try {
                        await provider.addEvent(
                          title: titleCtrl.text.trim(),
                          date: _selectedDay,
                          description: descCtrl.text.trim(),
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                        if (context.mounted) {
                          showSuccessSnackBar(
                            context,
                            'Agenda akademik berhasil ditambahkan.',
                          );
                        }
                      } catch (_) {
                        setDialogState(() => isSaving = false);
                        if (context.mounted) {
                          showErrorSnackBar(
                            context,
                            'Gagal menyimpan agenda akademik.',
                          );
                        }
                      }
                    },
              child: Text(isSaving ? 'Menyimpan...' : 'Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  final ScheduleModel schedule;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _ScheduleCard({
    required this.schedule,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 6,
                height: 54,
                decoration: BoxDecoration(
                  color: Color(schedule.colorHex),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      schedule.courseName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${schedule.startTime} - ${schedule.endTime} • ${schedule.room.isEmpty ? "Ruang -" : schedule.room}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (schedule.lecturer.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        schedule.lecturer,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
              if (schedule.isReminderActive)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Icon(
                    Icons.notifications_active,
                    size: 18,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: onDelete,
                tooltip: 'Hapus Jadwal',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
