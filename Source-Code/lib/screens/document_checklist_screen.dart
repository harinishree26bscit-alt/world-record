import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/service_catalog.dart';
import '../models/service_info.dart';
import '../providers/vault_controller.dart';
import '../theme/vault_colors.dart';
import 'document_form_sheet.dart';

/// Interactive per-service document checklist synced with the user's VAULTA storage.
class DocumentChecklistScreen extends StatefulWidget {
  const DocumentChecklistScreen({
    super.key,
    required this.controller,
    this.initialServiceId,
  });

  final VaultController controller;
  final String? initialServiceId;

  @override
  State<DocumentChecklistScreen> createState() => _DocumentChecklistScreenState();
}

class _DocumentChecklistScreenState extends State<DocumentChecklistScreen> {
  late String _selectedServiceId;

  @override
  void initState() {
    super.initState();
    _selectedServiceId =
        widget.initialServiceId ?? ServiceCatalog.services.first.id;
  }

  ServiceInfo get _activeService => ServiceCatalog.services.firstWhere(
        (s) => s.id == _selectedServiceId,
        orElse: () => ServiceCatalog.services.first,
      );

  Future<void> _copyChecklist(ServiceInfo service) async {
    final buffer = StringBuffer()
      ..writeln('VAULTA — Document Checklist: ${service.title}')
      ..writeln('Timeline: ${service.estimatedTimeline}')
      ..writeln('');
    for (final doc in service.requiredDocuments) {
      final checked = widget.controller.isChecklistDocumentChecked(service.id, doc);
      final inVault = widget.controller.hasReadyDocumentNamed(doc);
      final mark = checked ? '[x]' : '[ ]';
      final vaultNote = inVault ? ' (Ready in Vault)' : ' (Pending)';
      buffer.writeln('$mark $doc$vaultNote');
    }
    await Clipboard.setData(ClipboardData(text: buffer.toString().trimRight()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Document checklist copied to clipboard.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final service = _activeService;
        final colors = Theme.of(context).colorScheme;
        final vc = context.vaultColors;
        final requiredDocs = service.requiredDocuments;
        final checkedCount = requiredDocs
            .where((d) => widget.controller.isChecklistDocumentChecked(service.id, d))
            .length;
        final vaultReadyCount = requiredDocs
            .where(widget.controller.hasReadyDocumentNamed)
            .length;
        final total = requiredDocs.length;
        final ratio = total == 0 ? 1.0 : checkedCount / total;
        final pct = (ratio * 100).round();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Document Checklist'),
            actions: [
              IconButton(
                tooltip: 'Copy checklist',
                onPressed: () => _copyChecklist(service),
                icon: const Icon(Icons.copy_all_rounded),
              ),
              IconButton(
                tooltip: 'Reset checklist',
                onPressed: () => widget.controller.clearServiceChecklist(service.id),
                icon: const Icon(Icons.refresh_rounded),
              ),
              const SizedBox(width: 4),
            ],
          ),
          body: Column(
            children: [
              // Service selector strip
              SizedBox(
                height: 42,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: ServiceCatalog.services.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, idx) {
                    final s = ServiceCatalog.services[idx];
                    return ChoiceChip(
                      avatar: Icon(s.category.icon, size: 15, color: s.category.accentColor),
                      label: Text(s.title.split('&').first.trim()),
                      selected: s.id == service.id,
                      onSelected: (_) => setState(() => _selectedServiceId = s.id),
                      visualDensity: VisualDensity.compact,
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),

              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                  children: [
                    // Progress hero card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFF0E1B33), Color(0xFF15294A), Color(0xFF0F2F42)],
                        ),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: const Color(0xFF2DD4BF).withValues(alpha: 0.28),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  service.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: -0.2,
                                  ),
                                ),
                              ),
                              Text(
                                '$pct%',
                                style: const TextStyle(
                                  color: Color(0xFFF5C46B),
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '$checkedCount/$total checked · $vaultReadyCount/$total ready in Vault',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.78),
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: ratio,
                              minHeight: 7,
                              backgroundColor: Colors.white.withValues(alpha: 0.14),
                              valueColor: const AlwaysStoppedAnimation<Color>(
                                Color(0xFF2DD4BF),
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          FilledButton.icon(
                            onPressed: () async {
                              final added =
                                  await widget.controller.syncChecklistWithVault(service);
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    added > 0
                                        ? 'Synced $added ready document${added == 1 ? '' : 's'} from your Vault.'
                                        : 'Checklist is already synced with your Vault.',
                                  ),
                                ),
                              );
                            },
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF2DD4BF),
                              foregroundColor: const Color(0xFF042F2E),
                            ),
                            icon: const Icon(Icons.sync_rounded, size: 18),
                            label: const Text('Sync Ready Docs from Vault'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Checklist items
                    Card(
                      child: Column(
                        children: [
                          for (var i = 0; i < requiredDocs.length; i++) ...[
                            Builder(
                              builder: (_) {
                                final docName = requiredDocs[i];
                                final checked = widget.controller
                                    .isChecklistDocumentChecked(service.id, docName);
                                final inVault =
                                    widget.controller.hasReadyDocumentNamed(docName);
                                return Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 4,
                                  ),
                                  child: CheckboxListTile(
                                    value: checked,
                                    onChanged: (_) => widget.controller
                                        .toggleChecklistDocument(service.id, docName),
                                    controlAffinity: ListTileControlAffinity.leading,
                                    title: Text(
                                      docName,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        decoration:
                                            checked ? TextDecoration.lineThrough : null,
                                        color: checked
                                            ? colors.onSurfaceVariant
                                            : colors.onSurface,
                                      ),
                                    ),
                                    subtitle: Row(
                                      children: [
                                        Icon(
                                          inVault
                                              ? Icons.check_circle_rounded
                                              : Icons.error_outline_rounded,
                                          size: 13.5,
                                          color: inVault ? vc.verified : vc.drafting,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          inVault ? 'Ready in Vault' : 'Missing in Vault',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w700,
                                            color: inVault ? vc.verified : vc.drafting,
                                          ),
                                        ),
                                      ],
                                    ),
                                    secondary: inVault
                                        ? null
                                        : TextButton(
                                            onPressed: () => DocumentFormSheet.show(
                                              context,
                                              controller: widget.controller,
                                              initialTitle: docName,
                                              initialCategory: service.category,
                                            ),
                                            child: const Text('Add'),
                                          ),
                                  ),
                                );
                              },
                            ),
                            if (i != requiredDocs.length - 1)
                              const Divider(height: 1, indent: 16, endIndent: 16),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: vc.subtleSurface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline_rounded, size: 18, color: colors.primary),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Tip: Tap "Add" on any missing document to upload it straight into your VAULTA storage.',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    height: 1.38,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
