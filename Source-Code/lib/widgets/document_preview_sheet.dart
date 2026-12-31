import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/attached_file.dart';
import '../models/document_item.dart';
import '../services/file_vault_service.dart';
import '../theme/vault_colors.dart';
import '../utils/date_formatters.dart';
import 'status_badge.dart';

/// Rich modal preview supporting images, plain-text files, and document records.
class DocumentPreviewSheet extends StatelessWidget {
  const DocumentPreviewSheet({
    super.key,
    required this.document,
    this.file,
    this.onRename,
    this.onDownload,
    this.onDelete,
  });

  final DocumentItem document;
  final AttachedFile? file;
  final VoidCallback? onRename;
  final VoidCallback? onDownload;
  final VoidCallback? onDelete;

  static Future<void> show(
    BuildContext context, {
    required DocumentItem document,
    AttachedFile? file,
    VoidCallback? onRename,
    VoidCallback? onDownload,
    VoidCallback? onDelete,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => DocumentPreviewSheet(
        document: document,
        file: file,
        onRename: onRename,
        onDownload: onDownload,
        onDelete: onDelete,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final vc = context.vaultColors;
    final activeFile = file;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.88,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 12, 8),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: document.category.accentColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    activeFile == null
                        ? document.category.icon
                        : activeFile.isImage
                            ? Icons.image_outlined
                            : activeFile.isPdf
                                ? Icons.picture_as_pdf_outlined
                                : Icons.description_outlined,
                    color: document.category.accentColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        activeFile?.fileName ?? document.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      Text(
                        activeFile != null
                            ? '${activeFile.extension.toUpperCase()} · ${activeFile.formattedSize}'
                            : '${document.category.label} · ${document.folder}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close preview',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: activeFile != null
                  ? _AttachedFilePreviewBody(file: activeFile, document: document)
                  : _RecordPreviewBody(document: document),
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            child: Row(
              children: [
                if (onRename != null)
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onRename!();
                      },
                      icon: const Icon(Icons.drive_file_rename_outline_rounded, size: 18),
                      label: const Text('Rename'),
                    ),
                  ),
                if (onRename != null && onDownload != null) const SizedBox(width: 8),
                if (onDownload != null)
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop();
                        onDownload!();
                      },
                      icon: const Icon(Icons.download_rounded, size: 18),
                      label: const Text('Download'),
                    ),
                  ),
                if (onDelete != null) ...[
                  const SizedBox(width: 8),
                  IconButton.filledTonal(
                    tooltip: 'Delete',
                    style: IconButton.styleFrom(
                      foregroundColor: vc.missing,
                      backgroundColor: vc.missing.withValues(alpha: 0.12),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      onDelete!();
                    },
                    icon: const Icon(Icons.delete_outline_rounded),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AttachedFilePreviewBody extends StatelessWidget {
  const _AttachedFilePreviewBody({
    required this.file,
    required this.document,
  });

  final AttachedFile file;
  final DocumentItem document;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final vc = context.vaultColors;

    if (file.isImage && !kIsWeb && file.localPath.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: Container(
          color: Colors.black,
          constraints: const BoxConstraints(minHeight: 220, maxHeight: 420),
          width: double.infinity,
          child: InteractiveViewer(
            child: Image.file(
              File(file.localPath),
              fit: BoxFit.contain,
              errorBuilder: (_, _, _) => const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Image preview unavailable on this device.',
                    style: TextStyle(color: Colors.white70),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (file.isText && !kIsWeb && file.localPath.isNotEmpty) {
      return FutureBuilder<String?>(
        future: FileVaultService.readTextPreview(file),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          final text = snapshot.data;
          if (text == null || text.isEmpty) {
            return _FallbackFileCard(file: file, document: document);
          }
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: vc.subtleSurface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: SelectableText(
              text,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12.5, height: 1.5),
            ),
          );
        },
      );
    }

    return _FallbackFileCard(file: file, document: document);
  }
}

class _FallbackFileCard extends StatelessWidget {
  const _FallbackFileCard({
    required this.file,
    required this.document,
  });

  final AttachedFile file;
  final DocumentItem document;

  @override
  Widget build(BuildContext context) {
    final vc = context.vaultColors;
    final colors = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: vc.subtleSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          Icon(
            file.isPdf ? Icons.picture_as_pdf_rounded : Icons.insert_drive_file_rounded,
            size: 56,
            color: file.isPdf ? vc.missing : colors.primary,
          ),
          const SizedBox(height: 12),
          Text(
            file.fileName,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            '${file.extension.toUpperCase()} · ${file.formattedSize} · Stored offline',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 12),
          Text(
            'Use Download below to save a copy into your Downloads folder for viewing in any external reader.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                  height: 1.4,
                ),
          ),
        ],
      ),
    );
  }
}

class _RecordPreviewBody extends StatelessWidget {
  const _RecordPreviewBody({required this.document});

  final DocumentItem document;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final vc = context.vaultColors;
    final summary = FileVaultService.formatDocumentRecordText(document);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            StatusBadge(status: document.status),
            Chip(
              avatar: Icon(document.category.icon, size: 15, color: document.category.accentColor),
              label: Text(document.category.label),
              visualDensity: VisualDensity.compact,
            ),
            Chip(
              avatar: const Icon(Icons.folder_outlined, size: 15),
              label: Text(document.folder),
              visualDensity: VisualDensity.compact,
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: vc.subtleSurface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'DOCUMENT SHEET PREVIEW',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                      color: colors.primary,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Copy preview text',
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: summary));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Document summary copied.')),
                      );
                    },
                    icon: const Icon(Icons.copy_rounded, size: 17),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              SelectableText(
                summary,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      height: 1.5,
                      color: colors.onSurface,
                    ),
              ),
            ],
          ),
        ),
        if (document.expiryDate != null) ...[
          const SizedBox(height: 10),
          Text(
            DateFormatters.expiryLabel(document.expiryDate!),
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: document.isExpiringSoon() || document.isExpired()
                      ? vc.drafting
                      : colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
          ),
        ],
      ],
    );
  }
}
