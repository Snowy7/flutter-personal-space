import 'package:flutter/foundation.dart';

import '../models/task.dart';
import '../services/notifications.dart';
import '../services/storage.dart';

class TaskProvider extends ChangeNotifier {
  TaskProvider() {
    _load();
  }

  final List<Task> _tasks = [];
  bool _loaded = false;
  bool get loaded => _loaded;

  Future<void> _load() async {
    final raw = await Storage.instance.readList('tasks');
    _tasks
      ..clear()
      ..addAll(raw.map(Task.fromJson));
    _loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    await Storage.instance
        .writeList('tasks', _tasks.map((t) => t.toJson()).toList());
  }

  // Queries
  List<Task> get all => List.unmodifiable(_tasks);

  List<Task> get today {
    final now = DateTime.now();
    final res = _tasks.where((t) {
      final d = t.dueAt;
      if (d == null) return false;
      return d.year == now.year && d.month == now.month && d.day == now.day;
    }).toList();
    res.sort((a, b) =>
        (a.dueAt ?? DateTime(0)).compareTo(b.dueAt ?? DateTime(0)));
    return res;
  }

  List<Task> get open => _tasks.where((t) => !t.done).toList();
  List<Task> get completed => _tasks.where((t) => t.done).toList();

  int get openCount => open.length;
  int get todayCount => today.where((t) => !t.done).length;

  List<Task> onDay(DateTime day) => _tasks.where((t) {
        final d = t.dueAt;
        if (d == null) return false;
        return d.year == day.year && d.month == day.month && d.day == day.day;
      }).toList();

  Task? byId(String id) {
    for (final t in _tasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  List<Task> search(String q) {
    final query = q.trim().toLowerCase();
    if (query.isEmpty) return all;
    return _tasks.where((t) {
      return t.title.toLowerCase().contains(query) ||
          t.description.toLowerCase().contains(query) ||
          (t.label ?? '').toLowerCase().contains(query);
    }).toList();
  }

  // Mutations
  Future<void> add(Task task) async {
    _tasks.add(task);
    notifyListeners();
    await _save();
    await _reschedule(task);
  }

  Future<void> update(Task task) async {
    final idx = _tasks.indexWhere((t) => t.id == task.id);
    if (idx < 0) return;
    _tasks[idx] = task;
    notifyListeners();
    await _save();
    await _reschedule(task);
  }

  Future<void> toggleDone(String id) async {
    final idx = _tasks.indexWhere((t) => t.id == id);
    if (idx < 0) return;
    _tasks[idx].done = !_tasks[idx].done;
    notifyListeners();
    await _save();
    if (_tasks[idx].done) {
      await Notifications.instance.cancel(_tasks[idx].notificationId);
    } else {
      await _reschedule(_tasks[idx]);
    }
  }

  Future<void> remove(String id) async {
    final task = byId(id);
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
    await _save();
    if (task != null) {
      await Notifications.instance.cancel(task.notificationId);
    }
  }

  Future<void> _reschedule(Task t) async {
    await Notifications.instance.cancel(t.notificationId);
    if (t.done) return;
    final when = t.reminderAt ?? t.dueAt;
    if (when == null) return;
    await Notifications.instance.schedule(
      id: t.notificationId,
      title: t.title,
      body: t.description.isEmpty ? 'Reminder' : t.description,
      at: when,
    );
  }
}
