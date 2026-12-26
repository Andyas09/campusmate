import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/ui_feedback.dart';
import '../../models/schedule_model.dart';
import '../../providers/schedule_provider.dart';

class AddEditScheduleScreen extends StatefulWidget {
  final ScheduleModel? schedule;

  const AddEditScheduleScreen({super.key, this.schedule});

  @override
  State<AddEditScheduleScreen> createState() => _AddEditScheduleScreenState();
}

class _AddEditScheduleScreenState extends State<AddEditScheduleScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _courseCtrl;
  late final TextEditingController _lecturerCtrl;
  late final TextEditingController _roomCtrl;

  late int _dayOfWeek;
  late TimeOfDay _startTime;
  late TimeOfDay _endTime;
  late int _colorHex;
  late bool _isReminderActive;
  bool _isSaving = false;

  static const _days = {
    1: 'Senin',
    2: 'Selasa',
    3: 'Rabu',
    4: 'Kamis',
    5: 'Jumat',
    6: 'Sabtu',
  };

  @override
  void initState() {
    super.initState();
    final s = widget.schedule;
    _courseCtrl = TextEditingController(text: s?.courseName ?? '');
    _lecturerCtrl = TextEditingController(text: s?.lecturer ?? '');
    _roomCtrl = TextEditingController(text: s?.room ?? '');
    _dayOfWeek = s?.dayOfWeek ?? DateTime.now().weekday.clamp(1, 6);
    _startTime = _parseTime(s?.startTime ?? '08:00');
    _endTime = _parseTime(s?.endTime ?? '10:00');
    _colorHex = s?.colorHex ?? AppTheme.courseColors.first;
    _isReminderActive = s?.isReminderActive ?? false;
  }

  TimeOfDay _parseTime(String time) {
    final parts = time.split(':');
    return TimeOfDay(
      hour: int.tryParse(parts[0]) ?? 8,
      minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
    );
  }

  String _formatTime(TimeOfDay t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  void dispose() {
    _courseCtrl.dispose();
    _lecturerCtrl.dispose();
    _roomCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime({required bool isStart}) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: isStart ? _startTime : _endTime,
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          _startTime = picked;
        } else {
          _endTime = picked;
        }
      });
    }
  }

  Future<void> _save() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;

    final startMinutes = _startTime.hour * 60 + _startTime.minute;
    final endMinutes = _endTime.hour * 60 + _endTime.minute;
    if (endMinutes <= startMinutes) {
      showErrorSnackBar(
        context,
        'Jam selesai harus lebih lambat dari jam mulai.',
      );
      return;
    }

    setState(() => _isSaving = true);
    final provider = context.read<ScheduleProvider>();

    try {
      if (widget.schedule == null) {
        await provider.addSchedule(
          courseName: _courseCtrl.text.trim(),
          lecturer: _lecturerCtrl.text.trim(),
          room: _roomCtrl.text.trim(),
          dayOfWeek: _dayOfWeek,
          startTime: _formatTime(_startTime),
          endTime: _formatTime(_endTime),
          colorHex: _colorHex,
          isReminderActive: _isReminderActive,
        );
      } else {
        await provider.updateSchedule(
          widget.schedule!.copyWith(
            courseName: _courseCtrl.text.trim(),
            lecturer: _lecturerCtrl.text.trim(),
            room: _roomCtrl.text.trim(),
            dayOfWeek: _dayOfWeek,
            startTime: _formatTime(_startTime),
            endTime: _formatTime(_endTime),
            colorHex: _colorHex,
            isReminderActive: _isReminderActive,
          ),
        );
      }
      if (mounted) {
        showSuccessSnackBar(
          context,
          widget.schedule == null
              ? 'Jadwal berhasil ditambahkan.'
              : 'Perubahan jadwal berhasil disimpan.',
        );
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        showErrorSnackBar(context, 'Gagal menyimpan jadwal. Silakan coba lagi.');
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.schedule != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Edit Jadwal' : 'Tambah Jadwal')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _courseCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Mata Kuliah *',
                prefixIcon: Icon(Icons.book_outlined),
              ),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _lecturerCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Dosen',
                prefixIcon: Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _roomCtrl,
              decoration: const InputDecoration(
                labelText: 'Ruangan / Lab',
                prefixIcon: Icon(Icons.meeting_room_outlined),
              ),
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<int>(
              initialValue: _dayOfWeek,
              decoration: const InputDecoration(
                labelText: 'Hari',
                prefixIcon: Icon(Icons.today_outlined),
              ),
              items: _days.entries
                  .map(
                    (e) => DropdownMenuItem(value: e.key, child: Text(e.value)),
                  )
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _dayOfWeek = v);
              },
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickTime(isStart: true),
                    icon: const Icon(Icons.access_time),
                    label: Text('Mulai: ${_formatTime(_startTime)}'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pickTime(isStart: false),
                    icon: const Icon(Icons.access_time_filled),
                    label: Text('Selesai: ${_formatTime(_endTime)}'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'Warna Label',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: AppTheme.courseColors.map((hex) {
                final selected = hex == _colorHex;
                return GestureDetector(
                  onTap: () => setState(() => _colorHex = hex),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundColor: Color(hex),
                    child: selected
                        ? const Icon(Icons.check, color: Colors.white, size: 18)
                        : null,
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Pengingat Kelas'),
              subtitle: const Text('Notifikasi 20 menit sebelum kelas dimulai'),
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
                    : (isEdit ? 'Simpan Perubahan' : 'Simpan Jadwal'),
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
