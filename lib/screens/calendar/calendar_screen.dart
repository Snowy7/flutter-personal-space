import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../providers/task_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/section_header.dart';
import '../../widgets/task_card.dart';
import '../tasks/task_detail_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focused = DateTime.now();
  DateTime _selected = DateTime.now();
  CalendarFormat _format = CalendarFormat.month;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final tasks = context.watch<TaskProvider>();
    final day = tasks.onDay(_selected);
    return Scaffold(
      appBar: AppBar(
        title: Text(DateFormat.yMMMM().format(_focused)),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.search)),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: cs.surface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: cs.outline),
            ),
            child: TableCalendar(
              firstDay: DateTime(2020),
              lastDay: DateTime(2035),
              focusedDay: _focused,
              selectedDayPredicate: (d) => isSameDay(_selected, d),
              calendarFormat: _format,
              availableCalendarFormats: const {
                CalendarFormat.month: 'Month',
                CalendarFormat.twoWeeks: '2 weeks',
                CalendarFormat.week: 'Week',
              },
              onFormatChanged: (f) => setState(() => _format = f),
              onDaySelected: (d, f) => setState(() {
                _selected = d;
                _focused = f;
              }),
              eventLoader: (d) => tasks.onDay(d),
              headerStyle: const HeaderStyle(
                formatButtonShowsNext: false,
                titleCentered: false,
                titleTextStyle: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              calendarStyle: CalendarStyle(
                todayDecoration: BoxDecoration(
                  color: AppColors.brand.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                todayTextStyle: const TextStyle(
                  color: AppColors.brand,
                  fontWeight: FontWeight.w700,
                ),
                selectedDecoration: const BoxDecoration(
                  gradient: AppColors.brandGradient,
                  shape: BoxShape.circle,
                ),
                selectedTextStyle: const TextStyle(color: Colors.white),
                markerDecoration: const BoxDecoration(
                  color: AppColors.brand,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          SectionHeader(
            title: DateFormat.yMMMMd().format(_selected),
            action: Text('${day.length} items',
                style: TextStyle(
                    color: cs.onSurface.withValues(alpha: 0.55),
                    fontWeight: FontWeight.w500)),
          ),
          if (day.isEmpty)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cs.surface,
                border: Border.all(color: cs.outline),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  Icon(Icons.calendar_month,
                      size: 36, color: cs.onSurface.withValues(alpha: 0.35)),
                  const SizedBox(height: 10),
                  Text('Nothing scheduled',
                      style: TextStyle(
                          color: cs.onSurface.withValues(alpha: 0.7),
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text('Tap + to plan something',
                      style: TextStyle(
                          color: cs.onSurface.withValues(alpha: 0.45),
                          fontSize: 12)),
                ],
              ),
            ),
          for (final t in day)
            TaskCard(
              task: t,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TaskDetailScreen(taskId: t.id),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
