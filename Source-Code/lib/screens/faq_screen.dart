import 'package:material_ui/material_ui.dart';

import '../core/faq_catalog.dart';
import '../models/faq_item.dart';
import '../providers/vault_controller.dart';
import '../routes/app_routes.dart';
import '../theme/vault_colors.dart';
import '../widgets/empty_state_view.dart';
import 'document_checklist_screen.dart';
import 'eligibility_screen.dart';
import 'guide_detail_screen.dart';
import 'service_info_screen.dart';
import 'settings_screen.dart';
import 'vault_screen.dart';

/// Searchable Frequently Asked Questions section with simple answers and helpful references.
class FaqScreen extends StatefulWidget {
  const FaqScreen({
    super.key,
    required this.controller,
  });

  final VaultController controller;

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String? _selectedTopic;
  String? _expandedId = FaqCatalog.items.first.id;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<FaqItem> get _filteredItems {
    return FaqCatalog.items.where((item) {
      if (_selectedTopic != null && item.topic != _selectedTopic) return false;
      return item.matchesQuery(_query);
    }).toList();
  }

  void _openReference(FaqItem item) {
    final nav = Navigator.of(context);
    final c = widget.controller;
    switch (item.referenceTarget) {
      case FaqReferenceTarget.guides:
        if (item.guideId != null) {
          final guide = c.guides.firstWhere(
            (g) => g.id == item.guideId,
            orElse: () => c.guides.first,
          );
          nav.push(AppRoutes.slide(GuideDetailScreen(controller: c, guide: guide)));
          return;
        }
        nav.pop();
      case FaqReferenceTarget.serviceInfo:
        nav.push(AppRoutes.slide(ServiceInfoScreen(controller: c)));
      case FaqReferenceTarget.checklist:
        nav.push(AppRoutes.slide(DocumentChecklistScreen(controller: c)));
      case FaqReferenceTarget.eligibility:
        nav.push(AppRoutes.slide(EligibilityScreen(controller: c)));
      case FaqReferenceTarget.vault:
        nav.push(AppRoutes.slide(VaultScreen(controller: c)));
      case FaqReferenceTarget.settings:
        nav.push(AppRoutes.slide(SettingsScreen(controller: c)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final vc = context.vaultColors;
    final items = _filteredItems;

    return Scaffold(
      appBar: AppBar(title: const Text('Help & FAQ')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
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
                  color: const Color(0xFF2DD4BF).withValues(alpha: 0.25),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'FREQUENTLY ASKED QUESTIONS',
                    style: TextStyle(
                      color: Color(0xFFF5C46B),
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Simple answers, right when you need them',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 17.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.2,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Every answer includes a direct reference link to the matching VAULTA guide, checklist, or tool.',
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Search questions about storage, KYC, privacy...',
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
          SizedBox(
            height: 38,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('All'),
                    selected: _selectedTopic == null,
                    onSelected: (_) => setState(() => _selectedTopic = null),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                for (final topic in FaqCatalog.topics)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(topic),
                      selected: _selectedTopic == topic,
                      onSelected: (_) => setState(
                        () => _selectedTopic = _selectedTopic == topic ? null : topic,
                      ),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: items.isEmpty
                ? EmptyStateView(
                    icon: Icons.help_outline_rounded,
                    title: 'No matching questions',
                    subtitle: 'Try a simpler keyword or browse All topics.',
                    actionLabel: 'Reset Filter',
                    onAction: () {
                      _searchController.clear();
                      setState(() {
                        _query = '';
                        _selectedTopic = null;
                      });
                    },
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = items[index];
                      final expanded = _expandedId == item.id;
                      return Card(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () => setState(
                                () => _expandedId = expanded ? null : item.id,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: colors.primary.withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        Icons.help_outline_rounded,
                                        size: 18,
                                        color: colors.primary,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.topic.toUpperCase(),
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 0.9,
                                              color: colors.primary,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            item.question,
                                            style: Theme.of(context)
                                                .textTheme
                                                .titleSmall
                                                ?.copyWith(
                                                  fontWeight: FontWeight.w800,
                                                  height: 1.3,
                                                ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      expanded
                                          ? Icons.keyboard_arrow_up_rounded
                                          : Icons.keyboard_arrow_down_rounded,
                                      color: colors.onSurfaceVariant,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (expanded) ...[
                              const Divider(height: 1),
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.answer,
                                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                            color: colors.onSurface,
                                            height: 1.48,
                                          ),
                                    ),
                                    const SizedBox(height: 12),
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: vc.subtleSurface,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: colors.outlineVariant.withValues(alpha: 0.8),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.link_rounded,
                                            size: 18,
                                            color: vc.goldAccent,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  item.referenceLabel,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelLarge
                                                      ?.copyWith(
                                                        fontWeight: FontWeight.w800,
                                                        color: colors.primary,
                                                      ),
                                                ),
                                                Text(
                                                  item.referenceNote,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall
                                                      ?.copyWith(
                                                        color: colors.onSurfaceVariant,
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: () => _openReference(item),
                                            child: const Text('Open'),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
