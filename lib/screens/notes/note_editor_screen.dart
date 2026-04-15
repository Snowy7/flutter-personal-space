import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../models/note.dart';
import '../../providers/note_provider.dart';
import '../../services/voice_service.dart';
import '../../theme/app_colors.dart';

class NoteEditorScreen extends StatefulWidget {
  const NoteEditorScreen({super.key, required this.noteId});
  final String noteId;

  @override
  State<NoteEditorScreen> createState() => _NoteEditorScreenState();
}

class _NoteEditorScreenState extends State<NoteEditorScreen> {
  late final TextEditingController _title;
  late final TextEditingController _body;
  Note? _note;

  @override
  void initState() {
    super.initState();
    _note = context.read<NoteProvider>().byId(widget.noteId);
    _title = TextEditingController(text: _note?.title ?? '');
    _body = TextEditingController(text: _note?.body ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    VoiceService.instance.stop();
    super.dispose();
  }

  void _save() {
    final n = _note;
    if (n == null) return;
    context.read<NoteProvider>().update(n.copyWith(
          title: _title.text,
          body: _body.text,
          updatedAt: DateTime.now(),
        ));
  }

  @override
  Widget build(BuildContext context) {
    final n = _note;
    if (n == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Note')),
        body: const Center(child: Text('Note not found')),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('Note'),
        actions: [
          IconButton(
            icon: Icon(n.pinned ? LucideIcons.pinOff : LucideIcons.pin),
            onPressed: () {
              context.read<NoteProvider>().togglePin(n.id);
              setState(() => _note = _note!.copyWith(pinned: !n.pinned));
            },
          ),
          IconButton(
            icon: const Icon(LucideIcons.trash2),
            onPressed: () async {
              await context.read<NoteProvider>().remove(n.id);
              if (mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _title,
              onChanged: (_) => _save(),
              decoration: const InputDecoration(
                hintText: 'Title',
                border: InputBorder.none,
                filled: false,
              ),
              style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            if (n.kind == NoteKind.voice && n.audioPath != null)
              _AudioPlayer(path: n.audioPath!, durationMs: n.durationMs),
            Expanded(
              child: TextField(
                controller: _body,
                onChanged: (_) => _save(),
                maxLines: null,
                expands: true,
                textAlignVertical: TextAlignVertical.top,
                decoration: const InputDecoration(
                  hintText: 'Start writing…',
                  border: InputBorder.none,
                  filled: false,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AudioPlayer extends StatefulWidget {
  const _AudioPlayer({required this.path, this.durationMs});
  final String path;
  final int? durationMs;

  @override
  State<_AudioPlayer> createState() => _AudioPlayerState();
}

class _AudioPlayerState extends State<_AudioPlayer> {
  bool _playing = false;
  Duration _position = Duration.zero;
  late Duration _duration =
      Duration(milliseconds: widget.durationMs ?? 0);

  @override
  void initState() {
    super.initState();
    VoiceService.instance.state.listen((s) {
      if (!mounted) return;
      setState(() => _playing = s == PlayerState.playing);
    });
    VoiceService.instance.position.listen((p) {
      if (!mounted) return;
      setState(() => _position = p);
    });
    VoiceService.instance.duration.listen((d) {
      if (!mounted) return;
      setState(() => _duration = d);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final total = _duration.inMilliseconds == 0
        ? 1
        : _duration.inMilliseconds;
    final progress = (_position.inMilliseconds / total).clamp(0.0, 1.0);
    return Container(
      margin: const EdgeInsets.only(top: 12, bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border.all(color: cs.outline),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () async {
              if (_playing) {
                await VoiceService.instance.pause();
              } else {
                await VoiceService.instance.play(widget.path);
              }
            },
            child: Container(
              width: 44,
              height: 44,
              decoration: const BoxDecoration(
                gradient: AppColors.brandGradient,
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                _playing ? LucideIcons.pause : LucideIcons.play,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 6,
                    backgroundColor: cs.surfaceContainerHighest,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                        AppColors.brand),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${_fmt(_position)} / ${_fmt(_duration)}',
                  style: TextStyle(
                    color: cs.onSurface.withValues(alpha: 0.6),
                    fontSize: 12,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _fmt(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }
}
