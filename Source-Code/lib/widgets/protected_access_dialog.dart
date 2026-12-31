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

    final credentialCtrl = TextEditingController();
    String? errorText;
    var obscure = true;

    final unlocked = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final vc = ctx.vaultColors;
          final hasPin = controller.hasVaultPin;
          final hasPass = controller.isRegistered;
          final hint = hasPin && hasPass
              ? 'Enter your Vault PIN or account password'
              : hasPin
                  ? 'Enter your Vault PIN'
                  : 'Enter your account password';

          void submit() {
            final value = credentialCtrl.text;
            if (value.isEmpty) {
              setState(() => errorText = 'Credential is required.');
              return;
            }
            if (controller.verifyProtectionCredential(value)) {
              controller.unlockDocument(document.id);
              Navigator.of(ctx).pop(true);
            } else {
              setState(() => errorText = 'Incorrect PIN or password. Try again.');
            }
          }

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
                  '"${document.title}" is locked for privacy. $hint to view it.',
                  style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                        color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                        height: 1.38,
                      ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: credentialCtrl,
                  obscureText: obscure,
                  autofocus: true,
                  onSubmitted: (_) => submit(),
                  decoration: InputDecoration(
                    labelText: hasPin ? 'Vault PIN / Password' : 'Account Password',
                    prefixIcon: const Icon(Icons.key_rounded),
                    errorText: errorText,
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => obscure = !obscure),
                      icon: Icon(
                        obscure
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
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton.icon(
                onPressed: submit,
                icon: const Icon(Icons.lock_open_rounded, size: 17),
                label: const Text('Unlock'),
              ),
            ],
          );
        },
      ),
    );
    credentialCtrl.dispose();
    return unlocked == true;
  }

  /// Prompts the user to create or update a 4–6 digit numeric Vault Access PIN.
  static Future<bool> promptSetPin(
    BuildContext context, {
    required VaultController controller,
  }) async {
    final pinCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    String? errorText;

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          Future<void> save() async {
            final pin = pinCtrl.text.trim();
            final confirm = confirmCtrl.text.trim();
            if (!RegExp(r'^\d{4,6}$').hasMatch(pin)) {
              setState(() => errorText = 'Enter a 4 to 6 digit numeric PIN.');
              return;
            }
            if (pin != confirm) {
              setState(() => errorText = 'PIN entries do not match.');
              return;
            }
            await controller.setVaultPin(pin);
            if (ctx.mounted) Navigator.of(ctx).pop(true);
          }

          return AlertDialog(
            title: Text(
              controller.hasVaultPin ? 'Change Vault PIN' : 'Set Vault Access PIN',
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Stored only as a random-salted SHA-256 digest on this device.',
                  style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                        color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: pinCtrl,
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
                  controller: confirmCtrl,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: InputDecoration(
                    labelText: 'Confirm PIN',
                    prefixIcon: const Icon(Icons.verified_user_outlined),
                    counterText: '',
                    errorText: errorText,
                  ),
                  onSubmitted: (_) => save(),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: save,
                child: const Text('Save PIN'),
              ),
            ],
          );
        },
      ),
    );
    pinCtrl.dispose();
    confirmCtrl.dispose();
    return saved == true;
  }
}
