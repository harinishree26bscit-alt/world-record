import 'package:material_ui/material_ui.dart';

import '../models/attached_file.dart';
import '../models/document_category.dart';
import '../models/document_item.dart';
import '../providers/vault_controller.dart';
import '../services/file_vault_service.dart';
import '../theme/vault_colors.dart';
import '../utils/date_formatters.dart';
import '../widgets/document_actions.dart';
import '../widgets/document_preview_sheet.dart';
import '../widgets/status_badge.dart';
import 'document_form_sheet.dart';

/// Detailed metadata, preview, rename, download, upload, folder organizer, and delete actions.
class DocumentDetailScreen extends StatefulWidget {
  const DocumentDetailScreen({
    super.key,
    required this.controller,
    required this.documentId,
  });

  final VaultController controller;
  final String documentId;

  @override
  State<DocumentDetailScreen> createState() => _DocumentDetailScreenState();
}

class _DocumentDetailScreenState extends State<DocumentDetailScreen> {
  bool _uploading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final doc = widget.controller.findDocumentById(widget.documentId);
      if (doc != null) {
        widget.controller.recordDocumentAccess(doc);
      }
    });
  }

  Future<void> _uploadAttachment() async {
    setState(() => _uploading = true);
    try {
      final file = await FileVaultService.pickAndStoreFile();
      if (file == null || !mounted) return;
      await widget.controller.attachFileToDocument(widget.documentId, file);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Uploaded "${file.fileName}" to local vault.')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not attach file: $e')),
      );
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  Future<void> _confirmRemoveFile(AttachedFile file) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove attached file?'),
        content: Text('Delete "${file.fileName}" from this VAULTA record?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: context.vaultColors.missing),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.controller.removeFileFromDocument(widget.documentId, file.id);
    }
  }

  void _previewRecord(DocumentItem doc) {
    DocumentPreviewSheet.show(
      context,
      document: doc,
      onRename: () => DocumentActions.renameDocument(
        context,
        controller: widget.controller,
        document: doc,
      ),
      onDownload: () => DocumentActions.downloadDocument(context, document: doc),
      onDelete: () async {
        final deleted = await DocumentActions.confirmDeleteDocument(
          context,
          controller: widget.controller,
          document: doc,
        );
        if (deleted && mounted) Navigator.of(context).pop();
      },
    );
  }

  void _previewFile(DocumentItem doc, AttachedFile file) {
    DocumentPreviewSheet.show(
      context,
      document: doc,
      file: file,
      onRename: () => DocumentActions.renameFile(
        context,
        controller: widget.controller,
        documentId: doc.id,
        file: file,
      ),
      onDownload: () => DocumentActions.downloadDocument(
        context,
        document: doc,
        file: file,
      ),
      onDelete: () => _confirmRemoveFile(file),
    );
  }

  Future<void> _moveFolder(String currentFolder) async {
    final textCtrl = TextEditingController(text: currentFolder);
    final folders = widget.controller.availableFolders;
    final selected = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Move to Folder'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final f in folders)
                    ActionChip(
                      label: Text(f),
                      onPressed: () => Navigator.of(ctx).pop(f),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              TextField(
                controller: textCtrl,
                decoration: const InputDecoration(
                  labelText: 'Or create new folder',
                  hintText: 'e.g., Visa 2027',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(textCtrl.text.trim()),
            child: const Text('Move'),
          ),
        ],
      ),
    );
    textCtrl.dispose();
    if (selected != null && selected.isNotEmpty) {
      await widget.controller.moveDocumentToFolder(widget.documentId, selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final doc = widget.controller.findDocumentById(widget.documentId);
        if (doc == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Document')),
            body: const Center(child: Text('This document was removed.')),
          );
        }

        final colors = Theme.of(context).colorScheme;
        final vc = context.vaultColors;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Document Details'),
            actions: [
              IconButton(
                tooltip: 'Edit full details',
                onPressed: () => DocumentFormSheet.show(
                  context,
                  controller: widget.controller,
                  existing: doc,
                ),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Delete',
                onPressed: () async {
                  final deleted = await DocumentActions.confirmDeleteDocument(
                    context,
                    controller: widget.controller,
                    document: doc,
                  );
                  if (deleted && context.mounted) {
                    Navigator.of(context).pop();
                  }
                },
                icon: Icon(Icons.delete_outline_rounded, color: vc.missing),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: doc.category.accentColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              doc.category.icon,
                              color: doc.category.accentColor,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  doc.title,
                                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: -0.3,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${doc.category.label} · ${doc.folder}',
                                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                        color: doc.category.accentColor,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          StatusBadge(status: doc.status),
                          ActionChip(
                            avatar: const Icon(Icons.drive_file_move_outlined, size: 15),
                            label: Text(doc.folder),
                            onPressed: () => _moveFolder(doc.folder),
                            visualDensity: VisualDensity.compact,
                          ),
                          ActionChip(
                            avatar: Icon(
                              doc.isProtected ? Icons.lock_rounded : Icons.lock_open_rounded,
                              size: 15,
                              color: doc.isProtected ? colors.primary : null,
                            ),
                            label: Text(doc.isProtected ? 'Protected' : 'Protect'),
                            onPressed: () =>
                                widget.controller.toggleDocumentProtection(doc.id),
                            visualDensity: VisualDensity.compact,
                          ),
                          if (doc.isImportant)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: vc.goldAccent.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.star_rounded, size: 14, color: vc.goldAccent),
                                  const SizedBox(width: 4),
                                  Text(
                                    'Key Record',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: vc.goldAccent,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: vc.subtleSurface,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: _SummaryField(
                                    label: 'Document Name',
                                    value: doc.title,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _SummaryField(
                                    label: 'Category',
                                    value: doc.category.label,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _SummaryField(
                                    label: 'Upload Date',
                                    value: DateFormatters.shortDate(doc.uploadDate),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: _SummaryField(
                                    label: 'Status',
                                    value: doc.status.label,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _previewRecord(doc),
                              icon: const Icon(Icons.visibility_outlined, size: 17),
                              label: const Text('Preview'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => DocumentActions.renameDocument(
                                context,
                                controller: widget.controller,
                                document: doc,
                              ),
                              icon: const Icon(Icons.drive_file_rename_outline_rounded, size: 17),
                              label: const Text('Rename'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: FilledButton.tonalIcon(
                              onPressed: () => DocumentActions.downloadDocument(
                                context,
                                document: doc,
                              ),
                              icon: const Icon(Icons.download_rounded, size: 17),
                              label: const Text('Export'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // UPLOADED FILES SECTION
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.attach_file_rounded, size: 20, color: colors.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Uploaded Files (${doc.attachedFiles.length})',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ),
                          FilledButton.tonalIcon(
                            onPressed: _uploading ? null : _uploadAttachment,
                            icon: _uploading
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  )
                                : const Icon(Icons.upload_file_rounded, size: 17),
                            label: const Text('Upload'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (doc.attachedFiles.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: vc.subtleSurface,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            'No files uploaded yet. Attach PDF, JPG, PNG, DOC, or TXT copies — preview, rename, download, or delete anytime offline.',
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                  height: 1.4,
                                ),
                          ),
                        )
                      else
                        for (var i = 0; i < doc.attachedFiles.length; i++) ...[
                          _FileRow(
                            file: doc.attachedFiles[i],
                            onPreview: () => _previewFile(doc, doc.attachedFiles[i]),
                            onRename: () => DocumentActions.renameFile(
                              context,
                              controller: widget.controller,
                              documentId: doc.id,
                              file: doc.attachedFiles[i],
                            ),
                            onDownload: () => DocumentActions.downloadDocument(
                              context,
                              document: doc,
                              file: doc.attachedFiles[i],
                            ),
                            onRemove: () => _confirmRemoveFile(doc.attachedFiles[i]),
                          ),
                          if (i != doc.attachedFiles.length - 1) const Divider(height: 1),
                        ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),
              Text(
                'Update Readiness Status',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final status in DocumentStatus.values)
                    ChoiceChip(
                      avatar: Icon(status.icon, size: 16),
                      label: Text(status.label),
                      selected: doc.status == status,
                      onSelected: (_) =>
                          widget.controller.setDocumentStatus(doc.id, status),
                    ),
                ],
              ),
              const SizedBox(height: 18),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Record Metadata',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 12),
                      _MetaRow(
                        icon: Icons.folder_outlined,
                        label: 'Folder',
                        value: doc.folder,
                      ),
                      _MetaRow(
                        icon: Icons.cloud_upload_outlined,
                        label: 'Upload Date',
                        value: DateFormatters.shortDate(doc.uploadDate),
                      ),
                      _MetaRow(
                        icon: Icons.apartment_rounded,
                        label: 'Issuing Authority',
                        value: doc.issuingAuthority.isEmpty ? 'Not set' : doc.issuingAuthority,
                      ),
                      _MetaRow(
                        icon: Icons.tag_rounded,
                        label: 'Reference Number',
                        value: doc.referenceNumber.isEmpty ? 'Not recorded' : doc.referenceNumber,
                      ),
                      _MetaRow(
                        icon: Icons.inventory_2_outlined,
                        label: 'Storage Location',
                        value: doc.storageLocation.isEmpty ? 'Not specified' : doc.storageLocation,
                      ),
                      _MetaRow(
                        icon: Icons.event_outlined,
                        label: 'Expiry / Renewal',
                        value: doc.expiryDate != null
                            ? DateFormatters.expiryLabel(doc.expiryDate!)
                            : 'No expiry',
                      ),
                      _MetaRow(
                        icon: Icons.update_rounded,
                        label: 'Last Updated',
                        value: DateFormatters.relativeUpdated(doc.updatedAt),
                        showDivider: false,
                      ),
                    ],
                  ),
                ),
              ),
              if (doc.requirements.isNotEmpty) ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Verification Checklist',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 10),
                        for (final req in doc.requirements)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 5),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.check_circle_outline_rounded,
                                  size: 18,
                                  color: colors.primary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(child: Text(req)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
              if (doc.notes.isNotEmpty) ...[
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Notes & Reminders',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          doc.notes,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                height: 1.45,
                                color: colors.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _FileRow extends StatelessWidget {
  const _FileRow({
    required this.file,
    required this.onPreview,
    required this.onRename,
    required this.onDownload,
    required this.onRemove,
  });

  final AttachedFile file;
  final VoidCallback onPreview;
  final VoidCallback onRename;
  final VoidCallback onDownload;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final vc = context.vaultColors;
    final icon = file.isImage
        ? Icons.image_outlined
        : file.isPdf
            ? Icons.picture_as_pdf_outlined
            : Icons.description_outlined;
    final tint = file.isPdf ? vc.missing : (file.isImage ? vc.ready : colors.primary);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 2),
      onTap: onPreview,
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: tint.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: tint, size: 20),
      ),
      title: Text(
        file.fileName,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
      ),
      subtitle: Text(
        '${file.extension.toUpperCase()} · ${file.formattedSize} · ${DateFormatters.relativeUpdated(file.uploadedAt)}',
        style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant),
      ),
      trailing: PopupMenuButton<String>(
        tooltip: 'File actions',
        onSelected: (action) {
          switch (action) {
            case 'preview':
              onPreview();
            case 'rename':
              onRename();
            case 'download':
              onDownload();
            case 'delete':
              onRemove();
          }
        },
        itemBuilder: (_) => [
          const PopupMenuItem(value: 'preview', child: Text('Preview')),
          const PopupMenuItem(value: 'rename', child: Text('Rename')),
          const PopupMenuItem(value: 'download', child: Text('Download')),
          PopupMenuItem(
            value: 'delete',
            child: Text('Delete', style: TextStyle(color: vc.missing)),
          ),
        ],
      ),
    );
  }
}

class _SummaryField extends StatelessWidget {
  const _SummaryField({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.9,
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
        ),
      ],
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Icon(icon, size: 18, color: colors.primary),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider) const Divider(height: 1),
      ],
    );
  }
}
