import 'package:uuid/uuid.dart';

enum NoteKind { text, voice }

class Note {
  Note({
    String? id,
    this.title = '',
    required this.body,
    this.kind = NoteKind.text,
    this.audioPath,
    this.durationMs,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.pinned = false,
    this.colorHex,
  })  : id = id ?? const Uuid().v4(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  final String id;
  String title;
  String body;
  NoteKind kind;
  String? audioPath;
  int? durationMs;
  DateTime createdAt;
  DateTime updatedAt;
  bool pinned;
  String? colorHex;

  Note copyWith({
    String? title,
    String? body,
    NoteKind? kind,
    String? audioPath,
    int? durationMs,
    DateTime? updatedAt,
    bool? pinned,
    String? colorHex,
  }) =>
      Note(
        id: id,
        title: title ?? this.title,
        body: body ?? this.body,
        kind: kind ?? this.kind,
        audioPath: audioPath ?? this.audioPath,
        durationMs: durationMs ?? this.durationMs,
        createdAt: createdAt,
        updatedAt: updatedAt ?? DateTime.now(),
        pinned: pinned ?? this.pinned,
        colorHex: colorHex ?? this.colorHex,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'kind': kind.index,
        'audioPath': audioPath,
        'durationMs': durationMs,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'pinned': pinned,
        'colorHex': colorHex,
      };

  factory Note.fromJson(Map<String, dynamic> j) => Note(
        id: j['id'] as String,
        title: j['title'] as String? ?? '',
        body: j['body'] as String? ?? '',
        kind: NoteKind.values[(j['kind'] as int?) ?? 0],
        audioPath: j['audioPath'] as String?,
        durationMs: j['durationMs'] as int?,
        createdAt: DateTime.parse(j['createdAt'] as String),
        updatedAt: DateTime.parse(j['updatedAt'] as String),
        pinned: j['pinned'] as bool? ?? false,
        colorHex: j['colorHex'] as String?,
      );
}
