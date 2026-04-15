import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../../providers/note_provider.dart';
import '../../theme/app_colors.dart';
import '../../widgets/create_sheet.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/note_card.dart';
import 'note_editor_screen.dart';

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final notes = context.watch<NoteProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.plus),
            onPressed: () => showCreateSheet(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        child: notes.count == 0
            ? Center(
                child: EmptyState(
                  icon: LucideIcons.stickyNote,
                  title: 'No notes yet',
                  body:
                      'Drop your first thought — text or voice. Everything stays on your device.',
                  action: FilledButton(
                    onPressed: () => showCreateSheet(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.brand,
                    ),
                    child: const Text('Create note'),
                  ),
                ),
              )
            : GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.82,
                ),
                itemCount: notes.all.length,
                itemBuilder: (_, i) {
                  final n = notes.all[i];
                  return NoteCard(
                    note: n,
                    onPin: () => notes.togglePin(n.id),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => NoteEditorScreen(noteId: n.id),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
