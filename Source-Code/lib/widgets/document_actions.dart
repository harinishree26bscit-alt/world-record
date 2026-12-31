import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/attached_file.dart';
import '../models/document_item.dart';
import '../providers/vault_controller.dart';
import '../services/file_vault_service.dart';
import '../theme/vault_colors.dart';

/// Shared UX actions for renaming, downloading, and deleting VAULTA documents/files.
abstract final class DocumentActions {
  static Future<String?> promptRename(
    BuildContext context, {
    required String title,
    required String label,
    required String initialValue,
  }) async {
    final textCtrl = TextEditingController(text: initialValue);
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: textCtrl,
          autofocus: true,
          decoration: InputDecoration(labelText: label),
          onSubmitted: (v) => Navigator.of(ctx).pop(v.trim()),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(textCtrl.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );
    textCtrl.dispose();
    if (result == null || result.isEmpty || result == initialValue) return null;
    return result;
  }

  static Future<void> renameDocument(
    BuildContext context, {
    required VaultController controller,
    required DocumentItem document,
  }) async {
    final nextName = await promptRename(
      context,
      title: 'Rename Document',
      label: 'New document title',
      initialValue: document.title,
    );
    if (nextName == null || !context.mounted) return;
    await controller.renameDocument(document.id, nextName);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Renamed to "$nextName".')),
    );
  }

  static Future<void> renameFile(
    BuildContext context, {
    required VaultController controller,
    required String documentId,
    required AttachedFile file,
  }) async {
    final nextName = await promptRename(
      context,
      title: 'Rename File',
      label: 'New filename',
      initialValue: file.fileName,
    );
    if (nextName == null || !context.mounted) return;
    await controller.renameAttachedFile(documentId, file.id, nextName);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('File renamed to "$nextName".')),
    );
  }

  static Future<void> downloadDocument(
    BuildContext context, {
    required DocumentItem document,
    AttachedFile? file,
  }) async {
    try {
      if (file != null) {
        if (kIsWeb) {
          await Clipboard.setData(ClipboardData(text: file.fileName));
          if (!context.mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('File reference "${file.fileName}" copied.')),
          );
          return;
        }
        final path = await FileVaultService.downloadAttachedFile(file);
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              path != null
                  ? 'Downloaded to $path'
                  : 'Original file missing on device; record export available.',
            ),
          ),
        );
        return;
      }

      if (kIsWeb) {
        final text = FileVaultService.formatDocumentRecordText(document);
        await Clipboard.setData(ClipboardData(text: text));
        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Document summary copied for download.')),
        );
        return;
      }

      final path = await FileVaultService.downloadDocumentRecord(document);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Saved record summary to $path')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Download failed: $e')),
      );
    }
  }

  static Future<bool> confirmDeleteDocument(
    BuildContext context, {
    required VaultController controller,
    required DocumentItem document,
  }) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete document?'),
        content: Text(
          'Remove "${document.title}" and its attached files from local VAULTA storage?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: context.vaultColors.missing,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.deleteDocument(document.id);
      return true;
    }
    return false;
  }
}
