import 'package:material_ui/material_ui.dart';

import '../providers/vault_controller.dart';
import '../routes/app_routes.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/guide_card.dart';
import 'bookmarked_guides_screen.dart';
import 'document_checklist_screen.dart';
import 'faq_screen.dart';
import 'guide_detail_screen.dart';
import 'service_info_screen.dart';

/// Hub presenting topic-specific service guidance and quick access to eligibility checks.
class GuidesScreen extends StatefulWidget {
  const GuidesScreen({
    super.key,
    required this.controller,
    required this.onOpenEligibility,
  });

  final VaultController controller;
  final VoidCallback onOpenEligibility;

  @override
  State<GuidesScreen> createState() => _GuidesScreenState();
}

class _GuidesScreenState extends State<GuidesScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.controller.guideQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final guides = c.filteredGuides;
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Topic Guides'),
        actions: [
          IconButton(
            tooltip: 'Help & FAQ',
            onPressed: () => Navigator.of(context).push(
              AppRoutes.slide(FaqScreen(controller: c)),
            ),
            icon: const Icon(Icons.help_outline_rounded),
          ),
          IconButton(
            tooltip: 'Document Checklist',
            onPressed: () => Navigator.of(context).push(
              AppRoutes.slide(DocumentChecklistScreen(controller: c)),
            ),
            icon: const Icon(Icons.checklist_rtl_rounded),
          ),
          IconButton(
            tooltip: 'Saved Bookmarks (${c.bookmarkedGuidesCount})',
            onPressed: () => Navigator.of(context).push(
              AppRoutes.slide(BookmarkedGuidesScreen(controller: c)),
            ),
            icon: Icon(
              c.bookmarkedGuidesCount > 0
                  ? Icons.bookmarks_rounded
                  : Icons.bookmarks_outlined,
            ),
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
              onChanged: c.setGuideQuery,
              decoration: InputDecoration(
                hintText: 'Search eligibility, passport, tax, KYC...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: c.guideQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          c.setGuideQuery('');
                        },
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Card(
                    color: colors.primary.withValues(alpha: 0.09),
                    child: InkWell(
                      onTap: widget.onOpenEligibility,
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(13),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.fact_check_rounded, color: colors.primary, size: 22),
                            const SizedBox(height: 6),
                            Text(
                              'Eligibility Check',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            Text(
                              'Match Vault docs',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    fontSize: 11.5,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Card(
                    color: const Color(0xFF4F46E5).withValues(alpha: 0.09),
                    child: InkWell(
                      onTap: () => Navigator.of(context).push(
                        AppRoutes.slide(ServiceInfoScreen(controller: c)),
                      ),
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(13),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.account_balance_outlined,
                              color: Color(0xFF4F46E5),
                              size: 22,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Service Info',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            Text(
                              'Eligibility & steps',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    fontSize: 11.5,
                                  ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('All Topics'),
                    selected: c.selectedGuideCategory == null,
                    onSelected: (_) => c.setSelectedGuideCategory(null),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                for (final cat in c.availableGuideCategories)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      avatar: Icon(cat.icon, size: 15, color: cat.accentColor),
                      label: Text(cat.label),
                      selected: c.selectedGuideCategory == cat,
                      onSelected: (_) => c.setSelectedGuideCategory(cat),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Simple, step-by-step explanations covering eligibility, required documents, timelines, and common mistakes.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                    height: 1.38,
                  ),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: guides.isEmpty
                ? EmptyStateView(
                    icon: Icons.menu_book_outlined,
                    title: c.bookmarkedOnly ? 'No bookmarked guides' : 'No matching guides',
                    subtitle: c.bookmarkedOnly
                        ? 'Bookmark guides you refer to often to keep them handy here.'
                        : 'Try a different topic keyword.',
                    actionLabel: c.bookmarkedOnly ? 'Show All Guides' : null,
                    onAction: c.bookmarkedOnly ? c.toggleBookmarkedOnly : null,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                    itemCount: guides.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final guide = guides[index];
                      return GuideCard(
                        guide: guide,
                        progressRatio: c.guideProgressRatio(guide),
                        isBookmarked: c.isGuideBookmarked(guide.id),
                        onTap: () => Navigator.of(context).push(
                          AppRoutes.slide(
                            GuideDetailScreen(controller: c, guide: guide),
                          ),
                        ),
                        onToggleBookmark: () => c.toggleGuideBookmark(guide.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
