import 'package:material_ui/material_ui.dart';

import '../core/service_catalog.dart';
import '../models/document_category.dart';
import '../providers/vault_controller.dart';
import '../routes/app_routes.dart';
import '../theme/vault_colors.dart';
import '../widgets/empty_state_view.dart';
import 'document_checklist_screen.dart';
import 'document_detail_screen.dart';
import 'guide_detail_screen.dart';
import 'note_form_sheet.dart';
import 'printable_summary_screen.dart';

enum _ProgressFilter { pending, completed, all }

class _ProgressItem {
  const _ProgressItem({
    required this.title,
    required this.source,
    required this.isCompleted,
    required this.icon,
    required this.color,
    required this.onTap,
    this.onToggle,
  });

  final String title;
  final String source;
  final bool isCompleted;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  final VoidCallback? onToggle;
}

/// Unified progress tracker displaying completed and pending activities across VAULTA.
class ProgressTrackerScreen extends StatefulWidget {
  const ProgressTrackerScreen({
    super.key,
    required this.controller,
  });

  final VaultController controller;

  @override
  State<ProgressTrackerScreen> createState() => _ProgressTrackerScreenState();
}

class _ProgressTrackerScreenState extends State<ProgressTrackerScreen> {
  _ProgressFilter _filter = _ProgressFilter.all;

  List<_ProgressItem> _buildItems(BuildContext context) {
    final c = widget.controller;
    final vc = context.vaultColors;
    final items = <_ProgressItem>[];

    // 1. Documents
    for (final doc in c.documents) {
      final done = doc.status == DocumentStatus.ready ||
          doc.status == DocumentStatus.verified;
      items.add(
        _ProgressItem(
          title: doc.title,
          source: 'Document · ${doc.category.label} · ${doc.status.label}',
          isCompleted: done,
          icon: doc.category.icon,
          color: done ? vc.verified : vc.drafting,
          onTap: () => Navigator.of(context).push(
            AppRoutes.slide(DocumentDetailScreen(controller: c, documentId: doc.id)),
          ),
          onToggle: () => c.setDocumentStatus(
            doc.id,
            done ? DocumentStatus.drafting : DocumentStatus.verified,
          ),
        ),
      );
    }

    // 2. Learning Records / Journal tasks
    for (final note in c.notes) {
      items.add(
        _ProgressItem(
          title: note.title,
          source: 'Learning Record · ${note.tag.label}',
          isCompleted: note.isCompleted,
          icon: note.tag.icon,
          color: note.isCompleted ? vc.verified : note.tag.color,
          onTap: () => NoteFormSheet.show(context, controller: c, existing: note),
          onToggle: () => c.toggleNoteCompleted(note.id),
        ),
      );
    }

    // 3. Topic Guide procedures
    for (final guide in c.guides) {
      final completed = c.completedStepsFor(guide.id);
      for (var i = 0; i < guide.steps.length; i++) {
        final done = completed.contains(i);
        items.add(
          _ProgressItem(
            title: guide.steps[i],
            source: 'Guide · ${guide.title} (Step ${i + 1})',
            isCompleted: done,
            icon: Icons.menu_book_outlined,
            color: done ? vc.verified : guide.category.accentColor,
            onTap: () => Navigator.of(context).push(
              AppRoutes.slide(GuideDetailScreen(controller: c, guide: guide)),
            ),
            onToggle: () => c.toggleGuideStep(guide.id, i),
          ),
        );
      }
    }

    // 4. Service checklists
    for (final service in ServiceCatalog.services) {
      for (final req in service.requiredDocuments) {
        final checked = c.isChecklistDocumentChecked(service.id, req);
        items.add(
          _ProgressItem(
            title: req,
            source: 'Checklist · ${service.title}',
            isCompleted: checked,
            icon: Icons.checklist_rtl_rounded,
            color: checked ? vc.verified : vc.goldAccent,
            onTap: () => Navigator.of(context).push(
              AppRoutes.slide(
                DocumentChecklistScreen(
                  controller: c,
                  initialServiceId: service.id,
                ),
              ),
            ),
            onToggle: () => c.toggleChecklistDocument(service.id, req),
          ),
        );
      }
    }

    return items;
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final vc = context.vaultColors;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final allItems = _buildItems(context);
        final completedCount = allItems.where((i) => i.isCompleted).length;
        final pendingCount = allItems.length - completedCount;
        final overallRatio =
            allItems.isEmpty ? 0.0 : completedCount / allItems.length;
        final overallPct = (overallRatio * 100).round();

        final visibleItems = allItems.where((item) {
          return switch (_filter) {
            _ProgressFilter.pending => !item.isCompleted,
            _ProgressFilter.completed => item.isCompleted,
            _ProgressFilter.all => true,
          };
        }).toList();

        // Pillar metrics
        final docsDone = c.documents
            .where((d) =>
                d.status == DocumentStatus.ready ||
                d.status == DocumentStatus.verified)
            .length;
        final docsTotal = c.documents.length;

        final notesDone = c.completedNotesCount;
        final notesTotal = c.notes.length;

        final guideDone = c.completedGuideStepsCount;
        final guideTotal = c.totalGuideStepsCount;

        var checklistDone = 0;
        var checklistTotal = 0;
        for (final s in ServiceCatalog.services) {
          checklistTotal += s.requiredDocuments.length;
          for (final d in s.requiredDocuments) {
            if (c.isChecklistDocumentChecked(s.id, d)) checklistDone++;
          }
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Progress Tracker'),
            actions: [
              IconButton(
                tooltip: 'Printable Summary',
                onPressed: () => Navigator.of(context).push(
                  AppRoutes.slide(PrintableSummaryScreen(controller: c)),
                ),
                icon: const Icon(Icons.print_outlined),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Column(
            children: [
              // Hero overview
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
                      color: const Color(0xFF2DD4BF).withValues(alpha: 0.28),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'OVERALL COMPLETION',
                                  style: TextStyle(
                                    color: Color(0xFFF5C46B),
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 1.1,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Track completed & pending tasks',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 17,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '$overallPct%',
                            style: const TextStyle(
                              color: Color(0xFF2DD4BF),
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: overallRatio,
                          minHeight: 8,
                          backgroundColor: Colors.white.withValues(alpha: 0.14),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF2DD4BF),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _HeroStat(
                            label: 'COMPLETED',
                            value: '$completedCount',
                            color: const Color(0xFF34D399),
                          ),
                          const SizedBox(width: 10),
                          _HeroStat(
                            label: 'PENDING',
                            value: '$pendingCount',
                            color: const Color(0xFFF5C46B),
                          ),
                          const SizedBox(width: 10),
                          _HeroStat(
                            label: 'TOTAL',
                            value: '${allItems.length}',
                            color: const Color(0xFF93C5FD),
                          ),
                        ],
                      ),
                    ],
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
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('All (${allItems.length})'),
                        selected: _filter == _ProgressFilter.all,
                        onSelected: (_) =>
                            setState(() => _filter = _ProgressFilter.all),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text('Pending ($pendingCount)'),
                        selected: _filter == _ProgressFilter.pending,
                        onSelected: (_) =>
                            setState(() => _filter = _ProgressFilter.pending),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                    ChoiceChip(
                      label: Text('Completed ($completedCount)'),
                      selected: _filter == _ProgressFilter.completed,
                      onSelected: (_) =>
                          setState(() => _filter = _ProgressFilter.completed),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                  children: [
                    // Breakdown by pillar
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Progress by Section',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(height: 10),
                            _PillarBar(
                              label: 'Documents Ready',
                              done: docsDone,
                              total: docsTotal,
                              color: vc.ready,
                            ),
                            const SizedBox(height: 8),
                            _PillarBar(
                              label: 'Guide Steps',
                              done: guideDone,
                              total: guideTotal,
                              color: const Color(0xFF4F46E5),
                            ),
                            const SizedBox(height: 8),
                            _PillarBar(
                              label: 'Service Checklists',
                              done: checklistDone,
                              total: checklistTotal,
                              color: vc.goldAccent,
                            ),
                            const SizedBox(height: 8),
                            _PillarBar(
                              label: 'Learning Records',
                              done: notesDone,
                              total: notesTotal,
                              color: vc.verified,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),

                    if (visibleItems.isEmpty)
                      EmptyStateView(
                        icon: Icons.task_alt_rounded,
                        title: _filter == _ProgressFilter.pending
                            ? 'Everything is completed!'
                            : 'No items to show yet',
                        subtitle: _filter == _ProgressFilter.pending
                            ? 'Great job — zero pending activities remain.'
                            : 'Complete a task or document to see it here.',
                      )
                    else
                      Card(
                        child: Column(
                          children: [
                            for (var i = 0; i < visibleItems.length; i++) ...[
                              _ProgressRow(
                                item: visibleItems[i],
                                textColor: colors.onSurface,
                                mutedColor: colors.onSurfaceVariant,
                              ),
                              if (i != visibleItems.length - 1)
                                const Divider(height: 1, indent: 56),
                            ],
                          ],
                        ),
                      ),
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

class _HeroStat extends StatelessWidget {
  const _HeroStat({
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
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 19,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.7,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PillarBar extends StatelessWidget {
  const _PillarBar({
    required this.label,
    required this.done,
    required this.total,
    required this.color,
  });

  final String label;
  final int done;
  final int total;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ratio = total == 0 ? 0.0 : (done / total).clamp(0.0, 1.0);
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            Text(
              '$done / $total',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(99),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 6,
            color: color,
            backgroundColor: Theme.of(context)
                .colorScheme
                .outlineVariant
                .withValues(alpha: 0.55),
          ),
        ),
      ],
    );
  }
}

class _ProgressRow extends StatelessWidget {
  const _ProgressRow({
    required this.item,
    required this.textColor,
    required this.mutedColor,
  });

  final _ProgressItem item;
  final Color textColor;
  final Color mutedColor;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            InkWell(
              onTap: item.onToggle,
              borderRadius: BorderRadius.circular(99),
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Icon(
                  item.isCompleted
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: item.isCompleted ? item.color : mutedColor,
                  size: 22,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          decoration:
                              item.isCompleted ? TextDecoration.lineThrough : null,
                          color: item.isCompleted ? mutedColor : textColor,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.source,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: mutedColor,
                          fontSize: 11.5,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Icon(Icons.chevron_right_rounded, size: 18, color: mutedColor),
          ],
        ),
      ),
    );
  }
}
