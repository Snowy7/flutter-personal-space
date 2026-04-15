import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../models/note.dart';
import '../theme/app_colors.dart';

class NoteCard extends StatelessWidget {
  const NoteCard({super.key, required this.note, this.onTap, this.onPin});
  final Note note;
  final VoidCallback? onTap;
  final VoidCallback? onPin;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isVoice = note.kind == NoteKind.voice;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cs.surface,
          border: Border.all(color: cs.outline),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: (isVoice ? AppColors.purple : AppColors.amber)
                        .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    isVoice ? LucideIcons.mic : LucideIcons.stickyNote,
                    size: 14,
                    color: isVoice ? AppColors.purple : AppColors.amber,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    note.title.isEmpty ? 'Untitled' : note.title,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  padding: EdgeInsets.zero,
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints(),
                  onPressed: onPin,
                  icon: Icon(
                    note.pinned ? LucideIcons.pin : LucideIcons.pinOff,
                    size: 16,
                    color: note.pinned
                        ? Theme.of(context).colorScheme.primary
                        : cs.onSurface.withValues(alpha: 0.4),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: isVoice
                  ? _VoicePreview(durationMs: note.durationMs)
                  : Text(
                      note.body,
                      maxLines: 5,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        color: cs.onSurface.withValues(alpha: 0.75),
                        height: 1.4,
                      ),
                    ),
            ),
            const SizedBox(height: 6),
            Text(
              DateFormat.MMMd().add_jm().format(note.updatedAt),
              style: TextStyle(
                fontSize: 11,
                color: cs.onSurface.withValues(alpha: 0.45),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VoicePreview extends StatelessWidget {
  const _VoicePreview({this.durationMs});
  final int? durationMs;

  @override
  Widget build(BuildContext context) {
    final d = Duration(milliseconds: durationMs ?? 0);
    final label = '${d.inMinutes.toString().padLeft(2, '0')}:'
        '${(d.inSeconds % 60).toString().padLeft(2, '0')}';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(LucideIcons.play,
            size: 18, color: AppColors.purple.withValues(alpha: 0.8)),
        const SizedBox(width: 6),
        Text(label,
            style: TextStyle(
              color: AppColors.purple.withValues(alpha: 0.9),
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            )),
      ],
    );
  }
}
