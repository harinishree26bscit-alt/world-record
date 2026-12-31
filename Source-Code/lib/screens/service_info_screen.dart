import 'package:material_ui/material_ui.dart';

import '../core/service_catalog.dart';
import '../models/document_category.dart';
import '../models/service_info.dart';
import '../providers/vault_controller.dart';
import '../routes/app_routes.dart';
import '../theme/vault_colors.dart';
import '../widgets/empty_state_view.dart';
import 'document_checklist_screen.dart';
import 'eligibility_screen.dart';
import 'guide_detail_screen.dart';
import 'procedure_navigator_screen.dart';

/// Dedicated Service Information page explaining eligibility, required documents, and processes.
class ServiceInfoScreen extends StatefulWidget {
  const ServiceInfoScreen({
    super.key,
    required this.controller,
  });

  final VaultController controller;

  @override
  State<ServiceInfoScreen> createState() => _ServiceInfoScreenState();
}

class _ServiceInfoScreenState extends State<ServiceInfoScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  DocumentCategory? _selectedCategory;
  String? _expandedServiceId = ServiceCatalog.services.first.id;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ServiceInfo> get _filteredServices {
    return ServiceCatalog.services.where((s) {
      if (_selectedCategory != null && s.category != _selectedCategory) {
        return false;
      }
      return s.matchesQuery(_query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final vc = context.vaultColors;
    final services = _filteredServices;
    final categories = <DocumentCategory>{
      for (final s in ServiceCatalog.services) s.category,
    }.toList();

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Service Information'),
            actions: [
              IconButton(
                tooltip: 'Document Checklist',
                onPressed: () => Navigator.of(context).push(
                  AppRoutes.slide(
                    DocumentChecklistScreen(controller: widget.controller),
                  ),
                ),
                icon: const Icon(Icons.checklist_rtl_rounded),
              ),
              IconButton(
                tooltip: 'Open Eligibility Checker',
                onPressed: () => Navigator.of(context).push(
                  AppRoutes.slide(
                    EligibilityScreen(controller: widget.controller),
                  ),
                ),
                icon: const Icon(Icons.fact_check_outlined),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Column(
            children: [
              // Intro banner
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
                        'ELIGIBILITY · DOCUMENTS · PROCESS',
                        style: TextStyle(
                          color: Color(0xFFF5C46B),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Everything you need before applying',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Review who qualifies, check which required documents are already ready in your Vault, and follow each step clearly.',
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

              // Search bar
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Search services, documents, or eligibility...',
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

              // Category filter chips
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: const Text('All Services'),
                        selected: _selectedCategory == null,
                        onSelected: (_) => setState(() => _selectedCategory = null),
                        visualDensity: VisualDensity.compact,
                      ),
                    ),
                    for (final cat in categories)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          avatar: Icon(cat.icon, size: 15, color: cat.accentColor),
                          label: Text(cat.label),
                          selected: _selectedCategory == cat,
                          onSelected: (_) => setState(
                            () => _selectedCategory = _selectedCategory == cat ? null : cat,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // Service cards
              Expanded(
                child: services.isEmpty
                    ? EmptyStateView(
                        icon: Icons.info_outline_rounded,
                        title: 'No matching services',
                        subtitle: 'Try clearing your search or selecting All Services.',
                        actionLabel: 'Reset Filter',
                        onAction: () {
                          _searchController.clear();
                          setState(() {
                            _query = '';
                            _selectedCategory = null;
                          });
                        },
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                        itemCount: services.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final service = services[index];
                          final expanded = _expandedServiceId == service.id;
                          final readyDocs = service.requiredDocuments
                              .where(widget.controller.hasReadyDocumentNamed)
                              .length;
                          final totalDocs = service.requiredDocuments.length;
                          final allReady = readyDocs == totalDocs;

                          return Card(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () => setState(
                                    () => _expandedServiceId = expanded ? null : service.id,
                                  ),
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
                                                color: service.category.accentColor
                                                    .withValues(alpha: 0.14),
                                                borderRadius: BorderRadius.circular(14),
                                              ),
                                              child: Icon(
                                                service.category.icon,
                                                color: service.category.accentColor,
                                                size: 22,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    service.title,
                                                    style: Theme.of(context)
                                                        .textTheme
                                                        .titleMedium
                                                        ?.copyWith(
                                                          fontWeight: FontWeight.w800,
                                                          letterSpacing: -0.2,
                                                        ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    '${service.category.label} · ${service.estimatedTimeline}',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w700,
                                                      color: service.category.accentColor,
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
                                        const SizedBox(height: 10),
                                        Text(
                                          service.summary,
                                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                color: colors.onSurfaceVariant,
                                                height: 1.38,
                                              ),
                                        ),
                                        const SizedBox(height: 10),
                                        Wrap(
                                          spacing: 8,
                                          runSpacing: 6,
                                          children: [
                                            _InfoBadge(
                                              icon: Icons.folder_copy_outlined,
                                              label: '$readyDocs/$totalDocs docs ready',
                                              color: allReady ? vc.verified : vc.drafting,
                                            ),
                                            _InfoBadge(
                                              icon: Icons.hub_outlined,
                                              label: service.applicationChannel,
                                              color: colors.primary,
                                            ),
                                          ],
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
                                        _SubHeading(
                                          icon: Icons.verified_user_outlined,
                                          label: 'Eligibility Criteria',
                                          color: colors.primary,
                                        ),
                                        const SizedBox(height: 6),
                                        for (final point in service.eligibilityPoints)
                                          _PointLine(
                                            icon: Icons.check_rounded,
                                            text: point,
                                            color: colors.primary,
                                          ),
                                        const SizedBox(height: 14),
                                        _SubHeading(
                                          icon: Icons.folder_copy_outlined,
                                          label: 'Required Documents (Vault Status)',
                                          color: service.category.accentColor,
                                        ),
                                        const SizedBox(height: 6),
                                        for (final req in service.requiredDocuments)
                                          Builder(
                                            builder: (_) {
                                              final ready = widget.controller
                                                  .hasReadyDocumentNamed(req);
                                              return _PointLine(
                                                icon: ready
                                                    ? Icons.check_circle_rounded
                                                    : Icons.error_outline_rounded,
                                                text: ready
                                                    ? '$req — Ready in Vault'
                                                    : '$req — Pending / Missing',
                                                color: ready ? vc.verified : vc.drafting,
                                              );
                                            },
                                          ),
                                        const SizedBox(height: 14),
                                        _SubHeading(
                                          icon: Icons.route_outlined,
                                          label: 'Application Process',
                                          color: vc.goldAccent,
                                        ),
                                        const SizedBox(height: 8),
                                        for (final step in service.applicationSteps)
                                          Padding(
                                            padding: const EdgeInsets.only(bottom: 10),
                                            child: Row(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Container(
                                                  width: 24,
                                                  height: 24,
                                                  alignment: Alignment.center,
                                                  decoration: BoxDecoration(
                                                    color: colors.primary.withValues(alpha: 0.14),
                                                    shape: BoxShape.circle,
                                                  ),
                                                  child: Text(
                                                    '${step.stepNumber}',
                                                    style: TextStyle(
                                                      color: colors.primary,
                                                      fontSize: 12,
                                                      fontWeight: FontWeight.w800,
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 10),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        step.title,
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .bodyMedium
                                                            ?.copyWith(
                                                              fontWeight: FontWeight.w700,
                                                            ),
                                                      ),
                                                      Text(
                                                        step.detail,
                                                        style: Theme.of(context)
                                                            .textTheme
                                                            .bodySmall
                                                            ?.copyWith(
                                                              color: colors.onSurfaceVariant,
                                                              height: 1.35,
                                                            ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        Container(
                                          width: double.infinity,
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: vc.subtleSurface,
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.payments_outlined,
                                                size: 16,
                                                color: colors.onSurfaceVariant,
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(
                                                  'Fees & Note: ${service.feeNote}',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodySmall
                                                      ?.copyWith(
                                                        color: colors.onSurfaceVariant,
                                                      ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: OutlinedButton.icon(
                                                onPressed: () => Navigator.of(context).push(
                                                  AppRoutes.slide(
                                                    EligibilityScreen(
                                                      controller: widget.controller,
                                                    ),
                                                  ),
                                                ),
                                                icon: const Icon(
                                                  Icons.fact_check_outlined,
                                                  size: 17,
                                                ),
                                                label: const Text('Check Readiness'),
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: FilledButton.tonalIcon(
                                                icon: const Icon(
                                                  Icons.play_arrow_rounded,
                                                  size: 18,
                                                ),
                                                label: const Text('Walkthrough'),
                                                onPressed: () {
                                                  final guide = widget.controller.guides
                                                      .firstWhere(
                                                    (g) => g.id == service.guideId,
                                                    orElse: () =>
                                                        widget.controller.guides.first,
                                                  );
                                                  Navigator.of(context).push(
                                                    AppRoutes.slide(
                                                      ProcedureNavigatorScreen(
                                                        controller: widget.controller,
                                                        guide: guide,
                                                      ),
                                                    ),
                                                  );
                                                },
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: [
                                            TextButton.icon(
                                              onPressed: () => Navigator.of(context).push(
                                                AppRoutes.slide(
                                                  DocumentChecklistScreen(
                                                    controller: widget.controller,
                                                    initialServiceId: service.id,
                                                  ),
                                                ),
                                              ),
                                              icon: const Icon(
                                                Icons.checklist_rtl_rounded,
                                                size: 16,
                                              ),
                                              label: const Text('Checklist'),
                                            ),
                                            TextButton.icon(
                                              onPressed: () {
                                                final guide = widget.controller.guides
                                                    .firstWhere(
                                                  (g) => g.id == service.guideId,
                                                  orElse: () =>
                                                      widget.controller.guides.first,
                                                );
                                                Navigator.of(context).push(
                                                  AppRoutes.slide(
                                                    GuideDetailScreen(
                                                      controller: widget.controller,
                                                      guide: guide,
                                                    ),
                                                  ),
                                                );
                                              },
                                              icon: const Icon(
                                                Icons.menu_book_outlined,
                                                size: 16,
                                              ),
                                              label: const Text('View Full Guide'),
                                            ),
                                          ],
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
      },
    );
  }
}

class _InfoBadge extends StatelessWidget {
  const _InfoBadge({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12.5, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SubHeading extends StatelessWidget {
  const _SubHeading({
    required this.icon,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(width: 7),
        Text(
          label,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
      ],
    );
  }
}

class _PointLine extends StatelessWidget {
  const _PointLine({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.38),
            ),
          ),
        ],
      ),
    );
  }
}
