import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/document_category.dart';
import '../models/document_item.dart';
import '../providers/vault_controller.dart';
import '../utils/date_formatters.dart';
import '../utils/validators.dart';

/// Modal sheet to add or edit a VAULTA document record offline.
class DocumentFormSheet extends StatefulWidget {
  const DocumentFormSheet({
    super.key,
    required this.controller,
    this.existing,
  });

  final VaultController controller;
  final DocumentItem? existing;

  static Future<void> show(
    BuildContext context, {
    required VaultController controller,
    DocumentItem? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => DocumentFormSheet(controller: controller, existing: existing),
    );
  }

  @override
  State<DocumentFormSheet> createState() => _DocumentFormSheetState();
}

class _DocumentFormSheetState extends State<DocumentFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _issuerController;
  late final TextEditingController _refController;
  late final TextEditingController _notesController;
  late final TextEditingController _reqsController;

  late DocumentCategory _category;
  late DocumentStatus _status;
  late String _location;
  DateTime? _expiryDate;
  late bool _isImportant;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleController = TextEditingController(text: e?.title ?? '');
    _issuerController = TextEditingController(text: e?.issuingAuthority ?? '');
    _refController = TextEditingController(text: e?.referenceNumber ?? '');
    _notesController = TextEditingController(text: e?.notes ?? '');
    _reqsController = TextEditingController(text: e?.requirements.join('\n') ?? '');
    _category = e?.category ?? DocumentCategory.identity;
    _status = e?.status ?? DocumentStatus.drafting;
    _location = e?.storageLocation.isNotEmpty == true
        ? e!.storageLocation
        : AppConstants.storageLocations.first;
    _expiryDate = e?.expiryDate;
    _isImportant = e?.isImportant ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _issuerController.dispose();
    _refController.dispose();
    _notesController.dispose();
    _reqsController.dispose();
    super.dispose();
  }

  Future<void> _pickExpiry() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? now.add(const Duration(days: 180)),
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 25),
    );
    if (picked != null) {
      setState(() => _expiryDate = picked);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final reqs = _reqsController.text
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final item = DocumentItem(
      id: widget.existing?.id ?? 'doc-${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      category: _category,
      status: _status,
      issuingAuthority: _issuerController.text.trim(),
      storageLocation: _location,
      referenceNumber: _refController.text.trim(),
      expiryDate: _expiryDate,
      notes: _notesController.text.trim(),
      requirements: reqs,
      isImportant: _isImportant,
      updatedAt: DateTime.now(),
    );

    if (widget.existing == null) {
      await widget.controller.addDocument(item);
    } else {
      await widget.controller.updateDocument(item);
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;
    final locations = <String>{
      ...AppConstants.storageLocations,
      _location,
    }.toList();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _formKey,
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            Text(
              isEdit ? 'Edit Document' : 'Add Document Record',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Document Title *',
                hintText: 'e.g., Passport, Degree Certificate',
              ),
              validator: (v) => Validators.requiredText(v, label: 'Document title'),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<DocumentCategory>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                for (final cat in DocumentCategory.values)
                  DropdownMenuItem(value: cat, child: Text(cat.label)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _category = v);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<DocumentStatus>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Readiness Status'),
              items: [
                for (final s in DocumentStatus.values)
                  DropdownMenuItem(value: s, child: Text(s.label)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _status = v);
              },
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _issuerController,
              decoration: const InputDecoration(
                labelText: 'Issuing Authority',
                hintText: 'e.g., Passport Office, University Registrar',
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _refController,
              decoration: const InputDecoration(
                labelText: 'Reference / ID Number (optional)',
                hintText: 'Keep masked if preferred',
              ),
              validator: Validators.optionalReference,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _location,
              decoration: const InputDecoration(labelText: 'Storage Location'),
              items: [
                for (final loc in locations)
                  DropdownMenuItem(value: loc, child: Text(loc)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _location = v);
              },
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: const Text('Expiry / Renewal Date'),
              subtitle: Text(
                _expiryDate != null
                    ? DateFormatters.shortDate(_expiryDate!)
                    : 'No expiry set',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_expiryDate != null)
                    IconButton(
                      onPressed: () => setState(() => _expiryDate = null),
                      icon: const Icon(Icons.clear_rounded),
                    ),
                  TextButton(
                    onPressed: _pickExpiry,
                    child: Text(_expiryDate == null ? 'Set' : 'Change'),
                  ),
                ],
              ),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mark as Key Record'),
              subtitle: const Text('Pin importance star in your Vault'),
              value: _isImportant,
              onChanged: (v) => setState(() => _isImportant = v),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _reqsController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Verification Checklist (one per line)',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Personal Notes',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(isEdit ? 'Save Changes' : 'Add to VAULTA'),
            ),
          ],
        ),
      ),
    );
  }
}
