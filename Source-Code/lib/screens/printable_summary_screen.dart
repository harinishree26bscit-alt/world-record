import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../core/service_catalog.dart';
import '../providers/vault_controller.dart';
import '../services/vault_export_service.dart';
import '../utils/date_formatters.dart';

/// Print-preview and export screen for saved records, activities, and learning progress.
class PrintableSummaryScreen extends StatefulWidget {
  const PrintableSummaryScreen({
    super.key,
    required this.controller,
  });

  final VaultController controller;

  @override
  State<PrintableSummaryScreen> createState() => _PrintableSummaryScreenState();
}

class _PrintableSummaryScreenState extends State<PrintableSummaryScreen> {
  bool _includeRecords = true;
  bool _includeProgress = true;
  bool _includeNotes = true;
  bool _includeActivities = true;
  bool _saving = false;

  int _checklistDone(String serviceId) {
    final service = ServiceCatalog.services.firstWhere((s) => s.id == serviceId);
    return service.requiredDocuments
        .where((d) => widget.controller.isChecklistDocumentChecked(serviceId, d))
        .length;
  }

  String _buildText() {
    final c = widget.controller;
    return VaultExportService.buildPrintableText(
      profile: c.userProfile,
      documents: c.documents,
      notes: c.notes,
      activities: c.activityHistory,
      guides: c.guides,
      guideProgress: c.guideProgressRatio,
      checklistDoneCount: _checklistDone,
      readiness: c.overallReadiness,
      includeRecords: _includeRecords,
      includeProgress: _includeProgress,
      includeNotes: _includeNotes,
      includeActivities: _includeActivities,
    );
  }

  String _buildHtml() {
    final c = widget.controller;
    return VaultExportService.buildPrintableHtml(
      profile: c.userProfile,
      documents: c.documents,
      notes: c.notes,
      activities: c.activityHistory,
      guides: c.guides,
      guideProgress: c.guideProgressRatio,
      checklistDoneCount: _checklistDone,
      readiness: c.overallReadiness,
      includeRecords: _includeRecords,
      includeProgress: _includeProgress,
      includeNotes: _includeNotes,
      includeActivities: _includeActivities,
    );
  }

  Future<void> _copyReport() async {
    await Clipboard.setData(ClipboardData(text: _buildText()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Printable summary copied to clipboard.')),
    );
  }

  Future<void> _saveFile(String ext) async {
    setState(() => _saving = true);
    try {
      final content = ext == 'html' ? _buildHtml() : _buildText();
      if (kIsWeb) {
        await Clipboard.setData(ClipboardData(text: content));
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Copied $ext summary to clipboard (web mode).')),
        );
        return;
      }
      final path = await VaultExportService.savePrintableFile(
        content: content,
        extension: ext,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            path != null
                ? 'Saved printable $ext report to $path'
                : 'Could not save report file.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.controller;
    final colors = Theme.of(context).colorScheme;
    final hasAnySection =
        _includeRecords || _includeProgress || _includeNotes || _includeActivities;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Printable Summary'),
        actions: [
          IconButton(
            tooltip: 'Copy report',
            onPressed: hasAnySection ? _copyReport : null,
            icon: const Icon(Icons.copy_all_rounded),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // Section selection chips
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              children: [
                FilterChip(
                  label: const Text('Saved Records'),
                  selected: _includeRecords,
                  onSelected: (v) => setState(() => _includeRecords = v),
                  visualDensity: VisualDensity.compact,
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Progress'),
                  selected: _includeProgress,
                  onSelected: (v) => setState(() => _includeProgress = v),
                  visualDensity: VisualDensity.compact,
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Learning Notes'),
                  selected: _includeNotes,
                  onSelected: (v) => setState(() => _includeNotes = v),
                  visualDensity: VisualDensity.compact,
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Activities'),
                  selected: _includeActivities,
                  onSelected: (v) => setState(() => _includeActivities = v),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
          ),

          // Paper print preview
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      blurRadius: 18,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: DefaultTextStyle.merge(
                  style: const TextStyle(color: Color(0xFF0F172A)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Print header
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppConstants.appName,
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 2.0,
                                  color: Color(0xFF0E1B33),
                                ),
                              ),
                              Text(
                                'Printable Summary Report',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF475569),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                DateFormatters.shortDate(DateTime.now()),
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF475569),
                                ),
                              ),
                              Text(
                                'Readiness: ${(c.overallReadiness * 100).round()}%',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0D9488),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      if (c.userProfile != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          'Account: ${c.userProfile!.fullName} · ${c.userProfile!.email}',
                          style: const TextStyle(fontSize: 11.5, color: Color(0xFF475569)),
                        ),
                      ],
                      const Divider(color: Color(0xFF0D9488), thickness: 2, height: 22),

                      if (!hasAnySection)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 28),
                          child: Center(
                            child: Text(
                              'Select at least one section above to preview.',
                              style: TextStyle(color: Color(0xFF64748B)),
                            ),
                          ),
                        ),

                      if (_includeRecords) ...[
                        _PrintHeading('Saved Records (${c.documents.length})'),
                        for (final doc in c.documents)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    '${doc.title} (${doc.category.label} · ${doc.folder})',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Text(
                                  doc.status.label,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0F766E),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 14),
                      ],

                      if (_includeProgress) ...[
                        const _PrintHeading('Learning & Checklist Progress'),
                        for (final g in c.guides)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2.5),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    g.title,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                                Text(
                                  '${(c.guideProgressRatio(g) * 100).round()}%',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF4F46E5),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        for (final s in ServiceCatalog.services)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2.5),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Checklist: ${s.title}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                                Text(
                                  '${_checklistDone(s.id)}/${s.requiredDocuments.length}',
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFB45309),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 14),
                      ],

                      if (_includeNotes) ...[
                        _PrintHeading('Learning Records & Notes (${c.notes.length})'),
                        for (final n in c.notes)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${n.isPinned ? "★ " : ""}${n.title} [${n.isCompleted ? "Done" : n.tag.label}]',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                Text(
                                  n.body,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Color(0xFF334155),
                                  ),
                                ),
                                if (n.sourceReference.isNotEmpty)
                                  Text(
                                    'Ref: ${n.sourceReference}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF0D9488),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 10),
                      ],

                      if (_includeActivities) ...[
                        _PrintHeading('Recent Activities (${c.activityHistory.length})'),
                        for (final a in c.activityHistory.take(15))
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 2.5),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    '[${a.type.label}] ${a.title}',
                                    style: const TextStyle(fontSize: 11.5),
                                  ),
                                ),
                                Text(
                                  DateFormatters.shortDate(a.timestamp),
                                  style: const TextStyle(
                                    fontSize: 10.5,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Action bar
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border(top: BorderSide(color: colors.outlineVariant)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: (!hasAnySection || _saving)
                          ? null
                          : () => _saveFile('txt'),
                      icon: const Icon(Icons.description_outlined, size: 18),
                      label: const Text('Save .TXT'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: (!hasAnySection || _saving)
                          ? null
                          : () => _saveFile('html'),
                      icon: _saving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.print_rounded, size: 18),
                      label: const Text('Save Printable'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrintHeading extends StatelessWidget {
  const _PrintHeading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text.toUpperCase(),
        style: const TextStyle(
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.0,
          color: Color(0xFF0D9488),
        ),
      ),
    );
  }
}
