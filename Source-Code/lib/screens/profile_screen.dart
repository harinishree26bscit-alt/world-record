import 'package:material_ui/material_ui.dart';

import '../models/document_category.dart';
import '../providers/vault_controller.dart';
import '../routes/app_routes.dart';
import '../theme/vault_colors.dart';
import '../utils/date_formatters.dart';
import '../utils/validators.dart';
import 'cloud_sync_screen.dart';
import 'login_screen.dart';
import 'register_screen.dart';

/// Professional user profile page with Account Settings and Personal Preferences.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({
    super.key,
    required this.controller,
    this.onLoggedOut,
  });

  final VaultController controller;
  final VoidCallback? onLoggedOut;

  Future<void> _showEditProfileSheet(BuildContext context) async {
    final profile = controller.userProfile;
    if (profile == null) return;
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: profile.fullName);
    final emailCtrl = TextEditingController(text: profile.email);
    final phoneCtrl = TextEditingController(text: profile.phone);
    final bioCtrl = TextEditingController(text: profile.bio);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
        child: Form(
          key: formKey,
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              Text(
                'Edit Profile',
                style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person_outline_rounded),
                ),
                validator: (v) => Validators.requiredText(v, label: 'Full name'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: emailCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  prefixIcon: Icon(Icons.mail_outline_rounded),
                ),
                validator: Validators.email,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone (optional)',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: bioCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Personal Goal / Note (optional)',
                  hintText: 'e.g., Preparing documents for higher studies & passport renewal',
                  prefixIcon: Icon(Icons.edit_note_rounded),
                ),
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  await controller.updateProfileDetails(
                    fullName: nameCtrl.text,
                    email: emailCtrl.text,
                    phone: phoneCtrl.text,
                    bio: bioCtrl.text,
                  );
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
                icon: const Icon(Icons.save_outlined),
                label: const Text('Save Profile'),
              ),
            ],
          ),
        ),
      ),
    );
    nameCtrl.dispose();
    emailCtrl.dispose();
    phoneCtrl.dispose();
    bioCtrl.dispose();
  }

  Future<void> _showChangePasswordSheet(BuildContext context) async {
    final formKey = GlobalKey<FormState>();
    final currentCtrl = TextEditingController();
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    String? error;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
          child: Form(
            key: formKey,
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                Text(
                  'Change Password',
                  style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 12),
                if (error != null) ...[
                  Text(
                    error!,
                    style: TextStyle(
                      color: ctx.vaultColors.missing,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
                TextFormField(
                  controller: currentCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Current Password',
                    prefixIcon: Icon(Icons.lock_outline_rounded),
                  ),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Enter your current password' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: newCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'New Password',
                    prefixIcon: Icon(Icons.lock_reset_rounded),
                  ),
                  validator: Validators.password,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: confirmCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Confirm New Password',
                    prefixIcon: Icon(Icons.verified_user_outlined),
                  ),
                  validator: (v) => Validators.confirmPassword(v, newCtrl.text),
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () async {
                    if (!formKey.currentState!.validate()) return;
                    final ok = await controller.changePassword(
                      currentPassword: currentCtrl.text,
                      newPassword: newCtrl.text,
                    );
                    if (!ctx.mounted) return;
                    if (!ok) {
                      setState(() => error = 'Current password is incorrect.');
                      return;
                    }
                    Navigator.of(ctx).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Password updated securely on device.'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.check_rounded),
                  label: const Text('Update Password'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    currentCtrl.dispose();
    newCtrl.dispose();
    confirmCtrl.dispose();
  }

  Future<void> _confirmDeleteAccount(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remove local account?'),
        content: const Text(
          'This removes your profile and password hash from this device. Your documents stay stored locally.',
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
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await controller.removeAccount();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Local account removed.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final colors = Theme.of(context).colorScheme;
        final vc = context.vaultColors;
        final profile = controller.userProfile;

        return Scaffold(
          appBar: AppBar(title: const Text('Profile & Preferences')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
            children: [
              // Executive Profile Header
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0E1B33), Color(0xFF15294A), Color(0xFF0F2F42)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                    color: const Color(0xFF2DD4BF).withValues(alpha: 0.28),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 66,
                          height: 66,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: const LinearGradient(
                              colors: [Color(0xFF2DD4BF), Color(0xFF0D9488)],
                            ),
                            border: Border.all(
                              color: const Color(0xFFF5C46B),
                              width: 2,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            profile?.initials ?? 'V',
                            style: const TextStyle(
                              color: Color(0xFF042F2E),
                              fontSize: 24,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                profile?.fullName ?? 'Guest Workspace',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: -0.2,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                profile?.email ?? 'Offline mode · No account linked',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.74),
                                  fontSize: 12.5,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF5C46B).withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  profile != null
                                      ? 'Member since ${DateFormatters.shortDate(profile.createdAt)}'
                                      : 'Create account for password protection',
                                  style: const TextStyle(
                                    color: Color(0xFFF5C46B),
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (profile != null && profile.bio.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          profile.bio,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.8),
                            fontSize: 12.5,
                            height: 1.38,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _ProfileStat(label: 'DOCS', value: '${controller.documents.length}'),
                        const SizedBox(width: 8),
                        _ProfileStat(
                          label: 'READY',
                          value: '${(controller.overallReadiness * 100).round()}%',
                        ),
                        const SizedBox(width: 8),
                        _ProfileStat(
                          label: 'NOTES',
                          value: '${controller.notes.length}',
                        ),
                        const SizedBox(width: 8),
                        _ProfileStat(
                          label: 'SAVED',
                          value: '${controller.bookmarkedGuidesCount}',
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Account Settings
              _SectionTitle(label: 'Account Settings'),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    if (profile == null) ...[
                      ListTile(
                        leading: Icon(Icons.person_add_alt_1_rounded, color: colors.primary),
                        title: const Text('Create Local Account'),
                        subtitle: const Text('Register name, email, and salted password hash.'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => Navigator.of(context).push(
                          AppRoutes.slide(
                            RegisterScreen(
                              controller: controller,
                              isModal: true,
                              onRegistered: () {
                                if (Navigator.of(context).canPop()) {
                                  Navigator.of(context).pop();
                                }
                              },
                              onSwitchToLogin: () => Navigator.of(context).pushReplacement(
                                AppRoutes.slide(
                                  LoginScreen(
                                    controller: controller,
                                    isModal: true,
                                    onLoggedIn: () {
                                      if (Navigator.of(context).canPop()) {
                                        Navigator.of(context).pop();
                                      }
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ] else ...[
                      ListTile(
                        leading: Icon(Icons.badge_outlined, color: colors.primary),
                        title: const Text('Edit Profile Details'),
                        subtitle: Text(
                          profile.phone.isNotEmpty
                              ? '${profile.fullName} · ${profile.phone}'
                              : 'Update name, email, phone, or personal note.',
                        ),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _showEditProfileSheet(context),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(Icons.lock_reset_rounded, color: colors.primary),
                        title: const Text('Change Password'),
                        subtitle: const Text('Verify current password and rotate salt + hash.'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () => _showChangePasswordSheet(context),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(Icons.logout_rounded, color: vc.drafting),
                        title: const Text('Log Out'),
                        subtitle: const Text('Lock session without deleting your profile.'),
                        trailing: const Icon(Icons.chevron_right_rounded),
                        onTap: () async {
                          await controller.logout();
                          if (!context.mounted) return;
                          if (onLoggedOut != null) {
                            Navigator.of(context).pop();
                            onLoggedOut!();
                          } else {
                            Navigator.of(context).pushReplacement(
                              AppRoutes.slide(
                                LoginScreen(
                                  controller: controller,
                                  isModal: true,
                                  onLoggedIn: () {
                                    if (Navigator.of(context).canPop()) {
                                      Navigator.of(context).pop();
                                    }
                                  },
                                ),
                              ),
                            );
                          }
                        },
                      ),
                      const Divider(height: 1),
                      ListTile(
                        leading: Icon(Icons.person_remove_outlined, color: vc.missing),
                        title: Text(
                          'Remove Local Account',
                          style: TextStyle(color: vc.missing),
                        ),
                        subtitle: const Text('Keep documents, remove profile credentials.'),
                        onTap: () => _confirmDeleteAccount(context),
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 18),

              // Personal Preferences
              _SectionTitle(label: 'Personal Preferences'),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Theme Mode',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 8),
                      SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(value: ThemeMode.system, label: Text('System')),
                          ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                          ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                        ],
                        selected: {controller.themeMode},
                        onSelectionChanged: (s) => controller.setThemeMode(s.first),
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: controller.availableFolders
                                .contains(controller.defaultFolder)
                            ? controller.defaultFolder
                            : controller.availableFolders.first,
                        decoration: const InputDecoration(
                          labelText: 'Default Upload Folder',
                          prefixIcon: Icon(Icons.folder_outlined),
                        ),
                        items: [
                          for (final f in controller.availableFolders)
                            DropdownMenuItem(value: f, child: Text(f)),
                        ],
                        onChanged: (v) {
                          if (v != null) controller.setDefaultFolder(v);
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<DocumentCategory>(
                        initialValue: controller.defaultCategory,
                        decoration: const InputDecoration(
                          labelText: 'Default Document Category',
                          prefixIcon: Icon(Icons.category_outlined),
                        ),
                        items: [
                          for (final cat in DocumentCategory.values)
                            DropdownMenuItem(value: cat, child: Text(cat.label)),
                        ],
                        onChanged: (v) {
                          if (v != null) controller.setDefaultCategory(v);
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        initialValue: controller.expiryWarningDays,
                        decoration: const InputDecoration(
                          labelText: 'Expiry Alert Window',
                          prefixIcon: Icon(Icons.schedule_rounded),
                        ),
                        items: const [
                          DropdownMenuItem(value: 30, child: Text('30 days before expiry')),
                          DropdownMenuItem(value: 60, child: Text('60 days before expiry')),
                          DropdownMenuItem(value: 90, child: Text('90 days before expiry')),
                        ],
                        onChanged: (v) {
                          if (v != null) controller.setExpiryWarningDays(v);
                        },
                      ),
                      const SizedBox(height: 8),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text('Offline Privacy Shield'),
                        subtitle: const Text('Encourage masked IDs and local-only storage.'),
                        value: controller.privacyShieldEnabled,
                        onChanged: controller.setPrivacyShield,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Security & Sync shortcut
              _SectionTitle(label: 'Cloud Sync & Protection'),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  leading: Icon(Icons.cloud_done_outlined, color: colors.primary),
                  title: const Text(
                    'Cloud Sync & Protected Access',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${controller.protectedDocumentsCount} protected · '
                    '${controller.lastSyncEnvelope != null ? "Synced ${DateFormatters.relativeUpdated(controller.lastSyncEnvelope!.syncedAt)}" : "Not yet synced"}',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    AppRoutes.slide(CloudSyncScreen(controller: controller)),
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

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.1,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _ProfileStat extends StatelessWidget {
  const _ProfileStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Color(0xFF2DD4BF),
                fontSize: 16,
                fontWeight: FontWeight.w900,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.7,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
