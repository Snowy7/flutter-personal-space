import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../providers/chat_provider.dart';
import '../../providers/note_provider.dart';
import '../../providers/task_provider.dart';
import '../../providers/theme_provider.dart';
import '../../services/ai_service.dart';
import '../../services/notifications.dart';
import '../../theme/app_colors.dart';
import '../notes/notes_screen.dart';
import '../settings/api_key_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeProvider>();
    final tasks = context.watch<TaskProvider>();
    final notes = context.watch<NoteProvider>();
    final completed = tasks.completed.length;
    final total = tasks.all.length;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: AppColors.brand.withValues(alpha: 0.15),
                  child: const Text('Y',
                      style: TextStyle(
                        color: AppColors.brand,
                        fontWeight: FontWeight.w800,
                        fontSize: 22,
                      )),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('You',
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge!
                              .copyWith(fontWeight: FontWeight.w800)),
                      Text(
                        total == 0
                            ? 'Nothing planned yet — start fresh'
                            : '$completed of $total tasks done',
                        style: TextStyle(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (total > 0) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Progress',
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700)),
                    const SizedBox(height: 8),
                    Text(
                      '${((completed / total) * 100).round()}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: completed / total,
                        minHeight: 8,
                        backgroundColor:
                            Colors.white.withValues(alpha: 0.3),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                            Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 18),
            const _SectionHeader(title: 'Preferences'),
            _Tile(
              icon: LucideIcons.moon,
              title: 'Dark mode',
              trailing: Switch(
                value: theme.mode == ThemeMode.dark,
                onChanged: (v) =>
                    theme.set(v ? ThemeMode.dark : ThemeMode.light),
              ),
            ),
            _Tile(
              icon: LucideIcons.monitor,
              title: 'Follow system theme',
              subtitle:
                  theme.mode == ThemeMode.system ? 'Enabled' : 'Disabled',
              onTap: () => theme.set(ThemeMode.system),
            ),
            _Tile(
              icon: LucideIcons.bellRing,
              title: 'Notification permissions',
              subtitle: 'Request OS permission for reminders',
              onTap: () async {
                final ok = await Notifications.instance.requestPermissions();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(ok
                      ? 'Notifications enabled'
                      : 'Notifications still blocked — enable in settings'),
                ));
              },
            ),
            _Tile(
              icon: LucideIcons.sparkles,
              title: 'AI chat',
              subtitle: 'Configure Claude API key',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ApiKeyScreen()),
              ),
            ),
            const SizedBox(height: 8),
            const _SectionHeader(title: 'Your stuff'),
            _Tile(
              icon: LucideIcons.stickyNote,
              title: 'Notes',
              subtitle: '${notes.count} saved',
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotesScreen()),
              ),
            ),
            _Tile(
              icon: LucideIcons.trash2,
              title: 'Clear all data',
              subtitle: 'Delete every task, note, and chat message',
              destructive: true,
              onTap: () => _confirmClear(context),
            ),
            _Tile(
              icon: LucideIcons.info,
              title: 'About',
              subtitle: 'Personal Workspace v0.1.0',
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmClear(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Clear all data?'),
        content: const Text(
          'This deletes every task, note, voice recording, and chat message from this device. Cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.red),
            child: const Text('Delete everything'),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;

    HapticFeedback.heavyImpact();
    final tasks = context.read<TaskProvider>();
    final notes = context.read<NoteProvider>();
    final chat = context.read<ChatProvider>();
    await Notifications.instance.cancelAll();
    for (final t in [...tasks.all]) {
      await tasks.remove(t.id);
    }
    for (final n in [...notes.all]) {
      await notes.remove(n.id);
    }
    await chat.clear();
    await AiService.instance.clearKey();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Everything cleared')),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 8),
        child: Text(
          title.toUpperCase(),
          style: TextStyle(
            letterSpacing: 0.8,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: Theme.of(context)
                .colorScheme
                .onSurface
                .withValues(alpha: 0.5),
          ),
        ),
      );
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.destructive = false,
  });
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tint = destructive ? AppColors.red : cs.onSurface;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: cs.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cs.outline),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: destructive
                        ? AppColors.red.withValues(alpha: 0.1)
                        : cs.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Icon(icon, size: 18, color: tint),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title,
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: tint)),
                      if (subtitle != null)
                        Text(subtitle!,
                            style: TextStyle(
                              color: cs.onSurface.withValues(alpha: 0.55),
                              fontSize: 12,
                            )),
                    ],
                  ),
                ),
                trailing ??
                    Icon(LucideIcons.chevronRight,
                        size: 20,
                        color: cs.onSurface.withValues(alpha: 0.4)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
