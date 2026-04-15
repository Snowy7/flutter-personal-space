import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../providers/category_provider.dart';
import '../../providers/note_provider.dart';
import '../../providers/task_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/category_card.dart';
import '../../widgets/create_sheet.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/section_header.dart';
import '../../widgets/task_card.dart';
import '../chat/chat_screen.dart';
import '../notes/notes_screen.dart';
import '../tasks/search_delegate.dart';
import '../tasks/task_detail_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tasks = context.watch<TaskProvider>();
    final categories = context.watch<CategoryProvider>();
    final notes = context.watch<NoteProvider>();
    final isEmpty = tasks.all.isEmpty && notes.count == 0;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          children: [
            _TopBar().animate().fadeIn(duration: 400.ms),
            const SizedBox(height: 18),
            _Greeting(todayCount: tasks.todayCount).animate()
                .fadeIn(delay: 100.ms)
                .moveY(begin: 8, end: 0),
            const SizedBox(height: 22),
            _QuickStats(
              openTasks: tasks.openCount,
              notes: notes.count,
              done: tasks.completed.length,
            ).animate().fadeIn(delay: 150.ms).moveY(begin: 10, end: 0),
            const SizedBox(height: 22),
            if (isEmpty)
              EmptyState(
                icon: LucideIcons.sparkles,
                title: 'A fresh start',
                body:
                    'Tap + to drop your first task, note, or voice memo. Everything you add here is saved on-device.',
                action: FilledButton(
                  onPressed: () => showCreateSheet(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.brand,
                  ),
                  child: const Text('Create something'),
                ),
              )
            else ...[
              if (tasks.today.isNotEmpty) ...[
                const SectionHeader(title: 'Today'),
                for (final t in tasks.today.take(3))
                  TaskCard(
                    task: t,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => TaskDetailScreen(taskId: t.id),
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
              ],
              if (categories.all.isNotEmpty) ...[
                SectionHeader(
                  title: 'Categories',
                  action: TextButton(
                    onPressed: () {},
                    child: Text('${categories.all.length}'),
                  ),
                ),
                for (final c in categories.all.take(4))
                  CategoryCard(
                    category: c,
                    count: tasks.all.where((t) => t.label == c.name).length,
                    onStar: () => categories.toggleStar(c.id),
                  ).animate().fadeIn().moveY(begin: 6, end: 0),
                const SizedBox(height: 18),
              ],
            ],
            const SectionHeader(title: 'Shortcuts'),
            Row(
              children: [
                _Shortcut(
                  icon: LucideIcons.stickyNote,
                  label: 'Notes',
                  color: AppColors.amber,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const NotesScreen()),
                  ),
                ),
                const SizedBox(width: 12),
                _Shortcut(
                  icon: LucideIcons.messageSquare,
                  label: 'AI chat',
                  color: AppColors.purple,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ChatScreen()),
                  ),
                ),
                const SizedBox(width: 12),
                _Shortcut(
                  icon: LucideIcons.plus,
                  label: 'New',
                  color: AppColors.teal,
                  onTap: () => showCreateSheet(context),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.todayCount});
  final int todayCount;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (todayCount == 0) {
      return Text(
        'Good to see you 👋',
        style: Theme.of(context).textTheme.headlineMedium!.copyWith(
              fontWeight: FontWeight.w800,
              color: cs.onSurface,
              height: 1.15,
            ),
      );
    }
    return RichText(
      text: TextSpan(
        style: Theme.of(context).textTheme.headlineMedium!.copyWith(
              fontWeight: FontWeight.w800,
              color: cs.onSurface,
              height: 1.15,
            ),
        children: [
          const TextSpan(text: "Let's organize your\n"),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '$todayCount task${todayCount == 1 ? '' : 's'}',
                style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
              ),
            ),
          ),
          const TextSpan(text: ' today 👋'),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            gradient: AppColors.brandGradient,
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: const Icon(LucideIcons.layoutGrid,
              color: Colors.white, size: 20),
        ),
        const Spacer(),
        _RoundIconBtn(
          icon: LucideIcons.search,
          onTap: () => showSearch(
            context: context,
            delegate: TaskSearchDelegate(),
          ),
        ),
        const SizedBox(width: 8),
        _RoundIconBtn(icon: LucideIcons.bell, onTap: () {}),
      ],
    );
  }
}

class _RoundIconBtn extends StatelessWidget {
  const _RoundIconBtn({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      borderRadius: BorderRadius.circular(22),
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: cs.surface,
          border: Border.all(color: cs.outline),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Icon(icon, size: 20, color: cs.onSurface),
      ),
    );
  }
}

class _QuickStats extends StatelessWidget {
  const _QuickStats({
    required this.openTasks,
    required this.notes,
    required this.done,
  });
  final int openTasks;
  final int notes;
  final int done;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatTile(
            icon: LucideIcons.checkSquare,
            label: 'Open',
            value: '$openTasks',
            color: AppColors.brand,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatTile(
            icon: LucideIcons.stickyNote,
            label: 'Notes',
            value: '$notes',
            color: AppColors.amber,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatTile(
            icon: LucideIcons.checkCircle,
            label: 'Done',
            value: '$done',
            color: AppColors.green,
          ),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surface,
        border: Border.all(color: cs.outline),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            alignment: Alignment.center,
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: 10),
          Text(value,
              style: Theme.of(context)
                  .textTheme
                  .headlineSmall!
                  .copyWith(fontWeight: FontWeight.w800)),
          Text(
            label,
            style: TextStyle(
              color: cs.onSurface.withValues(alpha: 0.55),
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: cs.surface,
            border: Border.all(color: cs.outline),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(height: 8),
              Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
}
