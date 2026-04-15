import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/note_provider.dart';
import '../../providers/task_provider.dart';
import '../../widgets/note_card.dart';
import '../../widgets/task_card.dart';
import '../notes/note_editor_screen.dart';
import 'task_detail_screen.dart';

class TaskSearchDelegate extends SearchDelegate<void> {
  @override
  String get searchFieldLabel => 'Search tasks & notes';

  @override
  List<Widget> buildActions(BuildContext context) => [
        if (query.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: () => query = '',
          ),
      ];

  @override
  Widget buildLeading(BuildContext context) => IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () => close(context, null),
      );

  @override
  Widget buildResults(BuildContext context) => _buildList(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildList(context);

  Widget _buildList(BuildContext context) {
    final tasks = context.watch<TaskProvider>().search(query);
    final notes = context.watch<NoteProvider>().search(query);
    if (tasks.isEmpty && notes.isEmpty) {
      return const Center(child: Text('Nothing found'));
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
      children: [
        if (tasks.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('Tasks',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          ),
          for (final t in tasks)
            TaskCard(
              task: t,
              onTap: () {
                close(context, null);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TaskDetailScreen(taskId: t.id),
                  ),
                );
              },
            ),
        ],
        if (notes.isNotEmpty) ...[
          const SizedBox(height: 8),
          const Padding(
            padding: EdgeInsets.only(bottom: 8),
            child: Text('Notes',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
          ),
          for (final n in notes)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: NoteCard(
                note: n,
                onTap: () {
                  close(context, null);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => NoteEditorScreen(noteId: n.id),
                    ),
                  );
                },
              ),
            ),
        ],
      ],
    );
  }
}
