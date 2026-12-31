import 'package:material_ui/material_ui.dart';

import '../models/document_category.dart';
import '../providers/vault_controller.dart';
import '../routes/app_routes.dart';
import '../theme/vault_colors.dart';
import '../utils/date_formatters.dart';
import '../widgets/document_card.dart';
import '../widgets/progress_ring_card.dart';
import '../widgets/stat_tile.dart';
import '../widgets/vaulta_logo.dart';
import 'document_detail_screen.dart';
import 'note_form_sheet.dart';

/// Home dashboard bringing readiness metrics, alerts, quick actions, and next steps together.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.controller,
    required this.onOpenTab,
    required this.onAddDocument,
    required this.onOpenEligibility,
  });

  final VaultController controller;
  final ValueChanged<int> onOpenTab;
  final VoidCallback onAddDocument;
  final VoidCallback onOpenEligibility;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final vc = context.vaultColors;
    final verified = controller.countByStatus(DocumentStatus.verified);
    final ready = controller.countByStatus(DocumentStatus.ready);
    final missing = controller.countByStatus(DocumentStatus.missing);
    final expiring = controller.expiringSoonDocuments;
    final nextItems = controller.actionNeededDocuments;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
        children: [
          Row(
            children: [
              const VaultaLogo(size: 40, showWordmark: true, useRasterAsset: true),
              const Spacer(),
              IconButton.filledTonal(
                onPressed: onOpenEligibility,
                tooltip: 'Eligibility Checker',
                icon: const Icon(Icons.fact_check_outlined, size: 20),
              ),
              const SizedBox(width: 6),
              IconButton.filledTonal(
                onPressed: () => onOpenTab(4),
                tooltip: 'Settings',
                icon: const Icon(Icons.tune_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (controller.userProfile != null) ...[
            Text(
              'Welcome back, ${controller.userProfile!.firstName}',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
            ),
            const SizedBox(height: 10),
          ],
          ProgressRingCard(
            readiness: controller.overallReadiness,
            verifiedCount: verified,
            totalCount: controller.documents.length,
            onPrimaryAction: onAddDocument,
            onSecondaryAction: onOpenEligibility,
          ),
          const SizedBox(height: 16),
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
          const SizedBox(height: 18),
          _SectionHeader(
            title: 'Quick Actions',
            subtitle: 'Navigate processes in one tap',
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.shield_outlined,
                  label: 'My Vault',
                  caption: '${controller.documents.length} items',
                  color: colors.primary,
                  onTap: () => onOpenTab(1),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.menu_book_outlined,
                  label: 'Topic Guides',
                  caption: '${controller.guides.length} playbooks',
                  color: const Color(0xFF4F46E5),
                  onTap: () => onOpenTab(2),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _QuickActionCard(
                  icon: Icons.note_add_outlined,
                  label: 'Log Insight',
                  caption: '${controller.notes.length} notes',
                  color: vc.goldAccent,
                  onTap: () => NoteFormSheet.show(context, controller: controller),
                ),
              ),
            ],
          ),
          if (expiring.isNotEmpty) ...[
            const SizedBox(height: 20),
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
                        const SizedBox(height: 3),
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
          const SizedBox(height: 22),
          _SectionHeader(
            title: 'Categories',
            subtitle: 'Readiness by storage group',
            actionLabel: 'See all',
            onAction: () {
              controller.clearVaultFilters();
              onOpenTab(1);
            },
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 106,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: DocumentCategory.values.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final cat = DocumentCategory.values[index];
                final count = controller.countByCategory(cat);
                final ratio = controller.categoryReadiness(cat);
                return SizedBox(
                  width: 136,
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
          if (nextItems.isNotEmpty) ...[
            const SizedBox(height: 22),
            _SectionHeader(
              title: 'Recommended Next Steps',
              subtitle: 'Complete missing or in-progress documents',
              actionLabel: 'Open Vault',
              onAction: () => onOpenTab(1),
            ),
            const SizedBox(height: 10),
            for (final doc in nextItems) ...[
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
          const SizedBox(height: 8),
          Card(
            color: vc.subtleSurface,
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Icon(Icons.school_outlined, color: colors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Guide progress: ${controller.completedGuideStepsCount}/${controller.totalGuideStepsCount} steps · ${controller.completedNotesCount} journal milestones done',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: colors.onSurface,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ),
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

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.caption,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String caption;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 11,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
