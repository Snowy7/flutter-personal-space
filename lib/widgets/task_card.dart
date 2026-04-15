import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/task.dart';
import '../providers/task_provider.dart';
import '../theme/app_colors.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({super.key, required this.task, this.onTap});
  final Task task;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: cs.outline),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _Badge(color: task.priority.color),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      task.title,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium!
                          .copyWith(
                            fontWeight: FontWeight.w700,
                            decoration: task.done
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                    ),
                  ),
                  if (task.label != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: cs.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        task.label!,
                        style: TextStyle(
                          fontSize: 11,
                          color: cs.onSurface.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
              if (task.description.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  task.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: cs.onSurface.withValues(alpha: 0.65),
                    fontSize: 13,
                  ),
                ),
              ],
              if (task.location != null) ...[
                const SizedBox(height: 8),
                Row(children: [
                  Icon(LucideIcons.mapPin,
                      size: 14,
                      color: cs.onSurface.withValues(alpha: 0.55)),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      task.location!,
                      style: TextStyle(
                          color: cs.onSurface.withValues(alpha: 0.65),
                          fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ]),
              ],
              if (task.dueAt != null || task.reminderAt != null) ...[
                const SizedBox(height: 6),
                Row(children: [
                  Icon(task.reminderAt != null ? LucideIcons.bell : LucideIcons.clock,
                      size: 14,
                      color: cs.onSurface.withValues(alpha: 0.55)),
                  const SizedBox(width: 4),
                  Text(
                    DateFormat.MMMd().add_jm().format(
                        (task.reminderAt ?? task.dueAt)!),
                    style: TextStyle(
                      color: cs.onSurface.withValues(alpha: 0.65),
                      fontSize: 12,
                    ),
                  ),
                ]),
              ],
              const SizedBox(height: 12),
              _DragToComplete(task: task),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.color});
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(10),
        ),
        alignment: Alignment.center,
        child: Icon(LucideIcons.flag, size: 18, color: color),
      );
}

class _DragToComplete extends StatefulWidget {
  const _DragToComplete({required this.task});
  final Task task;

  @override
  State<_DragToComplete> createState() => _DragToCompleteState();
}

class _DragToCompleteState extends State<_DragToComplete> {
  double _drag = 0.0;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final done = widget.task.done;
    return LayoutBuilder(builder: (ctx, c) {
      final width = c.maxWidth;
      final handleX = (_drag * (width - 52)).clamp(0.0, width - 52);
      return Stack(
        children: [
          Container(
            height: 48,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: done
                    ? [AppColors.green, AppColors.green]
                    : [AppColors.brand, AppColors.brandDark],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            alignment: Alignment.center,
            child: Text(
              done ? 'Completed — tap to reopen' : 'Drag to mark done',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Positioned.fill(
            child: GestureDetector(
              onTap: done
                  ? () {
                      HapticFeedback.lightImpact();
                      context.read<TaskProvider>().toggleDone(widget.task.id);
                    }
                  : null,
              behavior: HitTestBehavior.translucent,
            ),
          ),
          if (!done)
            Positioned(
              left: handleX + 2,
              top: 2,
              child: GestureDetector(
                onHorizontalDragUpdate: (d) {
                  setState(() {
                    _drag =
                        (_drag + d.delta.dx / (width - 52)).clamp(0.0, 1.0);
                  });
                  if (_drag >= 1.0) {
                    HapticFeedback.lightImpact();
                  }
                },
                onHorizontalDragEnd: (_) {
                  if (_drag > 0.7) {
                    HapticFeedback.mediumImpact();
                    context.read<TaskProvider>().toggleDone(widget.task.id);
                  }
                  setState(() => _drag = 0);
                },
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: cs.surface,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: const Icon(LucideIcons.chevronRight,
                      color: AppColors.brand),
                ),
              ),
            ),
        ],
      );
    });
  }
}
