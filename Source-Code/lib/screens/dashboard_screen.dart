import 'package:material_ui/material_ui.dart';

import '../models/document_category.dart';
import '../models/document_item.dart';
import '../models/journal_note.dart';
import '../providers/vault_controller.dart';
import '../routes/app_routes.dart';
import '../theme/vault_colors.dart';
import '../utils/date_formatters.dart';
import '../widgets/document_card.dart';
import '../widgets/guide_card.dart';
import '../widgets/progress_ring_card.dart';
import '../widgets/stat_tile.dart';
import '../widgets/vaulta_logo.dart';
import 'activity_history_screen.dart';
import 'document_detail_screen.dart';
import 'guide_detail_screen.dart';
import 'note_form_sheet.dart';
import 'notifications_screen.dart';
import 'profile_screen.dart';
import 'progress_tracker_screen.dart';
import 'service_info_screen.dart';

class _ActivityEntry {
  const _ActivityEntry({
    required this.title,
    required this.subtitle,
    required this.timestamp,
    required this.icon,
    required this.color,
    required this.badge,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final DateTime timestamp;
  final IconData icon;
  final Color color;
  final String badge;
  final VoidCallback onTap;
}

/// Executive home dashboard integrating Profile, Document Storage, Guidance, and Recent Activities.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onOpenTab,
    required this.onAddDocument,
    required this.onOpenEligibility,
    this.onLoggedOut,
  });

  final VaultController controller;
  final ValueChanged<int> onOpenTab;
  final VoidCallback onAddDocument;
  final VoidCallback onOpenEligibility;
  final VoidCallback? onLoggedOut;

  List<_ActivityEntry> _buildRecentActivities(BuildContext context) {
    final vc = context.vaultColors;
    final entries = <_ActivityEntry>[];

    final recentDocs = [...controller.documents]
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    for (final DocumentItem doc in recentDocs.take(3)) {
      entries.add(
        _ActivityEntry(
          title: doc.title,
          subtitle: '${doc.category.label} · ${doc.storageLocation}',
          timestamp: doc.updatedAt,
          icon: doc.category.icon,
          color: doc.category.accentColor,
          badge: doc.status.label,
          onTap: () => Navigator.of(context).push(
            AppRoutes.slide(
              DocumentDetailScreen(controller: controller, documentId: doc.id),
            ),
          ),
        ),
      );
    }

    final recentNotes = [...controller.notes]
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    for (final JournalNote note in recentNotes.take(3)) {
      entries.add(
        _ActivityEntry(
          title: note.title,
          subtitle: note.body,
          timestamp: note.updatedAt,
          icon: note.isCompleted ? Icons.check_circle_rounded : note.tag.icon,
          color: note.isCompleted ? vc.verified : note.tag.color,
          badge: note.isCompleted ? 'Done' : note.tag.label,
          onTap: () => NoteFormSheet.show(
            context,
            controller: controller,
            existing: note,
          ),
        ),
      );
    }

    entries.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return entries.take(5).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final vc = context.vaultColors;
    final verified = controller.countByStatus(DocumentStatus.verified);
    final ready = controller.countByStatus(DocumentStatus.ready);
    final missing = controller.countByStatus(DocumentStatus.missing);
    final expiring = controller.expiringSoonDocuments;
    final nextItems = controller.actionNeededDocuments;
    final featuredGuides = controller.guides.take(2).toList();
    final activities = _buildRecentActivities(context);
    final profile = controller.userProfile;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // Top brand bar
          Row(
            children: [
              const VaultaLogo(size: 38, showWordmark: true, useRasterAsset: true),
              const Spacer(),
              IconButton.filledTonal(
                onPressed: onOpenEligibility,
                tooltip: 'Eligibility Checker',
                icon: const Icon(Icons.fact_check_outlined, size: 20),
              ),
              const SizedBox(width: 6),
              IconButton.filledTonal(
                onPressed: () => Navigator.of(context).push(
                  AppRoutes.slide(ProgressTrackerScreen(controller: controller)),
                ),
                tooltip: 'Progress Tracker',
                icon: const Icon(Icons.track_changes_rounded, size: 20),
              ),
              const SizedBox(width: 6),
              IconButton.filledTonal(
                onPressed: () => Navigator.of(context).push(
                  AppRoutes.slide(NotificationsScreen(controller: controller)),
                ),
                tooltip: 'Notifications & Reminders',
                icon: Badge(
                  isLabelVisible: controller.unreadNotificationsCount > 0,
                  label: Text('${controller.unreadNotificationsCount}'),
                  child: const Icon(Icons.notifications_outlined, size: 20),
                ),
              ),
              const SizedBox(width: 6),
              IconButton.filledTonal(
                onPressed: () => NoteFormSheet.show(context, controller: controller),
                tooltip: 'Log Activity',
                icon: const Icon(Icons.note_add_outlined, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 1. PROFILE SECTION
          Card(
            child: InkWell(
              onTap: () => Navigator.of(context).push(
                AppRoutes.slide(
                  ProfileScreen(
                    controller: controller,
                    onLoggedOut: onLoggedOut,
                  ),
                ),
              ),
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF0E1B33), Color(0xFF0D9488)],
                        ),
                      ),
                      alignment: Alignment.center,
                      child: profile != null
                          ? Text(
                              profile.firstName.isNotEmpty
                                  ? profile.firstName[0].toUpperCase()
                                  : 'V',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            )
                          : const Icon(Icons.person_outline_rounded, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile != null
                                ? 'Welcome back, ${profile.firstName}'
                                : 'Guest Workspace',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.2,
                                ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(
                                profile != null
                                    ? Icons.verified_user_rounded
                                    : Icons.shield_outlined,
                                size: 13,
                                color: profile != null ? vc.verified : vc.goldAccent,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  profile != null
                                      ? profile.email
                                      : 'Tap to create your local VAULTA profile',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: colors.onSurfaceVariant,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: vc.subtleSurface,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        profile != null ? 'Profile' : 'Setup',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: colors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // 2. DOCUMENT STORAGE SECTION
          _SectionHeader(
            title: 'Document Storage',
            subtitle: 'Readiness overview across all records',
            actionLabel: 'Open Vault',
            onAction: () {
              controller.clearVaultFilters();
              onOpenTab(1);
            },
          ),
          const SizedBox(height: 10),
          ProgressRingCard(
            readiness: controller.overallReadiness,
            verifiedCount: verified,
            totalCount: controller.documents.length,
            onPrimaryAction: onAddDocument,
            onSecondaryAction: onOpenEligibility,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatTile(
                  label: 'Verified',
                  value: '$verified',
                  icon: Icons.verified_rounded,
                  color: vc.verified,
                  onTap: () {
                    controller.clearVaultFilters();
                    controller.setSelectedStatus(DocumentStatus.verified);
                    onOpenTab(1);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  label: 'Ready',
                  value: '$ready',
                  icon: Icons.task_alt_rounded,
                  color: vc.ready,
                  onTap: () {
                    controller.clearVaultFilters();
                    controller.setSelectedStatus(DocumentStatus.ready);
                    onOpenTab(1);
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatTile(
                  label: 'Missing',
                  value: '$missing',
                  icon: Icons.error_outline_rounded,
                  color: vc.missing,
                  onTap: () {
                    controller.clearVaultFilters();
                    controller.setSelectedStatus(DocumentStatus.missing);
                    onOpenTab(1);
                  },
                ),
              ),
            ],
          ),
          if (expiring.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: vc.drafting.withValues(alpha: 0.11),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: vc.drafting.withValues(alpha: 0.3)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.schedule_rounded, color: vc.drafting, size: 22),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${expiring.length} record${expiring.length == 1 ? '' : 's'} due within 90 days',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                                color: vc.drafting,
                              ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${expiring.first.title} — ${DateFormatters.expiryLabel(expiring.first.expiryDate!)}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () {
                      controller.clearVaultFilters();
                      onOpenTab(1);
                    },
                    child: const Text('Review'),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 12),
          SizedBox(
            height: 102,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: DocumentCategory.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final cat = DocumentCategory.values[index];
                final count = controller.countByCategory(cat);
                final ratio = controller.categoryReadiness(cat);
                return SizedBox(
                  width: 132,
                  child: Card(
                    child: InkWell(
                      onTap: () {
                        controller.clearVaultFilters();
                        controller.setSelectedCategory(cat);
                        onOpenTab(1);
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(cat.icon, size: 18, color: cat.accentColor),
                                const Spacer(),
                                Text(
                                  '$count',
                                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        color: colors.onSurfaceVariant,
                                      ),
                                ),
                              ],
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cat.label,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                                const SizedBox(height: 5),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(99),
                                  child: LinearProgressIndicator(
                                    value: ratio,
                                    minHeight: 5,
                                    color: cat.accentColor,
                                    backgroundColor:
                                        colors.outlineVariant.withValues(alpha: 0.6),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 22),

          // 3. GUIDANCE SECTION
          _SectionHeader(
            title: 'Guidance',
            subtitle:
                '${controller.completedGuideStepsCount}/${controller.totalGuideStepsCount} steps completed across ${controller.guides.length} playbooks',
            actionLabel: 'See all',
            onAction: () => onOpenTab(2),
          ),
          const SizedBox(height: 10),
          Card(
            color: colors.primary.withValues(alpha: 0.08),
            child: InkWell(
              onTap: onOpenEligibility,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.fact_check_rounded, color: colors.primary),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Eligibility & Readiness Check',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          Text(
                            'Match your stored records to upcoming applications.',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: colors.primary),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                AppRoutes.slide(ServiceInfoScreen(controller: controller)),
              ),
              icon: const Icon(Icons.account_balance_outlined, size: 17),
              label: const Text('Browse Service Information'),
            ),
          ),
          const SizedBox(height: 4),
          for (final guide in featuredGuides) ...[
            GuideCard(
              guide: guide,
              progressRatio: controller.guideProgressRatio(guide),
              isBookmarked: controller.isGuideBookmarked(guide.id),
              onTap: () => Navigator.of(context).push(
                AppRoutes.slide(
                  GuideDetailScreen(controller: controller, guide: guide),
                ),
              ),
              onToggleBookmark: () => controller.toggleGuideBookmark(guide.id),
            ),
            const SizedBox(height: 10),
          ],

          const SizedBox(height: 12),

          // 4. RECENT ACTIVITIES SECTION
          _SectionHeader(
            title: 'Recent Activities',
            subtitle: 'Completed tasks & previously accessed documents',
            actionLabel: 'History',
            onAction: () => Navigator.of(context).push(
              AppRoutes.slide(ActivityHistoryScreen(controller: controller)),
            ),
          ),
          const SizedBox(height: 10),
          if (activities.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'No recent activity yet. Add a document or log a learning note to start tracking progress.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                ),
              ),
            )
          else
            Card(
              child: Column(
                children: [
                  for (var i = 0; i < activities.length; i++) ...[
                    _ActivityRow(entry: activities[i]),
                    if (i != activities.length - 1) const Divider(height: 1, indent: 64),
                  ],
                ],
              ),
            ),

          if (nextItems.isNotEmpty) ...[
            const SizedBox(height: 22),
            _SectionHeader(
              title: 'Needs Attention',
              subtitle: 'Complete missing or in-progress records',
              actionLabel: 'View all',
              onAction: () {
                controller.clearVaultFilters();
                controller.setSelectedStatus(DocumentStatus.missing);
                onOpenTab(1);
              },
            ),
            const SizedBox(height: 10),
            for (final doc in nextItems.take(2)) ...[
              DocumentCard(
                document: doc,
                onTap: () => Navigator.of(context).push(
                  AppRoutes.slide(
                    DocumentDetailScreen(controller: controller, documentId: doc.id),
                  ),
                ),
                onCycleStatus: () => controller.cycleDocumentStatus(doc.id),
              ),
              const SizedBox(height: 10),
            ],
          ],
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
              ),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
        if (actionLabel != null && onAction != null)
          TextButton(onPressed: onAction, child: Text(actionLabel!)),
      ],
    );
  }
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.entry});

  final _ActivityEntry entry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: entry.onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: entry.color.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(entry.icon, size: 19, color: entry.color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${DateFormatters.relativeUpdated(entry.timestamp)} · ${entry.subtitle}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: entry.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                entry.badge,
                style: TextStyle(
                  color: entry.color,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
