import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/utils/ui_feedback.dart';
import '../../models/task_model.dart';
import '../../providers/task_provider.dart';
import 'add_edit_task_screen.dart';

class TaskScreen extends StatelessWidget {
  const TaskScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final taskProvider = context.watch<TaskProvider>();
    final tasks = taskProvider.filteredTasks;
    final courses = taskProvider.availableCourses;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Tugas'),
        actions: [
          if (courses.isNotEmpty)
            PopupMenuButton<String?>(
              icon: Icon(
                Icons.filter_list,
                color: taskProvider.courseFilter != null
                    ? Theme.of(context).colorScheme.primary
                    : null,
              ),
              tooltip: 'Filter Mata Kuliah',
              onSelected: (value) => taskProvider.setCourseFilter(
                value == '__ALL__' ? null : value,
              ),
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: '__ALL__',
                  child: Text('Semua Mata Kuliah'),
                ),
                const PopupMenuDivider(),
                ...courses.map(
                  (c) => PopupMenuItem(
                    value: c,
                    child: Row(
                      children: [
                        if (taskProvider.courseFilter == c)
                          const Icon(Icons.check, size: 18)
                        else
                          const SizedBox(width: 18),
                        const SizedBox(width: 8),
                        Expanded(child: Text(c)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
      body: ResponsiveContainer(
        child: Column(
          children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Semua'),
                  selected: taskProvider.statusFilter == null,
                  onSelected: (_) => taskProvider.setStatusFilter(null),
                ),
                const SizedBox(width: 8),
                ...TaskStatus.values.map(
                  (status) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(status.label),
                      selected: taskProvider.statusFilter == status,
                      onSelected: (_) => taskProvider.setStatusFilter(
                        taskProvider.statusFilter == status ? null : status,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: tasks.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.assignment_turned_in_outlined,
                            size: 64,
                            color: Theme.of(
                              context,
                            ).colorScheme.primary.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Belum ada tugas',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Ketuk tombol di bawah untuk mencatat tugas dan deadline barumu.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AddEditTaskScreen(),
                              ),
                            ),
                            icon: const Icon(Icons.add),
                            label: const Text('Tambah Tugas Pertama'),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                    itemCount: tasks.length,
                    itemBuilder: (context, index) {
                      final task = tasks[index];
                      return _TaskCard(task: task);
                    },
                  ),
          ),
        ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_task',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditTaskScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Tugas'),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final TaskModel task;

  const _TaskCard({required this.task});

  Color _statusColor(BuildContext context) {
    if (task.status == TaskStatus.done) return Colors.green;
    if (task.isOverdue) return Colors.red;
    if (task.isUrgent) return Colors.orange;
    if (task.status == TaskStatus.inProgress) {
      return Theme.of(context).colorScheme.primary;
    }
    return Colors.grey;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TaskProvider>();
    final badgeColor = _statusColor(context);
    final isDone = task.status == TaskStatus.done;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: (task.isOverdue || task.isUrgent) && !isDone
              ? badgeColor.withValues(alpha: 0.6)
              : Colors.grey.withValues(alpha: 0.2),
          width: (task.isOverdue || task.isUrgent) && !isDone ? 1.5 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => AddEditTaskScreen(task: task)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      task.title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        decoration: isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                  ),
                  PopupMenuButton<TaskStatus>(
                    tooltip: 'Ubah Status',
                    onSelected: (status) =>
                        provider.updateTaskStatus(task.id, status),
                    itemBuilder: (_) => TaskStatus.values
                        .map(
                          (s) => PopupMenuItem(
                            value: s,
                            child: Text(s.label),
                          ),
                        )
                        .toList(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: badgeColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            task.status.label,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: badgeColor,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_drop_down,
                            size: 16,
                            color: badgeColor,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (task.courseName.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  task.courseName,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
              if (task.description.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  task.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Icon(Icons.schedule, size: 16, color: badgeColor),
                  const SizedBox(width: 6),
                  Text(
                    DateFormat('EEE, d MMM yyyy • HH:mm', 'id_ID').format(
                      task.deadline,
                    ),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: badgeColor,
                    ),
                  ),
                  if (task.isOverdue) ...[
                    const SizedBox(width: 8),
                    const Text(
                      '(Terlewat)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.red,
                      ),
                    ),
                  ] else if (task.isUrgent) ...[
                    const SizedBox(width: 8),
                    const Text(
                      '(< 24 Jam)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Colors.orange,
                      ),
                    ),
                  ],
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 22),
                    onPressed: () async {
                      final confirmed = await confirmDeleteDialog(
                        context,
                        title: 'Hapus Tugas',
                        message:
                            'Yakin ingin menghapus tugas "${task.title}"?',
                      );
                      if (!confirmed || !context.mounted) return;
                      try {
                        await provider.deleteTask(task.id);
                        if (context.mounted) {
                          showSuccessSnackBar(context, 'Tugas berhasil dihapus.');
                        }
                      } catch (_) {
                        if (context.mounted) {
                          showErrorSnackBar(context, 'Gagal menghapus tugas.');
                        }
                      }
                    },
                    tooltip: 'Hapus Tugas',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
