import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/ui_feedback.dart';
import '../../models/note_model.dart';
import '../../providers/note_provider.dart';
import '../../providers/schedule_provider.dart';

class AddEditNoteScreen extends StatefulWidget {
  final NoteModel? note;

  const AddEditNoteScreen({super.key, this.note});

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends State<AddEditNoteScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _courseCtrl;
  late final TextEditingController _contentCtrl;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final n = widget.note;
    _titleCtrl = TextEditingController(text: n?.title ?? '');
    _courseCtrl = TextEditingController(text: n?.courseName ?? '');
    _contentCtrl = TextEditingController(text: n?.content ?? '');
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _courseCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final provider = context.read<NoteProvider>();

    try {
      if (widget.note == null) {
        await provider.addNote(
          title: _titleCtrl.text.trim(),
          courseName: _courseCtrl.text.trim(),
          content: _contentCtrl.text.trim(),
        );
      } else {
        await provider.updateNote(
          widget.note!.copyWith(
            title: _titleCtrl.text.trim(),
            courseName: _courseCtrl.text.trim(),
            content: _contentCtrl.text.trim(),
          ),
        );
      }
      if (mounted) {
        showSuccessSnackBar(
          context,
          widget.note == null
              ? 'Catatan berhasil ditambahkan.'
              : 'Perubahan catatan berhasil disimpan.',
        );
        Navigator.pop(context);
      }
    } catch (_) {
      if (mounted) {
        showErrorSnackBar(
          context,
          'Gagal menyimpan catatan. Silakan coba lagi.',
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.note != null;
    final suggestedCourses = context.read<ScheduleProvider>().courseNames;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Catatan' : 'Tambah Catatan'),
        actions: [
          IconButton(
            onPressed: _isSaving ? null : _save,
            icon: _isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check),
            tooltip: 'Simpan',
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Judul Catatan *',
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
              controller: _contentCtrl,
              decoration: const InputDecoration(
                labelText: 'Isi Catatan *',
                alignLabelWithHint: true,
              ),
              maxLines: 12,
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Wajib diisi' : null,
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
                    : (isEdit ? 'Simpan Perubahan' : 'Simpan Catatan'),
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
