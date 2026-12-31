import 'package:material_ui/material_ui.dart';

import '../models/document_category.dart';
import '../providers/vault_controller.dart';
import '../routes/app_routes.dart';
import '../theme/vault_colors.dart';
import '../widgets/document_actions.dart';
import '../widgets/document_card.dart';
import '../widgets/document_preview_sheet.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/protected_access_dialog.dart';
import '../widgets/vault_filter_bar.dart';
import 'cloud_sync_screen.dart';
import 'document_detail_screen.dart';
import 'document_form_sheet.dart';

/// Personal document vault supporting file uploads, custom folders, search, filters, and sorting.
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
    final folders = c.availableFolders;
    final colors = Theme.of(context).colorScheme;
    final hasFilters = c.selectedCategory != null ||
        c.selectedStatus != null ||
        c.selectedFolder != null ||
        c.vaultQuery.isNotEmpty;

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
          IconButton(
            tooltip: 'Cloud Sync & Security',
            onPressed: () => Navigator.of(context).push(
              AppRoutes.slide(CloudSyncScreen(controller: c)),
            ),
            icon: Icon(
              c.protectedDocumentsCount > 0
                  ? Icons.cloud_done_outlined
                  : Icons.cloud_outlined,
            ),
          ),
          IconButton(
            tooltip: 'Upload & add document',
            onPressed: () => DocumentFormSheet.show(
              context,
              controller: c,
              autoPickFile: true,
            ),
            icon: const Icon(Icons.upload_file_rounded),
          ),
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
                hintText: 'Search documents, folders, or filenames...',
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

          // Folder / collection strip
          SizedBox(
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    avatar: const Icon(Icons.folder_copy_outlined, size: 15),
                    label: const Text('All Folders'),
                    selected: c.selectedFolder == null,
                    onSelected: (_) => c.setSelectedFolder(null),
                    visualDensity: VisualDensity.compact,
                  ),
                ),
                for (final folder in folders)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      avatar: const Icon(Icons.folder_outlined, size: 15),
                      label: Text(folder),
                      selected: c.selectedFolder == folder,
                      onSelected: (_) => c.setSelectedFolder(folder),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 8),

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
                  '${items.length} record${items.length == 1 ? '' : 's'} · ${c.totalAttachedFilesCount} file${c.totalAttachedFilesCount == 1 ? '' : 's'} uploaded',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const Spacer(),
                if (hasFilters)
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
                        'Adjust your folder or category filters, or upload a new document to your private vault.',
                    actionLabel: 'Upload Document',
                    onAction: () => DocumentFormSheet.show(
                      context,
                      controller: c,
                      initialFolder: c.selectedFolder,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 92),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final doc = items[index];
                      return DocumentCard(
                        document: doc,
                        onTap: () async {
                          final ok = await ProtectedAccessDialog.ensureUnlocked(
                            context,
                            controller: c,
                            document: doc,
                          );
                          if (!ok || !context.mounted) return;
                          Navigator.of(context).push(
                            AppRoutes.slide(
                              DocumentDetailScreen(controller: c, documentId: doc.id),
                            ),
                          );
                        },
                        onCycleStatus: () => c.cycleDocumentStatus(doc.id),
                        trailing: PopupMenuButton<String>(
                          tooltip: 'Document actions',
                          icon: Icon(
                            Icons.more_vert_rounded,
                            color: colors.onSurfaceVariant,
                          ),
                          onSelected: (action) async {
                            switch (action) {
                              case 'preview':
                                DocumentPreviewSheet.show(
                                  context,
                                  document: doc,
                                  file: doc.attachedFiles.isNotEmpty
                                      ? doc.attachedFiles.first
                                      : null,
                                  onRename: () => DocumentActions.renameDocument(
                                    context,
                                    controller: c,
                                    document: doc,
                                  ),
                                  onDownload: () => DocumentActions.downloadDocument(
                                    context,
                                    document: doc,
                                    file: doc.attachedFiles.isNotEmpty
                                        ? doc.attachedFiles.first
                                        : null,
                                  ),
                                  onDelete: () => DocumentActions.confirmDeleteDocument(
                                    context,
                                    controller: c,
                                    document: doc,
                                  ),
                                );
                              case 'rename':
                                await DocumentActions.renameDocument(
                                  context,
                                  controller: c,
                                  document: doc,
                                );
                              case 'download':
                                await DocumentActions.downloadDocument(
                                  context,
                                  document: doc,
                                  file: doc.attachedFiles.isNotEmpty
                                      ? doc.attachedFiles.first
                                      : null,
                                );
                              case 'delete':
                                await DocumentActions.confirmDeleteDocument(
                                  context,
                                  controller: c,
                                  document: doc,
                                );
                            }
                          },
                          itemBuilder: (_) => [
                            const PopupMenuItem(
                              value: 'preview',
                              child: ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(Icons.visibility_outlined),
                                title: Text('Preview'),
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'rename',
                              child: ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(Icons.drive_file_rename_outline_rounded),
                                title: Text('Rename'),
                              ),
                            ),
                            const PopupMenuItem(
                              value: 'download',
                              child: ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(Icons.download_rounded),
                                title: Text('Download'),
                              ),
                            ),
                            PopupMenuItem(
                              value: 'delete',
                              child: ListTile(
                                dense: true,
                                contentPadding: EdgeInsets.zero,
                                leading: Icon(
                                  Icons.delete_outline_rounded,
                                  color: context.vaultColors.missing,
                                ),
                                title: Text(
                                  'Delete',
                                  style: TextStyle(color: context.vaultColors.missing),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'vault_fab',
        onPressed: () => DocumentFormSheet.show(
          context,
          controller: c,
          initialFolder: c.selectedFolder,
        ),
        icon: const Icon(Icons.upload_file_rounded),
        label: const Text('Add Document'),
      ),
    );
  }
}
