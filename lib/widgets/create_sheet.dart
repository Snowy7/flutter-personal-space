import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../models/note.dart';
import '../models/task.dart';
import '../providers/note_provider.dart';
import '../providers/task_provider.dart';
import '../services/notifications.dart';
import '../theme/app_colors.dart';
import 'chips.dart';
import 'voice_recorder.dart';

enum _CreateMode { task, note, voice }

/// Opens the create sheet. Pass [existing] to edit an existing task instead.
Future<void> showCreateSheet(BuildContext context, {Task? existing}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (_) => CreateSheet(existing: existing),
  );
}

class CreateSheet extends StatefulWidget {
  const CreateSheet({super.key, this.existing});
  final Task? existing;

  @override
  State<CreateSheet> createState() => _CreateSheetState();
}

class _CreateSheetState extends State<CreateSheet> {
  late _CreateMode _mode = _CreateMode.task;
  final _titleCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  DateTime? _dueAt;
  DateTime? _reminderAt;
  TaskPriority _priority = TaskPriority.none;
  String? _label;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _titleCtrl.text = e.title;
      _descCtrl.text = e.description;
      _dueAt = e.dueAt;
      _reminderAt = e.reminderAt;
      _priority = e.priority;
      _label = e.label;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<DateTime?> _pickDateTime(DateTime? initial) async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365 * 5)),
      initialDate: initial ?? now,
    );
    if (date == null) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial ?? now),
    );
    if (time == null) {
      return DateTime(date.year, date.month, date.day, 9, 0);
    }
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _pickDue() async {
    final d = await _pickDateTime(_dueAt);
    if (d != null) setState(() => _dueAt = d);
  }

  Future<void> _pickReminder() async {
    final d = await _pickDateTime(_reminderAt ?? _dueAt);
    if (d != null) {
      await Notifications.instance.requestPermissions();
      setState(() => _reminderAt = d);
    }
  }

  Future<void> _submitTask() async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) return;
    HapticFeedback.lightImpact();

    final existing = widget.existing;
    if (existing != null) {
      await context.read<TaskProvider>().update(existing.copyWith(
            title: title,
            description: _descCtrl.text.trim(),
            dueAt: _dueAt,
            clearDue: _dueAt == null,
            reminderAt: _reminderAt,
            clearReminder: _reminderAt == null,
            priority: _priority,
            label: _label,
          ));
    } else {
      await context.read<TaskProvider>().add(Task(
            title: title,
            description: _descCtrl.text.trim(),
            dueAt: _dueAt,
            reminderAt: _reminderAt,
            priority: _priority,
            label: _label,
          ));
    }
    if (mounted) Navigator.pop(context);
  }

  Future<void> _submitNote() async {
    final title = _titleCtrl.text.trim();
    final body = _descCtrl.text.trim();
    if (title.isEmpty && body.isEmpty) return;
    HapticFeedback.lightImpact();
    await context.read<NoteProvider>().add(Note(
          title: title.isEmpty ? body.split('\n').first : title,
          body: body,
        ));
    if (mounted) Navigator.pop(context);
  }

  Future<void> _submitVoice(String audioPath, Duration duration) async {
    HapticFeedback.lightImpact();
    final title = _titleCtrl.text.trim().isEmpty
        ? 'Voice note — ${DateFormat.jm().format(DateTime.now())}'
        : _titleCtrl.text.trim();
    await context.read<NoteProvider>().add(Note(
          title: title,
          body: '',
          kind: NoteKind.voice,
          audioPath: audioPath,
          durationMs: duration.inMilliseconds,
        ));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final bottom = MediaQuery.viewInsetsOf(context).bottom;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: bottom),
      child: Container(
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  margin: const EdgeInsets.only(top: 4, bottom: 14),
                  decoration: BoxDecoration(
                    color: cs.outline,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              if (widget.existing == null)
                _TabBar(
                  mode: _mode,
                  onChanged: (m) => setState(() => _mode = m),
                )
              else
                Text('Edit task',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge!
                        .copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 22),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: _buildBody(),
              ),
              const SizedBox(height: 20),
              if (_mode != _CreateMode.voice)
                ElevatedButton(
                  onPressed: _mode == _CreateMode.task ? _submitTask : _submitNote,
                  child: Text(widget.existing != null ? 'Save changes' : 'Create'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody() {
    if (_mode == _CreateMode.voice) {
      return Padding(
        key: const ValueKey('voice'),
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: VoiceRecorder(
          onComplete: _submitVoice,
          onError: (e) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(e)));
          },
        ),
      );
    }

    final isTask = _mode == _CreateMode.task;
    return Column(
      key: ValueKey(_mode),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(isTask ? 'Task title' : 'Note title', style: _labelStyle(context)),
        const SizedBox(height: 8),
        TextField(
          controller: _titleCtrl,
          autofocus: true,
          decoration: InputDecoration(
            hintText: isTask ? 'I want to…' : 'Title',
          ),
        ),
        const SizedBox(height: 16),
        Text(isTask ? 'Description' : 'Body', style: _labelStyle(context)),
        const SizedBox(height: 8),
        TextField(
          controller: _descCtrl,
          maxLines: isTask ? 2 : 5,
          decoration: InputDecoration(
            hintText: isTask ? 'Optional details' : 'Start writing…',
          ),
        ),
        if (isTask) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlineChip(
                icon: LucideIcons.calendar,
                label: _dueAt == null
                    ? 'Due date'
                    : DateFormat.MMMd().add_jm().format(_dueAt!),
                onTap: _pickDue,
                active: _dueAt != null,
              ),
              OutlineChip(
                icon: LucideIcons.bell,
                label: _reminderAt == null
                    ? 'Reminder'
                    : DateFormat.MMMd().add_jm().format(_reminderAt!),
                onTap: _pickReminder,
                active: _reminderAt != null,
              ),
              OutlineChip(
                icon: LucideIcons.tag,
                label: _label ?? 'Label',
                onTap: _pickLabel,
                active: _label != null,
              ),
              OutlineChip(
                icon: LucideIcons.flag,
                label: _priority == TaskPriority.none
                    ? 'Priority'
                    : _priority.label,
                onTap: _pickPriority,
                active: _priority != TaskPriority.none,
                color: _priority == TaskPriority.none ? null : _priority.color,
              ),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _pickLabel() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final l in const [
                'Inbox',
                'Work',
                'Personal',
                'Finance',
                'Home',
                'Errand'
              ])
                ListTile(
                  leading: const Icon(LucideIcons.tag),
                  title: Text(l),
                  onTap: () => Navigator.pop(context, l),
                ),
              if (_label != null)
                ListTile(
                  leading: const Icon(LucideIcons.x),
                  title: const Text('Remove label'),
                  onTap: () => Navigator.pop(context, ''),
                ),
            ],
          ),
        ),
      ),
    );
    if (result == null) return;
    setState(() => _label = result.isEmpty ? null : result);
  }

  Future<void> _pickPriority() async {
    final p = await showModalBottomSheet<TaskPriority>(
      context: context,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final p in TaskPriority.values)
                ListTile(
                  leading: Icon(LucideIcons.flag, color: p.color),
                  title: Text(p.label),
                  onTap: () => Navigator.pop(context, p),
                ),
            ],
          ),
        ),
      ),
    );
    if (p != null) setState(() => _priority = p);
  }

  TextStyle _labelStyle(BuildContext context) => Theme.of(context)
      .textTheme
      .titleMedium!
      .copyWith(fontWeight: FontWeight.w700);
}

class _TabBar extends StatelessWidget {
  const _TabBar({required this.mode, required this.onChanged});
  final _CreateMode mode;
  final ValueChanged<_CreateMode> onChanged;

  @override
  Widget build(BuildContext context) {
    Widget pill(IconData icon, String label, _CreateMode m) {
      final active = mode == m;
      return GestureDetector(
        onTap: () => onChanged(m),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: active
                ? AppColors.brand
                : Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: active
                  ? AppColors.brand
                  : Theme.of(context).colorScheme.outline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon,
                  size: 16,
                  color: active
                      ? Colors.white
                      : Theme.of(context).colorScheme.onSurface),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                    color: active
                        ? Colors.white
                        : Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  )),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        pill(LucideIcons.fileText, 'Task', _CreateMode.task),
        const SizedBox(width: 8),
        pill(LucideIcons.stickyNote, 'Note', _CreateMode.note),
        const SizedBox(width: 8),
        pill(LucideIcons.mic, 'Voice', _CreateMode.voice),
      ],
    );
  }
}
