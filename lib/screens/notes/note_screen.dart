import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/utils/ui_feedback.dart';
import '../../providers/note_provider.dart';
import 'add_edit_note_screen.dart';

class NoteScreen extends StatelessWidget {
  const NoteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final noteProvider = context.watch<NoteProvider>();
    final notes = noteProvider.filteredNotes;
    final courses = noteProvider.availableCourses;

    return Scaffold(
      appBar: AppBar(title: const Text('Catatan Perkuliahan')),
      body: ResponsiveContainer(
        child: Column(
          children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: TextField(
              onChanged: noteProvider.setSearchQuery,
              decoration: const InputDecoration(
                hintText: 'Cari judul, isi catatan, atau mata kuliah...',
                prefixIcon: Icon(Icons.search),
              ),
            ),
          ),
          if (courses.isNotEmpty)
            SizedBox(
              height: 44,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: const Text('Semua'),
                      selected: noteProvider.courseFilter == null,
                      onSelected: (_) => noteProvider.setCourseFilter(null),
                    ),
                  ),
                  ...courses.map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(c),
                        selected: noteProvider.courseFilter == c,
                        onSelected: (_) => noteProvider.setCourseFilter(
                          noteProvider.courseFilter == c ? null : c,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Expanded(
            child: notes.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.note_alt_outlined,
                            size: 64,
                            color: Theme.of(
                              context,
                            ).colorScheme.primary.withValues(alpha: 0.5),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Belum ada catatan',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Ketuk tombol di bawah untuk mulai menulis rangkuman materi kuliah.',
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          FilledButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AddEditNoteScreen(),
                              ),
                            ),
                            icon: const Icon(Icons.add),
                            label: const Text('Buat Catatan Pertama'),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
                    itemCount: notes.length,
                    itemBuilder: (context, index) {
                      final note = notes[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(16),
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => AddEditNoteScreen(note: note),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    if (note.courseName.isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 8,
                                          vertical: 3,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .primary
                                              .withValues(alpha: 0.12),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          note.courseName,
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: Theme.of(
                                              context,
                                            ).colorScheme.primary,
                                          ),
                                        ),
                                      ),
                                    const Spacer(),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        size: 22,
                                      ),
                                      onPressed: () async {
                                        final confirmed =
                                            await confirmDeleteDialog(
                                          context,
                                          title: 'Hapus Catatan',
                                          message:
                                              'Yakin ingin menghapus catatan "${note.title}"?',
                                        );
                                        if (!confirmed || !context.mounted) {
                                          return;
                                        }
                                        try {
                                          await noteProvider.deleteNote(
                                            note.id,
                                          );
                                          if (context.mounted) {
                                            showSuccessSnackBar(
                                              context,
                                              'Catatan berhasil dihapus.',
                                            );
                                          }
                                        } catch (_) {
                                          if (context.mounted) {
                                            showErrorSnackBar(
                                              context,
                                              'Gagal menghapus catatan.',
                                            );
                                          }
                                        }
                                      },
                                      tooltip: 'Hapus Catatan',
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  note.title,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  note.content,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  'Diperbarui ${DateFormat('d MMM yyyy, HH:mm', 'id_ID').format(note.updatedAt)}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab_note',
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddEditNoteScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Catatan'),
      ),
    );
  }
}
