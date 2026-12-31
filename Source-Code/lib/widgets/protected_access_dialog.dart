import 'package:material_ui/material_ui.dart';

import '../models/document_item.dart';
import '../providers/vault_controller.dart';
import '../theme/vault_colors.dart';

/// Modal dialogs to unlock protected documents and manage the salted Vault Access PIN.
abstract final class ProtectedAccessDialog {
  /// Ensures a protected document is unlocked before revealing sensitive contents.
  static Future<bool> ensureUnlocked(
    BuildContext context, {
    required VaultController controller,
    required DocumentItem document,
  }) async {
    if (!controller.isDocumentLocked(document)) return true;

    final unlocked = await showDialog<bool>(
      context: context,
      builder: (_) => _UnlockDocumentDialog(
        controller: controller,
        document: document,
      ),
    );
    return unlocked == true;
  }

  /// Prompts the user to create or update a 4–6 digit numeric Vault Access PIN.
  static Future<bool> promptSetPin(
    BuildContext context, {
    required VaultController controller,
  }) async {
    final saved = await showDialog<bool>(
      context: context,
      builder: (_) => _SetPinDialog(controller: controller),
    );
    return saved == true;
  }
}

class _UnlockDocumentDialog extends StatefulWidget {
  const _UnlockDocumentDialog({
    required this.controller,
    required this.document,
  });

  final VaultController controller;
  final DocumentItem document;

  @override
  State<_UnlockDocumentDialog> createState() => _UnlockDocumentDialogState();
}

class _UnlockDocumentDialogState extends State<_UnlockDocumentDialog> {
  final TextEditingController _credentialCtrl = TextEditingController();
  String? _errorText;
  bool _obscure = true;

  @override
  void dispose() {
    _credentialCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _credentialCtrl.text;
    if (value.isEmpty) {
      setState(() => _errorText = 'Credential is required.');
      return;
    }
    if (widget.controller.verifyProtectionCredential(value)) {
      widget.controller.unlockDocument(widget.document.id);
      Navigator.of(context).pop(true);
    } else {
      setState(() => _errorText = 'Incorrect PIN or password. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final vc = context.vaultColors;
    final hasPin = widget.controller.hasVaultPin;
    final hasPass = widget.controller.isRegistered;
    final hint = hasPin && hasPass
        ? 'Enter your Vault PIN or account password'
        : hasPin
            ? 'Enter your Vault PIN'
            : 'Enter your account password';

    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.lock_rounded, color: vc.goldAccent),
          const SizedBox(width: 8),
          const Expanded(child: Text('Protected Document')),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '"${widget.document.title}" is locked for privacy. $hint to view it.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  height: 1.38,
                ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _credentialCtrl,
            obscureText: _obscure,
            autofocus: true,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: hasPin ? 'Vault PIN / Password' : 'Account Password',
              prefixIcon: const Icon(Icons.key_rounded),
              errorText: _errorText,
              suffixIcon: IconButton(
                onPressed: () => setState(() => _obscure = !_obscure),
                icon: Icon(
                  _obscure
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton.icon(
          onPressed: _submit,
          icon: const Icon(Icons.lock_open_rounded, size: 17),
          label: const Text('Unlock'),
        ),
      ],
    );
  }
}

class _SetPinDialog extends StatefulWidget {
  const _SetPinDialog({required this.controller});

  final VaultController controller;

  @override
  State<_SetPinDialog> createState() => _SetPinDialogState();
}

class _SetPinDialogState extends State<_SetPinDialog> {
  final TextEditingController _pinCtrl = TextEditingController();
  final TextEditingController _confirmCtrl = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _pinCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final pin = _pinCtrl.text.trim();
    final confirm = _confirmCtrl.text.trim();
    if (!RegExp(r'^\d{4,6}$').hasMatch(pin)) {
      setState(() => _errorText = 'Enter a 4 to 6 digit numeric PIN.');
      return;
    }
    if (pin != confirm) {
      setState(() => _errorText = 'PIN entries do not match.');
      return;
    }
    await widget.controller.setVaultPin(pin);
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        widget.controller.hasVaultPin ? 'Change Vault PIN' : 'Set Vault Access PIN',
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Stored only as a random-salted SHA-256 digest on this device.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _pinCtrl,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: const InputDecoration(
              labelText: 'New PIN (4–6 digits)',
              prefixIcon: Icon(Icons.pin_outlined),
              counterText: '',
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _confirmCtrl,
            obscureText: true,
            keyboardType: TextInputType.number,
            maxLength: 6,
            decoration: InputDecoration(
              labelText: 'Confirm PIN',
              prefixIcon: const Icon(Icons.verified_user_outlined),
              counterText: '',
              errorText: _errorText,
            ),
            onSubmitted: (_) => _save(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _save,
          child: const Text('Save PIN'),
        ),
      ],
    );
  }
}
