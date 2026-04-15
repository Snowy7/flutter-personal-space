import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../models/task.dart';
import '../../providers/task_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/create_sheet.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});
  final String taskId;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tasks = context.watch<TaskProvider>();
    final task = tasks.byId(taskId);

    if (task == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Task')),
        body: const Center(child: Text('Task not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Task'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(LucideIcons.edit3),
            onPressed: () => showCreateSheet(context, existing: task),
          ),
          IconButton(
            tooltip: 'Delete',
            onPressed: () async {
              HapticFeedback.mediumImpact();
              await tasks.remove(taskId);
              if (context.mounted) Navigator.pop(context);
            },
            icon: const Icon(LucideIcons.trash2),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (task.description.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(task.description,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        height: 1.4,
                      )),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          _Row(
            icon: LucideIcons.calendar,
            label: 'Due',
            value: task.dueAt == null
                ? 'No due date'
                : DateFormat.yMMMEd().add_jm().format(task.dueAt!),
          ),
          _Row(
            icon: LucideIcons.bell,
            label: 'Reminder',
            value: task.reminderAt == null
                ? 'None'
                : DateFormat.yMMMEd().add_jm().format(task.reminderAt!),
          ),
          _Row(
            icon: LucideIcons.flag,
            label: 'Priority',
            value: task.priority.label,
            trailing: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: task.priority.color,
                shape: BoxShape.circle,
              ),
            ),
          ),
          if (task.label != null)
            _Row(icon: LucideIcons.tag, label: 'Label', value: task.label!),
          const SizedBox(height: 22),
          ElevatedButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              tasks.toggleDone(task.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: task.done
                  ? cs.surfaceContainerHighest
                  : AppColors.brand,
              foregroundColor: task.done ? cs.onSurface : Colors.white,
            ),
            child: Text(task.done ? 'Reopen task' : 'Mark as done'),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    required this.value,
    this.trailing,
  });
  final IconData icon;
  final String label;
  final String value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: cs.outline),
        ),
        child: Row(
          children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(10),
              ),
              alignment: Alignment.center,
              child: Icon(icon, size: 18, color: cs.onSurface),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: TextStyle(
                          color: cs.onSurface.withValues(alpha: 0.55),
                          fontSize: 12)),
                  const SizedBox(height: 2),
                  Text(value,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    );
  }
}
