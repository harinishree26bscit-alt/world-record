import 'package:material_ui/material_ui.dart';

import '../theme/vault_colors.dart';
import '../widgets/vaulta_logo.dart';

class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.eyebrow,
    required this.title,
    required this.description,
    required this.accent,
    required this.highlights,
    required this.visualBuilder,
  });

  final String eyebrow;
  final String title;
  final String description;
  final Color accent;
  final List<(IconData, String)> highlights;
  final Widget Function(BuildContext context, Color accent) visualBuilder;
}

/// Three-step onboarding introducing Document Storage, Topic-Specific Guidance, and Activity Records.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.onComplete,
    this.isPreview = false,
  });

  final VoidCallback onComplete;
  final bool isPreview;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  late final List<_OnboardingSlideData> _slides = [
    _OnboardingSlideData(
      eyebrow: 'DOCUMENT STORAGE',
      title: 'Keep every record organized in one calm vault',
      description:
          'Store details for identity, travel, education, financial, and health documents locally with status badges, storage locations, and expiry alerts.',
      accent: const Color(0xFF0D9488),
      highlights: const [
        (Icons.category_outlined, '10 structured categories including Personal, Educational & Government'),
        (Icons.schedule_rounded, '90-day renewal and expiry alerts before deadlines'),
        (Icons.lock_outline_rounded, 'Offline-first on-device storage with zero sign-up'),
      ],
      visualBuilder: _buildStorageVisual,
    ),
    _OnboardingSlideData(
      eyebrow: 'TOPIC-SPECIFIC GUIDANCE',
      title: 'Follow clear eligibility rules and step checklists',
      description:
          'No more guessing what is required. Open curated playbooks that explain criteria, link straight to your Vault, and highlight common pitfalls.',
      accent: const Color(0xFF4F46E5),
      highlights: const [
        (Icons.fact_check_outlined, 'Scenario-based eligibility & readiness checker'),
        (Icons.folder_copy_outlined, 'Required document lists matched to your Vault'),
        (Icons.tips_and_updates_outlined, 'Practical step trackers, timelines, and pro tips'),
      ],
      visualBuilder: _buildGuidanceVisual,
    ),
    _OnboardingSlideData(
      eyebrow: 'ACTIVITY RECORDS',
      title: 'Capture what you learned, completed, or plan next',
      description:
          'Build a personal progress trail in your Learning Journal with tagged notes, pinned takeaways, completed milestones, and exportable summaries.',
      accent: const Color(0xFFC79334),
      highlights: const [
        (Icons.edit_note_rounded, 'Log insights, action items, reminders, and milestones'),
        (Icons.push_pin_outlined, 'Pin high-priority takeaways and tick items complete'),
        (Icons.copy_all_rounded, 'Copy a clean plain-text readiness report anytime'),
      ],
      visualBuilder: _buildActivityVisual,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_currentIndex < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    } else {
      widget.onComplete();
    }
  }

  void _back() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isLast = _currentIndex == _slides.length - 1;
    final activeAccent = _slides[_currentIndex].accent;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Top bar with logo and Skip action
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
              child: Row(
                children: [
                  const VaultaLogo(size: 32, showWordmark: true, useRasterAsset: true),
                  const Spacer(),
                  TextButton(
                    onPressed: widget.onComplete,
                    child: Text(widget.isPreview ? 'Close' : 'Skip'),
                  ),
                ],
              ),
            ),

            // Slide pages
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _slides.length,
                onPageChanged: (index) => setState(() => _currentIndex = index),
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(22, 16, 22, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        slide.visualBuilder(context, slide.accent),
                        const SizedBox(height: 26),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: slide.accent.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            slide.eyebrow,
                            style: TextStyle(
                              color: slide.accent,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          slide.title,
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                                height: 1.18,
                              ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          slide.description,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                                height: 1.48,
                              ),
                        ),
                        const SizedBox(height: 18),
                        for (final (icon, label) in slide.highlights)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: slide.accent.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(icon, size: 17, color: slide.accent),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      label,
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),

            // Bottom indicator + navigation buttons
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 8, 22, 22),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(_slides.length, (i) {
                      final active = i == _currentIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 240),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        height: 7,
                        width: active ? 28 : 7,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(99),
                          color: active
                              ? activeAccent
                              : colors.outlineVariant,
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      if (_currentIndex > 0) ...[
                        OutlinedButton(
                          onPressed: _back,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text('Back'),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _next,
                          style: FilledButton.styleFrom(
                            backgroundColor: activeAccent,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          icon: Icon(
                            isLast ? Icons.arrow_forward_rounded : Icons.navigate_next_rounded,
                          ),
                          label: Text(
                            isLast
                                ? (widget.isPreview ? 'Finish Tour' : 'Get Started')
                                : 'Next',
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _buildStorageVisual(BuildContext context, Color accent) {
    return _VisualCanvas(
      accent: accent,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _MockRow(
            icon: Icons.badge_outlined,
            title: 'National Identity Card',
            meta: 'Home Safe · Verified',
            badge: 'Ready',
            badgeColor: const Color(0xFF34D399),
          ),
          const SizedBox(height: 10),
          _MockRow(
            icon: Icons.flight_takeoff_outlined,
            title: 'International Passport',
            meta: 'Fireproof Folder · Due in 2 mo',
            badge: 'Alert',
            badgeColor: const Color(0xFFF5C46B),
          ),
          const SizedBox(height: 10),
          _MockRow(
            icon: Icons.account_balance_outlined,
            title: 'Tax Identification Card',
            meta: 'DigiLocker · Verified',
            badge: 'Synced',
            badgeColor: const Color(0xFF2DD4BF),
          ),
        ],
      ),
    );
  }

  static Widget _buildGuidanceVisual(BuildContext context, Color accent) {
    return _VisualCanvas(
      accent: accent,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF2DD4BF).withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(99),
                ),
                child: const Text(
                  'PASSPORT RENEWAL GUIDE',
                  style: TextStyle(
                    color: Color(0xFF99F6E4),
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.9,
                  ),
                ),
              ),
              const Spacer(),
              const Text(
                '85% Match',
                style: TextStyle(
                  color: Color(0xFFF5C46B),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const _CheckPreview(label: 'Eligibility rules verified', done: true),
          const SizedBox(height: 8),
          const _CheckPreview(label: 'Address proof under 90 days', done: true),
          const SizedBox(height: 8),
          const _CheckPreview(label: 'Birth certificate reissue requested', done: false),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: 0.72,
              minHeight: 6,
              backgroundColor: Colors.white.withValues(alpha: 0.14),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF2DD4BF)),
            ),
          ),
        ],
      ),
    );
  }

  static Widget _buildActivityVisual(BuildContext context, Color accent) {
    return _VisualCanvas(
      accent: accent,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          _MockRow(
            icon: Icons.lightbulb_outline_rounded,
            title: 'Passport timing insight',
            meta: 'Pinned · 6h ago',
            badge: 'Insight',
            badgeColor: Color(0xFF2DD4BF),
          ),
          SizedBox(height: 10),
          _MockRow(
            icon: Icons.verified_outlined,
            title: 'Tax ID linked to bank',
            meta: 'Milestone completed · 3d ago',
            badge: 'Done',
            badgeColor: Color(0xFF34D399),
          ),
          SizedBox(height: 10),
          _MockRow(
            icon: Icons.notifications_active_outlined,
            title: 'Pick up sealed transcript',
            meta: 'Action item · Education',
            badge: 'Next',
            badgeColor: Color(0xFFF5C46B),
          ),
        ],
      ),
    );
  }
}

class _VisualCanvas extends StatelessWidget {
  const _VisualCanvas({required this.accent, required this.child});

  final Color accent;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0E1B33), Color(0xFF15294A), Color(0xFF0F2F42)],
        ),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: accent.withValues(alpha: 0.35),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: context.vaultColors.vaultNavy.withValues(alpha: 0.18),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _MockRow extends StatelessWidget {
  const _MockRow({
    required this.icon,
    required this.title,
    required this.meta,
    required this.badge,
    required this.badgeColor,
  });

  final IconData icon;
  final String title;
  final String meta;
  final String badge;
  final Color badgeColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: badgeColor),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.65),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(99),
            ),
            child: Text(
              badge,
              style: TextStyle(
                color: badgeColor,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckPreview extends StatelessWidget {
  const _CheckPreview({required this.label, required this.done});

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
          size: 18,
          color: done ? const Color(0xFF34D399) : Colors.white54,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              color: done ? Colors.white : Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
