import 'package:material_ui/material_ui.dart';

import '../models/document_category.dart';
import '../providers/vault_controller.dart';
import '../theme/vault_colors.dart';
import '../utils/date_formatters.dart';
import '../widgets/status_badge.dart';
import 'document_form_sheet.dart';

/// Detailed metadata, status stepper, requirements checklist, and notes for one document.
class DocumentDetailScreen extends StatelessWidget {
  const DocumentDetailScreen({
    super.key,
    required this.controller,
    required this.documentId,
  });

  final VaultController controller;
  final String documentId;

  Future<void> _confirmDelete(BuildContext context, String title) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete document?'),
        content: Text('Remove "$title" from your local VAULTA storage?'),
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
    if (confirmed == true && context.mounted) {
      await controller.deleteDocument(documentId);
      if (context.mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final doc = controller.findDocumentById(documentId);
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
                tooltip: 'Edit',
                onPressed: () => DocumentFormSheet.show(
                  context,
                  controller: controller,
                  existing: doc,
                ),
                icon: const Icon(Icons.edit_outlined),
              ),
              IconButton(
                tooltip: 'Delete',
                onPressed: () => _confirmDelete(context, doc.title),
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
                                  doc.category.label,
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
                      onSelected: (_) => controller.setDocumentStatus(doc.id, status),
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
