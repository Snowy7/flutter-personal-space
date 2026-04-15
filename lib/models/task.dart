import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

enum TaskPriority { none, low, medium, high }

extension TaskPriorityX on TaskPriority {
  String get label => switch (this) {
        TaskPriority.none => 'None',
        TaskPriority.low => 'Low',
        TaskPriority.medium => 'Medium',
        TaskPriority.high => 'High',
      };

  Color get color => switch (this) {
        TaskPriority.none => const Color(0xFF9CA3AF),
        TaskPriority.low => const Color(0xFF35C38F),
        TaskPriority.medium => const Color(0xFFFFB946),
        TaskPriority.high => const Color(0xFFFF5A5F),
      };
}

class Task {
  Task({
    String? id,
    required this.title,
    this.description = '',
    this.dueAt,
    this.reminderAt,
    this.priority = TaskPriority.none,
    this.categoryId,
    this.label,
    this.done = false,
    this.location,
    DateTime? createdAt,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now();

  final String id;
  String title;
  String description;
  DateTime? dueAt;
  DateTime? reminderAt;
  TaskPriority priority;
  String? categoryId;
  String? label;
  bool done;
  String? location;
  final DateTime createdAt;

  /// Stable hash used as the notification id.
  int get notificationId => id.hashCode & 0x7fffffff;

  Task copyWith({
    String? title,
    String? description,
    DateTime? dueAt,
    bool clearDue = false,
    DateTime? reminderAt,
    bool clearReminder = false,
    TaskPriority? priority,
    String? categoryId,
    String? label,
    bool? done,
    String? location,
  }) =>
      Task(
        id: id,
        title: title ?? this.title,
        description: description ?? this.description,
        dueAt: clearDue ? null : (dueAt ?? this.dueAt),
        reminderAt: clearReminder ? null : (reminderAt ?? this.reminderAt),
        priority: priority ?? this.priority,
        categoryId: categoryId ?? this.categoryId,
        label: label ?? this.label,
        done: done ?? this.done,
        location: location ?? this.location,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'dueAt': dueAt?.toIso8601String(),
        'reminderAt': reminderAt?.toIso8601String(),
        'priority': priority.index,
        'categoryId': categoryId,
        'label': label,
        'done': done,
        'location': location,
        'createdAt': createdAt.toIso8601String(),
      };

  factory Task.fromJson(Map<String, dynamic> j) => Task(
        id: j['id'] as String,
        title: j['title'] as String,
        description: j['description'] as String? ?? '',
        dueAt: _parse(j['dueAt']),
        reminderAt: _parse(j['reminderAt']),
        priority: TaskPriority.values[(j['priority'] as int?) ?? 0],
        categoryId: j['categoryId'] as String?,
        label: j['label'] as String?,
        done: j['done'] as bool? ?? false,
        location: j['location'] as String?,
        createdAt: _parse(j['createdAt']) ?? DateTime.now(),
      );

  static DateTime? _parse(dynamic v) {
    if (v is String && v.isNotEmpty) return DateTime.tryParse(v);
    return null;
  }
}
