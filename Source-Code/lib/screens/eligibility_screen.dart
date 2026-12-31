import 'package:material_ui/material_ui.dart';

import '../providers/vault_controller.dart';
import '../routes/app_routes.dart';
import '../theme/vault_colors.dart';
import 'guide_detail_screen.dart';

/// Interactive scenario-based Eligibility & Readiness Checker linked to the user's Vault.
class EligibilityScreen extends StatelessWidget {
  const EligibilityScreen({super.key, required this.controller});

  final VaultController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final scenarios = controller.eligibilityScenarios;
        final vc = context.vaultColors;
        final colors = Theme.of(context).colorScheme;

        return Scaffold(
          appBar: AppBar(title: const Text('Eligibility Checker')),
          body: ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            itemCount: scenarios.length,
            separatorBuilder: (_, _) => const SizedBox(height: 14),
            itemBuilder: (context, index) {
              final scenario = scenarios[index];
              final result = controller.evaluateScenario(scenario);
              final accent = result.isReadyToApply ? vc.verified : scenario.category.accentColor;

              return Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: accent.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(scenario.category.icon, color: accent),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  scenario.title,
                                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                                Text(
                                  result.isReadyToApply
                                      ? 'Ready to proceed'
                                      : '${result.readinessPercent}% ready',
                                  style: TextStyle(
                                    color: accent,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '${result.readinessPercent}%',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: accent,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        scenario.description,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: result.readinessRatio,
                          minHeight: 7,
                          color: accent,
                          backgroundColor: colors.outlineVariant.withValues(alpha: 0.6),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Vault Documents (${result.matchedDocuments.length}/${scenario.requiredDocKeywords.length})',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final doc in result.matchedDocuments)
                            Chip(
                              avatar: Icon(Icons.check_circle_rounded, size: 15, color: vc.verified),
                              label: Text(doc, style: const TextStyle(fontSize: 11)),
                              visualDensity: VisualDensity.compact,
                            ),
                          for (final doc in result.missingDocuments)
                            Chip(
                              avatar: Icon(Icons.error_outline_rounded, size: 15, color: vc.missing),
                              label: Text(doc, style: const TextStyle(fontSize: 11)),
                              visualDensity: VisualDensity.compact,
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Eligibility Confirmations',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      for (var q = 0; q < scenario.qualifyingQuestions.length; q++)
                        CheckboxListTile(
                          value: controller.isQuestionConfirmed(scenario.id, q),
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text(scenario.qualifyingQuestions[q]),
                          onChanged: (_) => controller.toggleEligibilityQuestion(scenario.id, q),
                        ),
                      const SizedBox(height: 6),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: () {
                            final guide = controller.guides.firstWhere(
                              (g) => g.id == scenario.guideId,
                              orElse: () => controller.guides.first,
                            );
                            Navigator.of(context).push(
                              AppRoutes.slide(
                                GuideDetailScreen(controller: controller, guide: guide),
                              ),
                            );
                          },
                          icon: const Icon(Icons.menu_book_outlined, size: 17),
                          label: const Text('Open Guide'),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
