import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../models/attached_file.dart';
import '../models/document_category.dart';
import '../models/document_item.dart';
import '../providers/vault_controller.dart';
import '../services/file_vault_service.dart';
import '../theme/vault_colors.dart';
import '../utils/date_formatters.dart';
import '../utils/validators.dart';

/// Modal sheet to upload files and add/edit an organized VAULTA document record.
class DocumentFormSheet extends StatefulWidget {
  const DocumentFormSheet({
    super.key,
    required this.controller,
    this.existing,
    this.initialFolder,
    this.initialTitle,
    this.initialCategory,
    this.autoPickFile = false,
  });

  final VaultController controller;
  final DocumentItem? existing;
  final String? initialFolder;
  final String? initialTitle;
  final DocumentCategory? initialCategory;
  final bool autoPickFile;

  static Future<void> show(
    BuildContext context, {
    required VaultController controller,
    DocumentItem? existing,
    String? initialFolder,
    String? initialTitle,
    DocumentCategory? initialCategory,
    bool autoPickFile = false,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => DocumentFormSheet(
        controller: controller,
        existing: existing,
        initialFolder: initialFolder,
        initialTitle: initialTitle,
        initialCategory: initialCategory,
        autoPickFile: autoPickFile,
      ),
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
  late final TextEditingController _folderController;
  late final TextEditingController _notesController;
  late final TextEditingController _reqsController;

  late DocumentCategory _category;
  late DocumentStatus _status;
  late String _location;
  late List<AttachedFile> _files;
  DateTime? _expiryDate;
  late bool _isImportant;
  late bool _isProtected;
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleController = TextEditingController(
      text: e?.title ?? widget.initialTitle ?? '',
    );
    _issuerController = TextEditingController(text: e?.issuingAuthority ?? '');
    _refController = TextEditingController(text: e?.referenceNumber ?? '');
    _folderController = TextEditingController(
      text: e?.folder ?? widget.initialFolder ?? widget.controller.defaultFolder,
    );
    _notesController = TextEditingController(text: e?.notes ?? '');
    _reqsController = TextEditingController(text: e?.requirements.join('\n') ?? '');
    _category =
        e?.category ?? widget.initialCategory ?? widget.controller.defaultCategory;
    _status = e?.status ?? DocumentStatus.ready;
    _location = e?.storageLocation.isNotEmpty == true
        ? e!.storageLocation
        : AppConstants.storageLocations.first;
    _files = [...?e?.attachedFiles];
    _expiryDate = e?.expiryDate;
    _isImportant = e?.isImportant ?? false;
    _isProtected = e?.isProtected ?? false;

    if (widget.autoPickFile && widget.existing == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _pickFile());
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _issuerController.dispose();
    _refController.dispose();
    _folderController.dispose();
    _notesController.dispose();
    _reqsController.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    setState(() => _picking = true);
    try {
      final file = await FileVaultService.pickAndStoreFile();
      if (file == null || !mounted) return;
      setState(() {
        _files = [file, ..._files];
        if (_titleController.text.trim().isEmpty) {
          final dot = file.fileName.lastIndexOf('.');
          final base = dot > 0 ? file.fileName.substring(0, dot) : file.fileName;
          _titleController.text = base.replaceAll('_', ' ').replaceAll('-', ' ');
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('File upload canceled or failed: $e')),
      );
    } finally {
      if (mounted) setState(() => _picking = false);
    }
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
    final folderName =
        _folderController.text.trim().isEmpty ? 'General' : _folderController.text.trim();

    final item = DocumentItem(
      id: widget.existing?.id ?? 'doc-${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      category: _category,
      status: _status,
      folder: folderName,
      issuingAuthority: _issuerController.text.trim(),
      storageLocation: _location,
      referenceNumber: _refController.text.trim(),
      expiryDate: _expiryDate,
      notes: _notesController.text.trim(),
      requirements: reqs,
      attachedFiles: _files,
      isImportant: _isImportant,
      isProtected: _isProtected,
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
    final vc = context.vaultColors;
    final locations = <String>{
      ...AppConstants.storageLocations,
      _location,
    }.toList();
    final folders = widget.controller.availableFolders;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            Text(
              isEdit ? 'Edit Document' : 'Upload & Organize Document',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 14),

            // Upload dropzone button
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: vc.subtleSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.3),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.cloud_upload_outlined,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _files.isEmpty
                              ? 'Attach PDF, image, or document file'
                              : '${_files.length} file${_files.length == 1 ? '' : 's'} attached locally',
                          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                        ),
                      ),
                      FilledButton.tonal(
                        onPressed: _picking ? null : _pickFile,
                        child: Text(_picking ? 'Opening...' : 'Choose File'),
                      ),
                    ],
                  ),
                  if (_files.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final f in _files)
                          InputChip(
                            label: Text(
                              '${f.fileName} (${f.formattedSize})',
                              overflow: TextOverflow.ellipsis,
                            ),
                            onDeleted: () => setState(
                              () => _files = _files.where((x) => x.id != f.id).toList(),
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 14),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Document Title *',
                hintText: 'e.g., Passport, Degree Certificate',
              ),
              validator: (v) => Validators.requiredText(v, label: 'Document title'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _folderController,
              decoration: const InputDecoration(
                labelText: 'Folder / Collection',
                hintText: 'e.g., KYC Pack, Travel & Visa',
                prefixIcon: Icon(Icons.folder_outlined),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final f in folders)
                  ActionChip(
                    label: Text(f, style: const TextStyle(fontSize: 11)),
                    visualDensity: VisualDensity.compact,
                    onPressed: () => setState(() => _folderController.text = f),
                  ),
              ],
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
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Protect Document Access'),
              subtitle: const Text('Require Vault PIN or password before opening'),
              value: _isProtected,
              onChanged: (v) => setState(() => _isProtected = v),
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
              label: Text(isEdit ? 'Save Changes' : 'Save to VAULTA'),
            ),
            ],
          ),
        ),
      ),
    );
  }
}
