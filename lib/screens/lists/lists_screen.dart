import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../providers/category_provider.dart';
import '../../providers/task_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/category_card.dart';

class ListsScreen extends StatefulWidget {
  const ListsScreen({super.key});

  @override
  State<ListsScreen> createState() => _ListsScreenState();
}

class _ListsScreenState extends State<ListsScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final cats = context.watch<CategoryProvider>();
    final tasks = context.watch<TaskProvider>();
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
          children: [
            Row(
              children: [
                _Pill(
                  label: 'All',
                  active: _tab == 0,
                  onTap: () => setState(() => _tab = 0),
                ),
                const SizedBox(width: 10),
                _Pill(
                  label: 'Meetings',
                  crown: true,
                  active: _tab == 1,
                  onTap: () => setState(() => _tab = 1),
                ),
                const Spacer(),
                Icon(LucideIcons.arrowDownWideNarrow,
                    color: cs.onSurface.withValues(alpha: 0.55)),
              ],
            ),
            const SizedBox(height: 20),
            for (final c in cats.all)
              CategoryCard(
                category: c,
                count: tasks.all.where((t) => t.label == c.name).length,
                badge: c.name == 'Work' ? 2 : null,
                onStar: () => cats.toggleStar(c.id),
                onDelete: () => cats.remove(c.id),
              ),
          ],
        ),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.active,
    required this.onTap,
    this.crown = false,
  });
  final String label;
  final bool active;
  final VoidCallback onTap;
  final bool crown;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: active
              ? AppColors.brand.withValues(alpha: 0.12)
              : cs.surface,
          border: Border.all(
              color: active ? AppColors.brand : cs.outline),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(label,
                style: TextStyle(
                  color: active ? AppColors.brand : cs.onSurface,
                  fontWeight: FontWeight.w600,
                )),
            if (crown) ...[
              const SizedBox(width: 4),
              const Text('👑', style: TextStyle(fontSize: 14)),
            ],
          ],
        ),
      ),
    );
  }
}
