import 'package:material_ui/material_ui.dart';

import '../models/document_category.dart';
import '../providers/vault_controller.dart';
import '../routes/app_routes.dart';
import '../widgets/document_card.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/vault_filter_bar.dart';
import 'document_detail_screen.dart';
import 'document_form_sheet.dart';

/// Full offline document storage manager with search, category/status filters, and sorting.
class VaultScreen extends StatefulWidget {
  const VaultScreen({super.key, required this.controller});

  final VaultController controller;

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.controller.vaultQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final items = c.filteredDocuments;
    final colors = Theme.of(context).colorScheme;

    if (_searchController.text != c.vaultQuery) {
      _searchController.value = _searchController.value.copyWith(
        text: c.vaultQuery,
        selection: TextSelection.collapsed(offset: c.vaultQuery.length),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Document Vault'),
        actions: [
          PopupMenuButton<VaultSortOption>(
            tooltip: 'Sort documents',
            icon: const Icon(Icons.sort_rounded),
            initialValue: c.sortOption,
            onSelected: c.setSortOption,
            itemBuilder: (_) => const [
              PopupMenuItem(value: VaultSortOption.updated, child: Text('Recently updated')),
              PopupMenuItem(value: VaultSortOption.name, child: Text('Name (A–Z)')),
              PopupMenuItem(value: VaultSortOption.expiry, child: Text('Expiry date')),
              PopupMenuItem(value: VaultSortOption.status, child: Text('Status priority')),
            ],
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
              onChanged: c.setVaultQuery,
              decoration: InputDecoration(
                hintText: 'Search documents, issuer, or location...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: c.vaultQuery.isNotEmpty
                    ? IconButton(
                        onPressed: () {
                          _searchController.clear();
                          c.setVaultQuery('');
                        },
                        icon: const Icon(Icons.close_rounded),
                      )
                    : null,
              ),
            ),
          ),
          VaultFilterBar(
            selectedCategory: c.selectedCategory,
            onSelectCategory: c.setSelectedCategory,
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final status in DocumentStatus.values)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('${status.label} (${c.countByStatus(status)})'),
                      selected: c.selectedStatus == status,
                      onSelected: (_) => c.setSelectedStatus(status),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
            child: Row(
              children: [
                Text(
                  '${items.length} document${items.length == 1 ? '' : 's'}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const Spacer(),
                if (c.selectedCategory != null ||
                    c.selectedStatus != null ||
                    c.vaultQuery.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      _searchController.clear();
                      c.clearVaultFilters();
                    },
                    style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                    child: const Text('Clear filters'),
                  ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? EmptyStateView(
                    icon: Icons.folder_off_outlined,
                    title: 'No matching documents',
                    subtitle:
                        'Try adjusting your search or add a new document record to your offline vault.',
                    actionLabel: 'Add Document',
                    onAction: () => DocumentFormSheet.show(context, controller: c),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final doc = items[index];
                      return DocumentCard(
                        document: doc,
                        onTap: () => Navigator.of(context).push(
                          AppRoutes.slide(
                            DocumentDetailScreen(controller: c, documentId: doc.id),
                          ),
                        ),
                        onCycleStatus: () => c.cycleDocumentStatus(doc.id),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'vault_fab',
        onPressed: () => DocumentFormSheet.show(context, controller: c),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Add Document'),
      ),
    );
  }
}
