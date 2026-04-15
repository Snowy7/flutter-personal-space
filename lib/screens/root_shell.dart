import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

import '../widgets/bottom_nav.dart';
import '../widgets/create_sheet.dart';
import 'calendar/calendar_screen.dart';
import 'home/home_screen.dart';
import 'lists/lists_screen.dart';
import 'profile/profile_screen.dart';

class RootShell extends StatefulWidget {
  const RootShell({super.key});

  @override
  State<RootShell> createState() => _RootShellState();
}

class _RootShellState extends State<RootShell> {
  int _index = 0;

  final _screens = const [
    HomeScreen(),
    CalendarScreen(),
    _CenterPlaceholder(), // reserved for the + button
    ListsScreen(),
    ProfileScreen(),
  ];

  void _onTabTap(int i) {
    if (i == 2) {
      showCreateSheet(context);
      return;
    }
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      extendBody: true,
      bottomNavigationBar: AppBottomNav(
        currentIndex: _index,
        onTap: _onTabTap,
        items: const [
          BottomNavItem(icon: LucideIcons.home, label: 'Home'),
          BottomNavItem(icon: LucideIcons.calendar, label: 'Calendar'),
          BottomNavItem(icon: LucideIcons.plus, label: 'Create', isCenter: true),
          BottomNavItem(icon: LucideIcons.list, label: 'Lists'),
          BottomNavItem(icon: LucideIcons.user, label: 'You'),
        ],
      ),
    );
  }
}

class _CenterPlaceholder extends StatelessWidget {
  const _CenterPlaceholder();
  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
