import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/journal_note.dart';
import '../providers/vault_controller.dart';
import '../routes/app_routes.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/note_card.dart';
import 'activity_history_screen.dart';
import 'note_form_sheet.dart';

/// Learning & completion journal to record insights, action items, and milestones.
class JournalScreen extends StatefulWidget {
  const JournalScreen({super.key, required this.controller});

  final VaultController controller;

  @override
  State<JournalScreen> createState() => _JournalScreenState();
}

class _JournalScreenState extends State<JournalScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.controller.noteQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _copySummary() async {
    final text = widget.controller.generateExportReport();
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Vault & journal summary copied to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final notes = c.filteredNotes;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning Journal'),
        actions: [
          IconButton(
            tooltip: 'Activity History',
            onPressed: () => Navigator.of(context).push(
              AppRoutes.slide(ActivityHistoryScreen(controller: c)),
            ),
            icon: const Icon(Icons.history_rounded),
          ),
          IconButton(
            tooltip: 'Copy summary report',
            onPressed: _copySummary,
            icon: const Icon(Icons.copy_all_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: TextField(
              controller: _searchController,
              onChanged: c.setNoteQuery,
              decoration: InputDecoration(
                hintText: 'Search notes, reminders, completed steps...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: c.noteQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          c.setNoteQuery('');
                        },
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
          ),
          SizedBox(
            height: 40,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('All'),
                    selected: c.selectedNoteTag == null,
                    onSelected: (_) => c.setSelectedNoteTag(null),
                  ),
                ),
                for (final tag in NoteTag.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      avatar: Icon(tag.icon, size: 15, color: tag.color),
                      label: Text(tag.label),
                      selected: c.selectedNoteTag == tag,
                      onSelected: (_) => c.setSelectedNoteTag(tag),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: notes.isEmpty
                ? EmptyStateView(
                    icon: Icons.edit_note_rounded,
                    title: 'No journal entries yet',
                    subtitle:
                        'Capture what you learned about eligibility, portal steps, or renewals.',
                    actionLabel: 'Write Note',
                    onAction: () => NoteFormSheet.show(context, controller: c),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 92),
                    itemCount: notes.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final note = notes[index];
                      return NoteCard(
                        note: note,
                        onTap: () => NoteFormSheet.show(
                          context,
                          controller: c,
                          existing: note,
                        ),
                        onToggleComplete: () => c.toggleNoteCompleted(note.id),
                        onTogglePin: () => c.toggleNotePinned(note.id),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'journal_fab',
        onPressed: () => NoteFormSheet.show(context, controller: c),
        icon: const Icon(Icons.note_add_outlined),
        label: const Text('New Entry'),
      ),
    );
  }
}
