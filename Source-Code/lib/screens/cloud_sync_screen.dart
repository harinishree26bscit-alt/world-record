import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/sync_snapshot.dart';
import '../providers/vault_controller.dart';
import '../services/cloud_sync_service.dart';
import '../theme/vault_colors.dart';
import '../utils/date_formatters.dart';
import '../widgets/protected_access_dialog.dart';

/// Secure encrypted cloud synchronization & protected document access management.
class CloudSyncScreen extends StatefulWidget {
  const CloudSyncScreen({
    super.key,
    required this.controller,
  });

  final VaultController controller;

  @override
  State<CloudSyncScreen> createState() => _CloudSyncScreenState();
}

class _CloudSyncScreenState extends State<CloudSyncScreen> {
  final TextEditingController _passphraseController = TextEditingController();
  bool _obscure = true;
  bool _busy = false;
  String? _statusNote;
  bool _statusIsError = false;

  @override
  void dispose() {
    _passphraseController.dispose();
    super.dispose();
  }

  Future<String?> _promptPassphrase({
    required String title,
    required String subtitle,
    required String actionLabel,
  }) async {
    _passphraseController.clear();
    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                subtitle,
                style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                      color: Theme.of(ctx).colorScheme.onSurfaceVariant,
                      height: 1.38,
                    ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _passphraseController,
                obscureText: _obscure,
                autofocus: true,
                decoration: InputDecoration(
                  labelText: 'Sync Passphrase (6+ chars)',
                  prefixIcon: const Icon(Icons.key_rounded),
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
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(_passphraseController.text),
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
    if (result == null || result.trim().isEmpty) return null;
    return result;
  }

  Future<void> _syncNow() async {
    final pass = await _promptPassphrase(
      title: 'Encrypt & Sync Snapshot',
      subtitle:
          'VAULTA derives separate encryption and HMAC keys from this passphrase using 1,000 SHA-256 rounds. Remember it — without it, the snapshot cannot be restored.',
      actionLabel: 'Encrypt & Sync',
    );
    if (pass == null) return;
    if (pass.length < 6) {
      setState(() {
        _statusNote = 'Use a sync passphrase of at least 6 characters.';
        _statusIsError = true;
      });
      return;
    }

    setState(() {
      _busy = true;
      _statusNote = null;
    });
    try {
      final env = await widget.controller.createEncryptedSyncSnapshot(
        passphrase: pass,
      );
      if (!mounted) return;
      setState(() {
        _statusNote =
            'Encrypted snapshot created (${env.itemCount} docs, checksum ${env.shortChecksum}).';
        _statusIsError = false;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _verifyIntegrity() async {
    final pass = await _promptPassphrase(
      title: 'Verify HMAC Integrity',
      subtitle:
          'Enter your sync passphrase to recompute the HMAC-SHA256 tag and verify the encrypted snapshot has not been modified.',
      actionLabel: 'Verify',
    );
    if (pass == null) return;
    final ok = widget.controller.verifyLastSyncIntegrity(pass);
    setState(() {
      _statusNote = ok
          ? 'Integrity verified — HMAC-SHA256 and SHA-256 checksum match.'
          : 'Verification failed — wrong passphrase or snapshot modified.';
      _statusIsError = !ok;
    });
  }

  Future<void> _restoreSnapshot() async {
    final pass = await _promptPassphrase(
      title: 'Restore Encrypted Snapshot',
      subtitle:
          'Decrypts and restores documents, notes, bookmarks, and checklists after verifying HMAC-SHA256 integrity.',
      actionLabel: 'Restore',
    );
    if (pass == null) return;
    setState(() => _busy = true);
    try {
      final ok = await widget.controller.restoreFromEncryptedSnapshot(
        passphrase: pass,
      );
      if (!mounted) return;
      setState(() {
        _statusNote = ok
            ? 'Encrypted snapshot verified and restored successfully.'
            : 'Restore aborted — passphrase mismatch or tampered data.';
        _statusIsError = !ok;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportBundle() async {
    final env = widget.controller.lastSyncEnvelope;
    if (env == null) return;
    if (kIsWeb) {
      await Clipboard.setData(ClipboardData(text: jsonEncode(env.toJson())));
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Encrypted sync JSON copied to clipboard.')),
      );
      return;
    }
    final path = await CloudSyncService.exportEnvelopeFile(env);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          path != null
              ? 'Exported encrypted bundle to $path'
              : 'Could not export bundle.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final colors = Theme.of(context).colorScheme;
        final vc = context.vaultColors;
        final env = c.lastSyncEnvelope;

        return Scaffold(
          appBar: AppBar(title: const Text('Cloud Sync & Security')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              // Encrypted hero banner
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
                    color: const Color(0xFF2DD4BF).withValues(alpha: 0.30),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2DD4BF).withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.cloud_done_outlined,
                            color: Color(0xFF2DD4BF),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'ZERO-KNOWLEDGE SYNC BUNDLE',
                                style: TextStyle(
                                  color: Color(0xFFF5C46B),
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.0,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                env != null
                                    ? 'Last snapshot: ${DateFormatters.relativeUpdated(env.syncedAt)}'
                                    : 'No encrypted snapshot yet',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'All sync payloads are encrypted on-device with CSPRNG salt + nonce and authenticated via HMAC-SHA256 before export. VAULTA never uploads plaintext data to an unconfigured server.',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.74),
                        fontSize: 12,
                        height: 1.4,
                      ),
                    ),
                    if (env != null) ...[
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _DarkChip(label: '${env.itemCount} docs'),
                          _DarkChip(label: '${env.noteCount} notes'),
                          _DarkChip(label: 'SHA: ${env.shortChecksum}'),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              if (_statusNote != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (_statusIsError ? vc.missing : vc.verified)
                        .withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: (_statusIsError ? vc.missing : vc.verified)
                          .withValues(alpha: 0.35),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _statusIsError
                            ? Icons.error_outline_rounded
                            : Icons.verified_rounded,
                        size: 18,
                        color: _statusIsError ? vc.missing : vc.verified,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _statusNote!,
                          style: TextStyle(
                            color: _statusIsError ? vc.missing : vc.verified,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              const SizedBox(height: 16),

              // Cloud destination profile
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cloud Sync Target',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 10),
                      DropdownButtonFormField<CloudProviderOption>(
                        initialValue: c.syncProvider,
                        decoration: const InputDecoration(
                          labelText: 'Backup Destination',
                          prefixIcon: Icon(Icons.cloud_outlined),
                        ),
                        items: [
                          for (final option in CloudProviderOption.values)
                            DropdownMenuItem(
                              value: option,
                              child: Text(option.label),
                            ),
                        ],
                        onChanged: (v) {
                          if (v != null) c.setSyncProvider(v);
                        },
                      ),
                      const SizedBox(height: 6),
                      Text(
                        c.syncProvider.description,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 6),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Auto-Sync Reminder'),
                        subtitle: const Text(
                          'Prompt to refresh your encrypted snapshot after major edits.',
                        ),
                        value: c.autoSyncEnabled,
                        onChanged: c.setAutoSyncEnabled,
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: _busy ? null : _syncNow,
                          icon: _busy
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : const Icon(Icons.enhanced_encryption_rounded),
                          label: const Text('Sync Now (Encrypt Snapshot)'),
                        ),
                      ),
                      if (env != null) ...[
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _busy ? null : _verifyIntegrity,
                                icon: const Icon(Icons.verified_user_outlined, size: 17),
                                label: const Text('Verify'),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: _busy ? null : _restoreSnapshot,
                                icon: const Icon(Icons.restore_rounded, size: 17),
                                label: const Text('Restore'),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: TextButton.icon(
                            onPressed: _exportBundle,
                            icon: const Icon(Icons.download_rounded, size: 17),
                            label: const Text('Export Encrypted .vaulta Bundle'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Protected Document Access section
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.lock_person_outlined, color: colors.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Protected Document Access',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: (c.hasVaultPin ? vc.verified : vc.drafting)
                                  .withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(99),
                            ),
                            child: Text(
                              c.hasVaultPin ? 'PIN Active' : 'No PIN',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: c.hasVaultPin ? vc.verified : vc.drafting,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Protect sensitive documents (passports, tax IDs, contracts) with a salted SHA-256 Vault Access PIN. Locked records require verification before opening.',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                              height: 1.4,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.tonalIcon(
                            onPressed: () async {
                              final saved = await ProtectedAccessDialog.promptSetPin(
                                context,
                                controller: c,
                              );
                              if (saved && context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Vault Access PIN saved securely.'),
                                  ),
                                );
                              }
                            },
                            icon: const Icon(Icons.pin_outlined, size: 18),
                            label: Text(c.hasVaultPin ? 'Change PIN' : 'Set Vault PIN'),
                          ),
                          if (c.hasVaultPin)
                            OutlinedButton.icon(
                              onPressed: () async {
                                await c.removeVaultPin();
                                if (!context.mounted) return;
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Vault Access PIN removed.'),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.lock_open_rounded, size: 17),
                              label: const Text('Remove PIN'),
                            ),
                          if (c.unlockedProtectedCount > 0)
                            OutlinedButton.icon(
                              onPressed: () {
                                c.lockAllProtectedDocuments();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('All protected documents re-locked.'),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.lock_rounded, size: 17),
                              label: const Text('Lock All Now'),
                            ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Divider(height: 1),
                      const SizedBox(height: 10),
                      Text(
                        'Protected Records (${c.protectedDocumentsCount})',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 6),
                      for (final doc in c.documents.take(8))
                        SwitchListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          secondary: Icon(
                            doc.isProtected ? Icons.lock_rounded : doc.category.icon,
                            size: 19,
                            color: doc.isProtected
                                ? vc.goldAccent
                                : doc.category.accentColor,
                          ),
                          title: Text(
                            doc.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            doc.isProtected ? 'Requires PIN / password' : 'Standard access',
                            style: const TextStyle(fontSize: 11.5),
                          ),
                          value: doc.isProtected,
                          onChanged: (_) => c.toggleDocumentProtection(doc.id),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DarkChip extends StatelessWidget {
  const _DarkChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
