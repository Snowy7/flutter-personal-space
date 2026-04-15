import 'package:flutter/foundation.dart';

import '../models/note.dart';
import '../services/storage.dart';
import '../services/voice_service.dart';

class NoteProvider extends ChangeNotifier {
  NoteProvider() {
    _load();
  }

  final List<Note> _notes = [];
  bool _loaded = false;
  bool get loaded => _loaded;

  Future<void> _load() async {
    final raw = await Storage.instance.readList('notes');
    _notes
      ..clear()
      ..addAll(raw.map(Note.fromJson));
    _loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    await Storage.instance
        .writeList('notes', _notes.map((n) => n.toJson()).toList());
  }

  List<Note> get all {
    final sorted = [..._notes];
    sorted.sort((a, b) {
      if (a.pinned != b.pinned) return a.pinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return sorted;
  }

  int get count => _notes.length;

  List<Note> search(String q) {
    final query = q.trim().toLowerCase();
    if (query.isEmpty) return all;
    return all.where((n) =>
        n.title.toLowerCase().contains(query) ||
        n.body.toLowerCase().contains(query)).toList();
  }

  Note? byId(String id) {
    for (final n in _notes) {
      if (n.id == id) return n;
    }
    return null;
  }

  Future<void> add(Note n) async {
    _notes.add(n);
    notifyListeners();
    await _save();
  }

  Future<void> update(Note n) async {
    final idx = _notes.indexWhere((x) => x.id == n.id);
    if (idx < 0) return;
    _notes[idx] = n;
    notifyListeners();
    await _save();
  }

  Future<void> togglePin(String id) async {
    final idx = _notes.indexWhere((n) => n.id == id);
    if (idx < 0) return;
    _notes[idx].pinned = !_notes[idx].pinned;
    notifyListeners();
    await _save();
  }

  Future<void> remove(String id) async {
    final n = byId(id);
    _notes.removeWhere((x) => x.id == id);
    notifyListeners();
    await _save();
    if (n?.audioPath != null) {
      await VoiceService.instance.delete(n!.audioPath!);
    }
  }
}
