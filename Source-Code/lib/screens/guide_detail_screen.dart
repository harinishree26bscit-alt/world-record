import 'package:material_ui/material_ui.dart';

import '../models/journal_note.dart';
import '../models/topic_guide.dart';
import '../providers/vault_controller.dart';
import '../routes/app_routes.dart';
import '../theme/vault_colors.dart';
import 'procedure_navigator_screen.dart';

/// Detailed topic playbook with eligibility criteria, Vault-linked docs, and interactive steps.
class GuideDetailScreen extends StatelessWidget {
  const GuideDetailScreen({
    super.key,
    required this.controller,
    required this.guide,
  });

  final VaultController controller;
  final TopicGuide guide;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final colors = Theme.of(context).colorScheme;
        final vc = context.vaultColors;
        final accent = guide.category.accentColor;
        final completed = controller.completedStepsFor(guide.id);
        final ratio = controller.guideProgressRatio(guide);
        final bookmarked = controller.isGuideBookmarked(guide.id);

        return Scaffold(
          appBar: AppBar(
            title: Text(guide.category.label),
            actions: [
              IconButton(
                tooltip: bookmarked ? 'Remove bookmark' : 'Bookmark guide',
                onPressed: () => controller.toggleGuideBookmark(guide.id),
                icon: Icon(
                  bookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  color: bookmarked ? vc.goldAccent : null,
                ),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Icon(guide.category.icon, color: accent, size: 24),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              guide.title,
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.3,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        guide.subtitle,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.4,
                            ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: LinearProgressIndicator(
                                value: ratio,
                                minHeight: 7,
                                color: accent,
                                backgroundColor: colors.outlineVariant.withValues(alpha: 0.6),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            '${completed.length}/${guide.steps.length} done',
                            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => Navigator.of(context).push(
                            AppRoutes.slide(
                              ProcedureNavigatorScreen(
                                controller: controller,
                                guide: guide,
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('Start Step-by-Step Walkthrough'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              _GuideSectionCard(
                title: 'Eligibility Criteria',
                icon: Icons.verified_user_outlined,
                accent: colors.primary,
                children: [
                  for (final item in guide.eligibilityCriteria)
                    _BulletRow(text: item, icon: Icons.check_rounded, color: colors.primary),
                ],
              ),
              const SizedBox(height: 14),
              _GuideSectionCard(
                title: 'Required Documents (Vault Match)',
                icon: Icons.folder_copy_outlined,
                accent: accent,
                children: [
                  for (final docName in guide.requiredDocuments)
                    Builder(
                      builder: (_) {
                        final hasIt = controller.hasReadyDocumentNamed(docName);
                        return _BulletRow(
                          text: hasIt ? '$docName — Ready in Vault' : '$docName — Needs attention',
                          icon: hasIt ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                          color: hasIt ? vc.verified : vc.drafting,
                        );
                      },
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.checklist_rounded, color: colors.primary, size: 20),
                          const SizedBox(width: 8),
                          Text(
                            'Step-by-Step Process',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      for (var i = 0; i < guide.steps.length; i++)
                        CheckboxListTile(
                          value: completed.contains(i),
                          contentPadding: EdgeInsets.zero,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(
                            guide.steps[i],
                            style: TextStyle(
                              fontSize: 14,
                              decoration:
                                  completed.contains(i) ? TextDecoration.lineThrough : null,
                              color: completed.contains(i)
                                  ? colors.onSurfaceVariant
                                  : colors.onSurface,
                            ),
                          ),
                          onChanged: (_) => controller.toggleGuideStep(guide.id, i),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              _GuideSectionCard(
                title: 'Common Pitfalls to Avoid',
                icon: Icons.warning_amber_rounded,
                accent: vc.drafting,
                children: [
                  for (final pitfall in guide.commonPitfalls)
                    _BulletRow(
                      text: pitfall,
                      icon: Icons.info_outline_rounded,
                      color: vc.drafting,
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: vc.goldAccent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: vc.goldAccent.withValues(alpha: 0.35)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.tips_and_updates_outlined, color: vc.goldAccent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'PRO TIP',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.0,
                              color: vc.goldAccent,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            guide.officialTip,
                            style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.38),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.tonalIcon(
                onPressed: () async {
                  await controller.addNote(
                    JournalNote(
                      id: 'note-${DateTime.now().microsecondsSinceEpoch}',
                      title: 'Takeaway: ${guide.title}',
                      body: guide.officialTip,
                      tag: NoteTag.insight,
                      linkedCategory: guide.category,
                      updatedAt: DateTime.now(),
                    ),
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Saved tip to your Learning Journal.'),
                    ),
                  );
                },
                icon: const Icon(Icons.bookmark_add_outlined),
                label: const Text('Save Key Takeaway to Journal'),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GuideSectionCard extends StatelessWidget {
  const _GuideSectionCard({
    required this.title,
    required this.icon,
    required this.accent,
    required this.children,
  });

  final String title;
  final IconData icon;
  final Color accent;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: accent, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _BulletRow extends StatelessWidget {
  const _BulletRow({
    required this.text,
    required this.icon,
    required this.color,
  });

  final String text;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}
