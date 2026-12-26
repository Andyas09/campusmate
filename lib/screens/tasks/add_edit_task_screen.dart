import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/utils/ui_feedback.dart';
import '../../models/task_model.dart';
import '../../providers/schedule_provider.dart';
import '../../providers/task_provider.dart';

class AddEditTaskScreen extends StatefulWidget {
  final TaskModel? task;

  const AddEditTaskScreen({super.key, this.task});

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _courseCtrl;
  late final TextEditingController _descCtrl;

  late DateTime _deadline;
  late TaskStatus _status;
  late bool _isReminderActive;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    _titleCtrl = TextEditingController(text: t?.title ?? '');
    _courseCtrl = TextEditingController(text: t?.courseName ?? '');
    _descCtrl = TextEditingController(text: t?.description ?? '');
    _deadline = t?.deadline ?? DateTime.now().add(const Duration(days: 1));
    _status = t?.status ?? TaskStatus.todo;
    _isReminderActive = t?.isReminderActive ?? true;
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _courseCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDeadlineDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        _deadline = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _deadline.hour,
          _deadline.minute,
        );
      });
    }
  }

  Future<void> _pickDeadlineTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deadline),
    );
    if (picked != null) {
      setState(() {
        _deadline = DateTime(
          _deadline.year,
          _deadline.month,
          _deadline.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  Future<void> _save() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final provider = context.read<TaskProvider>();

    try {
      if (widget.task == null) {
        await provider.addTask(
          title: _titleCtrl.text.trim(),
          courseName: _courseCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          deadline: _deadline,
          status: _status,
          isReminderActive: _isReminderActive,
        );
      } else {
        await provider.updateTask(
          widget.task!.copyWith(
            title: _titleCtrl.text.trim(),
            courseName: _courseCtrl.text.trim(),
            description: _descCtrl.text.trim(),
            deadline: _deadline,
            status: _status,
            isReminderActive: _isReminderActive,
          ),
        );
      }
      if (mounted) {
        showSuccessSnackBar(
          context,
          widget.task == null
              ? 'Tugas berhasil ditambahkan.'
              : 'Perubahan tugas berhasil disimpan.',
        );
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        showErrorSnackBar(context, 'Gagal menyimpan tugas. Silakan coba lagi.');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.task != null;
    final suggestedCourses = context.read<ScheduleProvider>().courseNames;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Tugas' : 'Tambah Tugas')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Judul Tugas *',
                prefixIcon: Icon(Icons.title),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _courseCtrl,
              decoration: const InputDecoration(
                labelText: 'Mata Kuliah *',
                prefixIcon: Icon(Icons.book_outlined),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
            ),
            if (suggestedCourses.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: suggestedCourses
                    .map(
                      (c) => ActionChip(
                        label: Text(c, style: const TextStyle(fontSize: 12)),
                        onPressed: () => setState(() => _courseCtrl.text = c),
                      ),
                    )
                    .toList(),
              ),
            ],
            const SizedBox(height: 14),
            TextFormField(
              controller: _descCtrl,
              decoration: const InputDecoration(
                labelText: 'Deskripsi / Catatan Tugas',
                prefixIcon: Icon(Icons.notes),
                alignLabelWithHint: true,
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDeadlineDate,
                    icon: const Icon(Icons.calendar_today),
                    label: Text(
                      DateFormat('d MMM yyyy', 'id_ID').format(_deadline),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _pickDeadlineTime,
                    icon: const Icon(Icons.access_time),
                    label: Text(DateFormat('HH:mm').format(_deadline)),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<TaskStatus>(
              initialValue: _status,
              decoration: const InputDecoration(
                labelText: 'Status Pengerjaan',
                prefixIcon: Icon(Icons.flag_outlined),
              ),
              items: TaskStatus.values
                  .map(
                    (s) => DropdownMenuItem(value: s, child: Text(s.label)),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _status = v);
              },
            ),
            const SizedBox(height: 14),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Pengingat Otomatis'),
              subtitle: const Text(
                'Notifikasi H-1 dan 2 jam sebelum deadline',
              ),
              value: _isReminderActive,
              onChanged: (v) => setState(() => _isReminderActive = v),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(
                _isSaving
                    ? 'Menyimpan...'
                    : (isEdit ? 'Simpan Perubahan' : 'Simpan Tugas'),
              ),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
