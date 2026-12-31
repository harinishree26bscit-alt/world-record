import 'package:material_ui/material_ui.dart';

import '../models/journal_note.dart';
import '../models/topic_guide.dart';
import '../providers/vault_controller.dart';
import '../theme/vault_colors.dart';

/// Interactive one-step-at-a-time walkthrough helping users prepare and complete procedures.
class ProcedureNavigatorScreen extends StatefulWidget {
  const ProcedureNavigatorScreen({
    super.key,
    required this.controller,
    required this.guide,
  });

  final VaultController controller;
  final TopicGuide guide;

  @override
  State<ProcedureNavigatorScreen> createState() => _ProcedureNavigatorScreenState();
}

class _ProcedureNavigatorScreenState extends State<ProcedureNavigatorScreen> {
  int _activeIndex = 0;

  @override
  void initState() {
    super.initState();
    final completed = widget.controller.completedStepsFor(widget.guide.id);
    for (var i = 0; i < widget.guide.steps.length; i++) {
      if (!completed.contains(i)) {
        _activeIndex = i;
        break;
      }
    }
  }

  String _phaseLabel(int index, int total) {
    if (total <= 1) return 'STEP';
    final ratio = index / (total - 1);
    if (ratio < 0.25) return 'PREPARE';
    if (ratio < 0.55) return 'VERIFY';
    if (ratio < 0.85) return 'SUBMIT';
    return 'ARCHIVE';
  }

  Future<void> _markAndAdvance() async {
    final completed = widget.controller.completedStepsFor(widget.guide.id);
    if (!completed.contains(_activeIndex)) {
      await widget.controller.toggleGuideStep(widget.guide.id, _activeIndex);
    }
    if (_activeIndex < widget.guide.steps.length - 1) {
      setState(() => _activeIndex++);
    }
  }

  Future<void> _logCompletionToJournal() async {
    await widget.controller.addNote(
      JournalNote(
        id: 'note-${DateTime.now().microsecondsSinceEpoch}',
        title: 'Completed: ${widget.guide.title}',
        body:
            'Walked through all ${widget.guide.steps.length} preparation steps for ${widget.guide.title}. ${widget.guide.officialTip}',
        tag: NoteTag.verified,
        linkedCategory: widget.guide.category,
        isCompleted: true,
        updatedAt: DateTime.now(),
      ),
    );
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Procedure completion saved to Learning Journal.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final guide = widget.guide;
    final accent = guide.category.accentColor;

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final colors = Theme.of(context).colorScheme;
        final vc = context.vaultColors;
        final completed = widget.controller.completedStepsFor(guide.id);
        final allDone = completed.length >= guide.steps.length && guide.steps.isNotEmpty;
        final currentDone = completed.contains(_activeIndex);
        final total = guide.steps.length;
        final progress = total == 0 ? 1.0 : completed.length / total;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Guided Walkthrough'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text(
                    '${completed.length}/$total done',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: accent,
                        ),
                  ),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              // Overall progress header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      guide.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 7,
                        color: allDone ? vc.verified : accent,
                        backgroundColor: colors.outlineVariant.withValues(alpha: 0.6),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 36,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: total,
                        separatorBuilder: (_, _) => const SizedBox(width: 8),
                        itemBuilder: (_, idx) {
                          final isSelected = idx == _activeIndex;
                          final isDone = completed.contains(idx);
                          return ChoiceChip(
                            label: Text(isDone ? '✓ Step ${idx + 1}' : 'Step ${idx + 1}'),
                            selected: isSelected,
                            onSelected: (_) => setState(() => _activeIndex = idx),
                            visualDensity: VisualDensity.compact,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  children: [
                    // Active step spotlight card
                    AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: Container(
                        key: ValueKey(_activeIndex),
                        width: double.infinity,
                        padding: const EdgeInsets.all(22),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              Color(0xFF0E1B33),
                              Color(0xFF15294A),
                              Color(0xFF0F2F42),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: (currentDone ? vc.verified : const Color(0xFF2DD4BF))
                                .withValues(alpha: 0.35),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF5C46B).withValues(alpha: 0.16),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    '${_phaseLabel(_activeIndex, total)} · STEP ${_activeIndex + 1} OF $total',
                                    style: const TextStyle(
                                      color: Color(0xFFF5C46B),
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 1.0,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                if (currentDone)
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    color: Color(0xFF34D399),
                                    size: 22,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              guide.steps[_activeIndex],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                height: 1.32,
                                letterSpacing: -0.2,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Pro Tip: ${guide.officialTip}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.74),
                                fontSize: 12.5,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Required documents readiness reminder
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Documents Needed for This Procedure',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            const SizedBox(height: 10),
                            for (final req in guide.requiredDocuments)
                              Builder(
                                builder: (_) {
                                  final ready = widget.controller.hasReadyDocumentNamed(req);
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4),
                                    child: Row(
                                      children: [
                                        Icon(
                                          ready
                                              ? Icons.check_circle_rounded
                                              : Icons.error_outline_rounded,
                                          size: 17,
                                          color: ready ? vc.verified : vc.drafting,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            req,
                                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                          ),
                                        ),
                                        Text(
                                          ready ? 'Ready' : 'Pending',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            color: ready ? vc.verified : vc.drafting,
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),
                    ),

                    if (allDone) ...[
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: vc.verified.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: vc.verified.withValues(alpha: 0.35)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.verified_rounded, color: vc.verified),
                                const SizedBox(width: 8),
                                Text(
                                  'All steps completed!',
                                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                        color: vc.verified,
                                        fontWeight: FontWeight.w800,
                                      ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Save this milestone to your Learning Journal so you can track what you finished.',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                            ),
                            const SizedBox(height: 10),
                            FilledButton.tonalIcon(
                              onPressed: _logCompletionToJournal,
                              icon: const Icon(Icons.bookmark_added_outlined, size: 18),
                              label: const Text('Log Completion to Journal'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Bottom step controls
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Row(
                    children: [
                      OutlinedButton(
                        onPressed: _activeIndex > 0
                            ? () => setState(() => _activeIndex--)
                            : null,
                        child: const Text('Previous'),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _markAndAdvance,
                          icon: Icon(
                            _activeIndex < total - 1
                                ? Icons.arrow_forward_rounded
                                : Icons.check_circle_outline_rounded,
                          ),
                          label: Text(
                            _activeIndex < total - 1
                                ? (currentDone ? 'Next Step' : 'Mark Done & Next')
                                : (currentDone ? 'Completed' : 'Finish Procedure'),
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
      },
    );
  }
}
