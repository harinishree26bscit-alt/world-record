import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/journal_note.dart';
import '../providers/vault_controller.dart';
import '../routes/app_routes.dart';
import '../theme/vault_colors.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/note_card.dart';
import 'activity_history_screen.dart';
import 'note_form_sheet.dart';
import 'progress_tracker_screen.dart';

/// Learning Records & Journal section to save notes, important info, and completed milestones.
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
      const SnackBar(content: Text('Vault & learning records copied to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final notes = c.filteredNotes;
    final vc = context.vaultColors;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Learning Records'),
        actions: [
          IconButton(
            tooltip: 'Progress Tracker',
            onPressed: () => Navigator.of(context).push(
              AppRoutes.slide(ProgressTrackerScreen(controller: c)),
            ),
            icon: const Icon(Icons.track_changes_rounded),
          ),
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
          // Learning records overview banner
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF0E1B33), Color(0xFF15294A), Color(0xFF0F2F42)],
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF2DD4BF).withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  _RecordMetric(
                    label: 'SAVED',
                    value: '${c.notes.length}',
                    color: const Color(0xFF2DD4BF),
                  ),
                  const SizedBox(width: 10),
                  _RecordMetric(
                    label: 'IMPORTANT',
                    value: '${c.pinnedNotesCount}',
                    color: const Color(0xFFF5C46B),
                  ),
                  const SizedBox(width: 10),
                  _RecordMetric(
                    label: 'COMPLETED',
                    value: '${c.completedNotesCount}',
                    color: const Color(0xFF34D399),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
            child: TextField(
              controller: _searchController,
              onChanged: c.setNoteQuery,
              decoration: InputDecoration(
                hintText: 'Search notes, references, or important info...',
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
                    selected: c.selectedNoteTag == null && !c.pinnedNotesOnly,
                    onSelected: (_) {
                      if (c.pinnedNotesOnly) c.togglePinnedNotesOnly();
                      c.setSelectedNoteTag(null);
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    avatar: Icon(Icons.push_pin_rounded, size: 15, color: vc.goldAccent),
                    label: const Text('Important'),
                    selected: c.pinnedNotesOnly,
                    onSelected: (_) => c.togglePinnedNotesOnly(),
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
                    title: 'No learning records match',
                    subtitle:
                        'Save key notes, portal references, reminders, or completed milestones here.',
                    actionLabel: 'Save Note',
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
        label: const Text('Save Note'),
      ),
    );
  }
}

class _RecordMetric extends StatelessWidget {
  const _RecordMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 20,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
