import 'package:material_ui/material_ui.dart';

import '../models/activity_record.dart';
import '../providers/vault_controller.dart';
import '../routes/app_routes.dart';
import '../theme/vault_colors.dart';
import '../utils/date_formatters.dart';
import '../widgets/empty_state_view.dart';
import 'document_checklist_screen.dart';
import 'document_detail_screen.dart';
import 'guide_detail_screen.dart';
import 'note_form_sheet.dart';

enum _HistoryFilter { all, completedTasks, accessedDocs, guidesAndChecklists }

/// Personal activity timeline showing completed tasks and previously accessed documents.
class ActivityHistoryScreen extends StatefulWidget {
  const ActivityHistoryScreen({
    super.key,
    required this.controller,
  });

  final VaultController controller;

  @override
  State<ActivityHistoryScreen> createState() => _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends State<ActivityHistoryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  _HistoryFilter _filter = _HistoryFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ActivityRecord> _filtered(List<ActivityRecord> all) {
    return all.where((item) {
      final matchesFilter = switch (_filter) {
        _HistoryFilter.all => true,
        _HistoryFilter.completedTasks => item.type.isCompletedTask,
        _HistoryFilter.accessedDocs => item.type.isDocument,
        _HistoryFilter.guidesAndChecklists =>
          item.type == ActivityType.guideStepCompleted ||
              item.type == ActivityType.checklistUpdated,
      };
      return matchesFilter && item.matchesQuery(_query);
    }).toList();
  }

  String _dateBucket(DateTime timestamp) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(timestamp.year, timestamp.month, timestamp.day);
    final diff = today.difference(date).inDays;
    if (diff == 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return 'Earlier';
  }

  void _openRecord(ActivityRecord record) {
    final c = widget.controller;
    final targetId = record.targetId;
    if (targetId == null || targetId.isEmpty) return;

    switch (record.type) {
      case ActivityType.documentAccessed:
      case ActivityType.documentUpdated:
        final doc = c.findDocumentById(targetId);
        if (doc == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('This document is no longer in your Vault.')),
          );
          return;
        }
        Navigator.of(context).push(
          AppRoutes.slide(DocumentDetailScreen(controller: c, documentId: doc.id)),
        );
      case ActivityType.guideStepCompleted:
        final guide = c.guides.where((g) => g.id == targetId).firstOrNull;
        if (guide != null) {
          Navigator.of(context).push(
            AppRoutes.slide(GuideDetailScreen(controller: c, guide: guide)),
          );
        }
      case ActivityType.checklistUpdated:
        Navigator.of(context).push(
          AppRoutes.slide(
            DocumentChecklistScreen(controller: c, initialServiceId: targetId),
          ),
        );
      case ActivityType.taskCompleted:
        final note = c.notes.where((n) => n.id == targetId).firstOrNull;
        if (note != null) {
          NoteFormSheet.show(context, controller: c, existing: note);
        }
    }
  }

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear activity history?'),
        content: const Text(
          'This clears your personal activity log only. Your documents, guides, and journal entries remain safe.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: context.vaultColors.missing),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.controller.clearActivityHistory();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final vc = context.vaultColors;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final all = widget.controller.activityHistory;
        final filtered = _filtered(all);
        final completedCount = widget.controller.completedTaskActivitiesCount;
        final accessedCount = widget.controller.accessedDocumentActivitiesCount;

        final buckets = <String, List<ActivityRecord>>{};
        for (final entry in filtered) {
          final key = _dateBucket(entry.timestamp);
          buckets.putIfAbsent(key, () => []).add(entry);
        }
        const bucketOrder = ['Today', 'Yesterday', 'Earlier'];

        return Scaffold(
          appBar: AppBar(
            title: const Text('Activity History'),
            actions: [
              if (all.isNotEmpty)
                IconButton(
                  tooltip: 'Clear history',
                  onPressed: _confirmClear,
                  icon: const Icon(Icons.delete_sweep_outlined),
                ),
              const SizedBox(width: 4),
            ],
          ),
          body: Column(
            children: [
              // Summary card
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF0E1B33), Color(0xFF15294A), Color(0xFF0F2F42)],
                    ),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: const Color(0xFF2DD4BF).withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      _SummaryMetric(
                        label: 'TOTAL',
                        value: '${all.length}',
                        accent: const Color(0xFF2DD4BF),
                      ),
                      const SizedBox(width: 12),
                      _SummaryMetric(
                        label: 'TASKS DONE',
                        value: '$completedCount',
                        accent: const Color(0xFF34D399),
                      ),
                      const SizedBox(width: 12),
                      _SummaryMetric(
                        label: 'DOCS VIEWED',
                        value: '$accessedCount',
                        accent: const Color(0xFFF5C46B),
                      ),
                    ],
                  ),
                ),
              ),

              // Search bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Search accessed documents or completed tasks...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close_rounded),
                          )
                        : null,
                  ),
                ),
              ),

              // Filter chips
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    for (final option in [
                      (_HistoryFilter.all, 'All'),
                      (_HistoryFilter.completedTasks, 'Completed Tasks'),
                      (_HistoryFilter.accessedDocs, 'Documents'),
                      (_HistoryFilter.guidesAndChecklists, 'Guides & Checklists'),
                    ])
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(option.$2),
                          selected: _filter == option.$1,
                          onSelected: (_) => setState(() => _filter = option.$1),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Timeline list
              Expanded(
                child: filtered.isEmpty
                    ? EmptyStateView(
                        icon: Icons.history_rounded,
                        title: all.isEmpty
                            ? 'No activity recorded yet'
                            : 'No matching activity',
                        subtitle: all.isEmpty
                            ? 'Open a document, complete a guide step, or finish a task to build your timeline.'
                            : 'Try clearing your search or selecting All.',
                        actionLabel: all.isEmpty ? null : 'Show All',
                        onAction: all.isEmpty
                            ? null
                            : () {
                                _searchController.clear();
                                setState(() {
                                  _query = '';
                                  _filter = _HistoryFilter.all;
                                });
                              },
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                        children: [
                          for (final bucket in bucketOrder)
                            if (buckets.containsKey(bucket)) ...[
                              Padding(
                                padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
                                child: Text(
                                  bucket.toUpperCase(),
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.1,
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              Card(
                                child: Column(
                                  children: [
                                    for (var i = 0; i < buckets[bucket]!.length; i++) ...[
                                      _HistoryTile(
                                        record: buckets[bucket]![i],
                                        onTap: () => _openRecord(buckets[bucket]![i]),
                                        subtleColor: vc.subtleSurface,
                                      ),
                                      if (i != buckets[bucket]!.length - 1)
                                        const Divider(height: 1, indent: 64),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                            ],
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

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
                color: accent,
                fontSize: 22,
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

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.record,
    required this.onTap,
    required this.subtleColor,
  });

  final ActivityRecord record;
  final VoidCallback onTap;
  final Color subtleColor;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tone = record.type.accentColor;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: tone.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(record.type.icon, size: 19, color: tone),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    record.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    record.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.32,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                        decoration: BoxDecoration(
                          color: tone.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          record.type.label,
                          style: TextStyle(
                            color: tone,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (record.categoryLabel != null)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: subtleColor,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            record.categoryLabel!,
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      Text(
                        DateFormatters.relativeUpdated(record.timestamp),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              fontSize: 11,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant, size: 19),
          ],
        ),
      ),
    );
  }
}
