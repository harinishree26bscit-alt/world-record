import 'package:material_ui/material_ui.dart';

import '../models/topic_guide.dart';
import '../providers/vault_controller.dart';
import '../routes/app_routes.dart';
import '../theme/vault_colors.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/guide_card.dart';
import 'guide_detail_screen.dart';
import 'procedure_navigator_screen.dart';

/// Dedicated screen displaying all bookmarked guidance topics for fast offline recall.
class BookmarkedGuidesScreen extends StatefulWidget {
  const BookmarkedGuidesScreen({
    super.key,
    required this.controller,
  });

  final VaultController controller;

  @override
  State<BookmarkedGuidesScreen> createState() => _BookmarkedGuidesScreenState();
}

class _BookmarkedGuidesScreenState extends State<BookmarkedGuidesScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _removeBookmark(TopicGuide guide) async {
    await widget.controller.toggleGuideBookmark(guide.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Removed "${guide.title}" from bookmarks.'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () => widget.controller.toggleGuideBookmark(guide.id),
          ),
        ),
      );
  }

  Future<void> _confirmClearAll() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear all bookmarks?'),
        content: const Text(
          'This removes all saved topics from your bookmarks list. Your step progress stays safe.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: context.vaultColors.missing),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.controller.clearBookmarkedGuides();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final saved = c.bookmarkedGuides;
        final filtered = saved.where((g) => g.matchesQuery(_query)).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Saved Bookmarks'),
            actions: [
              if (saved.isNotEmpty)
                IconButton(
                  tooltip: 'Clear all bookmarks',
                  onPressed: _confirmClearAll,
                  icon: const Icon(Icons.bookmark_remove_outlined),
                ),
              const SizedBox(width: 4),
            ],
          ),
          body: Column(
            children: [
              // Summary banner
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF0E1B33), Color(0xFF15294A), Color(0xFF0F2F42)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFF5C46B).withValues(alpha: 0.30),
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(11),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF5C46B).withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.bookmarks_rounded,
                          color: Color(0xFFF5C46B),
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${saved.length} Saved Topic${saved.length == 1 ? '' : 's'}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Quick offline access to your pinned procedures and eligibility guides.',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.74),
                                fontSize: 12,
                                height: 1.35,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (saved.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'Filter bookmarked guides...',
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
              ],

              Expanded(
                child: filtered.isEmpty
                    ? EmptyStateView(
                        icon: Icons.bookmark_border_rounded,
                        title: saved.isEmpty
                            ? 'No bookmarked topics yet'
                            : 'No matching bookmarks',
                        subtitle: saved.isEmpty
                            ? 'Tap the bookmark icon on any Topic Guide to keep it ready here.'
                            : 'Try a different keyword to find your saved guide.',
                        actionLabel: saved.isEmpty ? 'Browse Guides' : 'Clear Search',
                        onAction: () {
                          if (saved.isEmpty) {
                            Navigator.of(context).pop();
                          } else {
                            _searchController.clear();
                            setState(() => _query = '');
                          }
                        },
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final guide = filtered[index];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              GuideCard(
                                guide: guide,
                                progressRatio: c.guideProgressRatio(guide),
                                isBookmarked: true,
                                onTap: () => Navigator.of(context).push(
                                  AppRoutes.slide(
                                    GuideDetailScreen(controller: c, guide: guide),
                                  ),
                                ),
                                onToggleBookmark: () => _removeBookmark(guide),
                              ),
                              const SizedBox(height: 4),
                              Align(
                                alignment: Alignment.centerRight,
                                child: TextButton.icon(
                                  onPressed: () => Navigator.of(context).push(
                                    AppRoutes.slide(
                                      ProcedureNavigatorScreen(
                                        controller: c,
                                        guide: guide,
                                      ),
                                    ),
                                  ),
                                  icon: const Icon(Icons.play_arrow_rounded, size: 17),
                                  label: const Text('Start Walkthrough'),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
