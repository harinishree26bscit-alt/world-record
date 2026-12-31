import 'package:material_ui/material_ui.dart';

import '../models/document_category.dart';
import '../models/journal_note.dart';
import '../providers/vault_controller.dart';
import '../theme/vault_colors.dart';
import '../utils/validators.dart';

/// Modal sheet to create, edit, or delete a learning journal note.
class NoteFormSheet extends StatefulWidget {
  const NoteFormSheet({
    super.key,
    required this.controller,
    this.existing,
  });

  final VaultController controller;
  final JournalNote? existing;

  static Future<void> show(
    BuildContext context, {
    required VaultController controller,
    JournalNote? existing,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => NoteFormSheet(controller: controller, existing: existing),
    );
  }

  @override
  State<NoteFormSheet> createState() => _NoteFormSheetState();
}

class _NoteFormSheetState extends State<NoteFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _bodyController;
  late final TextEditingController _refController;
  late NoteTag _tag;
  DocumentCategory? _linkedCategory;
  late bool _isPinned;
  late bool _isCompleted;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleController = TextEditingController(text: e?.title ?? '');
    _bodyController = TextEditingController(text: e?.body ?? '');
    _refController = TextEditingController(text: e?.sourceReference ?? '');
    _tag = e?.tag ?? NoteTag.insight;
    _linkedCategory = e?.linkedCategory;
    _isPinned = e?.isPinned ?? false;
    _isCompleted = e?.isCompleted ?? false;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _refController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final note = JournalNote(
      id: widget.existing?.id ?? 'note-${DateTime.now().microsecondsSinceEpoch}',
      title: _titleController.text.trim(),
      body: _bodyController.text.trim(),
      tag: _tag,
      linkedCategory: _linkedCategory,
      sourceReference: _refController.text.trim(),
      isPinned: _isPinned,
      isCompleted: _isCompleted,
      updatedAt: DateTime.now(),
    );

    if (widget.existing == null) {
      await widget.controller.addNote(note);
    } else {
      await widget.controller.updateNote(note);
    }
    if (mounted) Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    if (widget.existing == null) return;
    await widget.controller.deleteNote(widget.existing!.id);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            Row(
              children: [
                Text(
                  isEdit ? 'Edit Journal Entry' : 'New Journal Entry',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const Spacer(),
                if (isEdit)
                  IconButton(
                    tooltip: 'Delete entry',
                    onPressed: _delete,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: context.vaultColors.missing,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title *',
                hintText: 'e.g., Passport appointment takeaway',
              ),
              validator: (v) => Validators.requiredText(v, label: 'Title'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _bodyController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'What did you learn or complete? *',
                alignLabelWithHint: true,
              ),
              validator: Validators.noteBody,
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _refController,
              decoration: const InputDecoration(
                labelText: 'Key Reference / Helpline / Portal (optional)',
                hintText: 'e.g., Official portal note, office hours, or fee rule',
                prefixIcon: Icon(Icons.bookmark_outline_rounded),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<NoteTag>(
              initialValue: _tag,
              decoration: const InputDecoration(labelText: 'Entry Type'),
              items: [
                for (final t in NoteTag.values)
                  DropdownMenuItem(value: t, child: Text(t.label)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _tag = v);
              },
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<DocumentCategory?>(
              initialValue: _linkedCategory,
              decoration: const InputDecoration(labelText: 'Linked Category (optional)'),
              items: [
                const DropdownMenuItem(value: null, child: Text('None')),
                for (final cat in DocumentCategory.values)
                  DropdownMenuItem(value: cat, child: Text(cat.label)),
              ],
              onChanged: (v) => setState(() => _linkedCategory = v),
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Pin to top'),
              value: _isPinned,
              onChanged: (v) => setState(() => _isPinned = v),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Mark as completed'),
              value: _isCompleted,
              onChanged: (v) => setState(() => _isCompleted = v),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(isEdit ? 'Save Changes' : 'Save Entry'),
            ),
            ],
          ),
        ),
      ),
    );
  }
}
