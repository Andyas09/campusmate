import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../core/services/local_cache_service.dart';
import '../models/note_model.dart';

class NoteProvider extends ChangeNotifier {
  final LocalCacheService _cache;
  final _uuid = const Uuid();

  List<NoteModel> _notes = [];
  String _searchQuery = '';
  String? _courseFilter;

  NoteProvider(this._cache);

  List<NoteModel> get allNotes => List.unmodifiable(_notes);
  String get searchQuery => _searchQuery;
  String? get courseFilter => _courseFilter;

  List<NoteModel> get filteredNotes {
    final query = _searchQuery.trim().toLowerCase();
    final list = _notes.where((note) {
      if (_courseFilter != null &&
          _courseFilter!.isNotEmpty &&
          note.courseName != _courseFilter) {
        return false;
      }
      if (query.isNotEmpty) {
        final matchesTitle = note.title.toLowerCase().contains(query);
        final matchesContent = note.content.toLowerCase().contains(query);
        final matchesCourse = note.courseName.toLowerCase().contains(query);
        return matchesTitle || matchesContent || matchesCourse;
      }
      return true;
    }).toList();
    list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return list;
  }

  List<String> get availableCourses {
    final courses = _notes
        .map((n) => n.courseName)
        .where((c) => c.isNotEmpty)
        .toSet()
        .toList();
    courses.sort();
    return courses;
  }

  void load() {
    _notes = _cache.loadNotes();
    notifyListeners();
  }

  Future<void> seedInitialData() async {
    final now = DateTime.now();
    _notes = [
      NoteModel(
        id: _uuid.v4(),
        title: 'State Management dengan Provider',
        courseName: 'Pemrograman Mobile',
        content:
            'ChangeNotifier digunakan untuk memberi tahu widget saat data berubah. '
            'Gunakan context.watch<T>() di dalam build dan context.read<T>() di callback.',
        createdAt: now.subtract(const Duration(days: 2)),
        updatedAt: now.subtract(const Duration(hours: 5)),
      ),
      NoteModel(
        id: _uuid.v4(),
        title: 'Indeks dan Optimasi Query SQL',
        courseName: 'Basis Data Lanjut',
        content:
            'B-Tree index mempercepat operasi WHERE dan JOIN pada kolom ber-kardinalitas tinggi. '
            'Hindari terlalu banyak index pada tabel dengan intensitas INSERT tinggi.',
        createdAt: now.subtract(const Duration(days: 4)),
        updatedAt: now.subtract(const Duration(days: 1)),
      ),
    ];
    await _cache.saveNotes(_notes);
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCourseFilter(String? course) {
    _courseFilter = course;
    notifyListeners();
  }

  Future<void> addNote({
    required String title,
    required String courseName,
    required String content,
  }) async {
    final now = DateTime.now();
    final note = NoteModel(
      id: _uuid.v4(),
      title: title,
      courseName: courseName,
      content: content,
      createdAt: now,
      updatedAt: now,
    );
    _notes.add(note);
    await _cache.saveNotes(_notes);
    notifyListeners();
  }

  Future<void> updateNote(NoteModel updated) async {
    final index = _notes.indexWhere((n) => n.id == updated.id);
    if (index == -1) return;
    _notes[index] = updated.copyWith(updatedAt: DateTime.now());
    await _cache.saveNotes(_notes);
    notifyListeners();
  }

  Future<void> deleteNote(String id) async {
    _notes.removeWhere((n) => n.id == id);
    await _cache.saveNotes(_notes);
    notifyListeners();
  }
}
