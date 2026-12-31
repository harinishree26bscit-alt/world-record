import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../core/app_constants.dart';
import '../providers/vault_controller.dart';
import '../routes/app_routes.dart';
import '../theme/vault_colors.dart';
import '../widgets/vaulta_logo.dart';
import 'activity_history_screen.dart';
import 'bookmarked_guides_screen.dart';
import 'cloud_sync_screen.dart';
import 'faq_screen.dart';
import 'login_screen.dart';
import 'notifications_screen.dart';
import 'onboarding_screen.dart';
import 'printable_summary_screen.dart';
import 'profile_screen.dart';
import 'progress_tracker_screen.dart';
import 'splash_screen.dart';

/// App preferences, theme switcher, privacy reminder, report export, and VAULTA branding.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.controller,
    this.onLoggedOut,
  });

  final VaultController controller;
  final VoidCallback? onLoggedOut;

  Future<void> _exportReport(BuildContext context) async {
    final report = controller.generateExportReport();
    await Clipboard.setData(ClipboardData(text: report));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('VAULTA readiness report copied to clipboard.')),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reset to sample data?'),
        content: const Text(
          'This replaces your current local documents, guide progress, and journal entries with VAULTA starter records.',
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
            child: const Text('Reset'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await controller.resetToSampleData();
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Starter VAULTA data restored.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final vc = context.vaultColors;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF0E1B33), Color(0xFF162447)],
              ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0xFF2DD4BF).withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              children: [
                const VaultaLogo(size: 56, useRasterAsset: true),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        AppConstants.appName,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.6,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        AppConstants.appTagline,
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Version ${AppConstants.appVersion} · ${AppConstants.packageId}',
                        style: const TextStyle(
                          color: Color(0xFFF5C46B),
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: colors.primary.withValues(alpha: 0.14),
                child: Icon(
                  controller.isRegistered
                      ? Icons.verified_user_rounded
                      : Icons.person_add_alt_1_rounded,
                  color: colors.primary,
                ),
              ),
              title: Text(
                controller.isRegistered
                    ? controller.userProfile!.fullName
                    : 'Create Local Account',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                controller.isRegistered
                    ? controller.userProfile!.email
                    : 'Secure your profile with name, email, and salted password hash.',
              ),
              trailing: controller.isRegistered
                  ? TextButton.icon(
                      onPressed: () async {
                        await controller.logout();
                        if (!context.mounted) return;
                        if (onLoggedOut != null) {
                          onLoggedOut!();
                        } else {
                          Navigator.of(context).push(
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
                      icon: const Icon(Icons.logout_rounded, size: 17),
                      label: const Text('Log Out'),
                    )
                  : const Icon(Icons.chevron_right_rounded),
              onTap: () => Navigator.of(context).push(
                AppRoutes.slide(
                  ProfileScreen(
                    controller: controller,
                    onLoggedOut: onLoggedOut,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Appearance',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        icon: Icon(Icons.brightness_auto_outlined),
                        label: Text('System'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        icon: Icon(Icons.light_mode_outlined),
                        label: Text('Light'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.dark,
                        icon: Icon(Icons.dark_mode_outlined),
                        label: Text('Dark'),
                      ),
                    ],
                    selected: {controller.themeMode},
                    onSelectionChanged: (set) => controller.setThemeMode(set.first),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(Icons.privacy_tip_outlined, color: colors.primary),
                  title: const Text('Offline Privacy Shield'),
                  subtitle: const Text(
                    'Keep reminders focused on masked reference IDs and local-only storage.',
                  ),
                  value: controller.privacyShieldEnabled,
                  onChanged: controller.setPrivacyShield,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.notifications_active_outlined, color: colors.primary),
                  title: const Text('Notifications & Reminders'),
                  subtitle: Text(
                    '${controller.unreadNotificationsCount} unread · ${controller.pendingRemindersCount} pending reminder${controller.pendingRemindersCount == 1 ? '' : 's'}',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    AppRoutes.slide(NotificationsScreen(controller: controller)),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.cloud_done_outlined, color: colors.primary),
                  title: const Text('Cloud Sync & Protected Access'),
                  subtitle: const Text(
                    'Encrypted backup snapshots & Vault PIN protection.',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    AppRoutes.slide(CloudSyncScreen(controller: controller)),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.play_circle_outline_rounded, color: colors.primary),
                  title: const Text('Preview Opening Animation'),
                  subtitle: const Text('Replay the animated VAULTA splash screen.'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    AppRoutes.slide(
                      SplashScreen(
                        isPreview: true,
                        onFinished: () {
                          if (Navigator.of(context).canPop()) {
                            Navigator.of(context).pop();
                          }
                        },
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.auto_stories_outlined, color: colors.primary),
                  title: const Text('Replay Onboarding Tour'),
                  subtitle: const Text('Walk through storage, guidance, and activity logs.'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    AppRoutes.slide(
                      OnboardingScreen(
                        isPreview: true,
                        onComplete: () {
                          if (Navigator.of(context).canPop()) {
                            Navigator.of(context).pop();
                          }
                        },
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.track_changes_rounded, color: colors.primary),
                  title: const Text('Progress Tracker'),
                  subtitle: const Text('View completed and pending tasks across VAULTA.'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    AppRoutes.slide(ProgressTrackerScreen(controller: controller)),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.bookmarks_outlined, color: colors.primary),
                  title: const Text('Saved Bookmarks'),
                  subtitle: Text(
                    '${controller.bookmarkedGuidesCount} guidance topic${controller.bookmarkedGuidesCount == 1 ? '' : 's'} bookmarked.',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    AppRoutes.slide(BookmarkedGuidesScreen(controller: controller)),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.history_rounded, color: colors.primary),
                  title: const Text('Activity History'),
                  subtitle: const Text('Completed tasks & previously accessed documents.'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    AppRoutes.slide(ActivityHistoryScreen(controller: controller)),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.help_outline_rounded, color: colors.primary),
                  title: const Text('Help & Frequently Asked Questions'),
                  subtitle: const Text('Simple answers with links to guides and checklists.'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    AppRoutes.slide(FaqScreen(controller: controller)),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.print_outlined, color: colors.primary),
                  title: const Text('Printable Summary Report'),
                  subtitle: const Text('Preview & save records, activities, and progress.'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context).push(
                    AppRoutes.slide(PrintableSummaryScreen(controller: controller)),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.copy_all_rounded, color: colors.primary),
                  title: const Text('Export Readiness Summary'),
                  subtitle: const Text('Copy a plain-text snapshot of your Vault & Journal.'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _exportReport(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.restore_rounded, color: vc.drafting),
                  title: const Text('Restore Sample Data'),
                  subtitle: const Text('Reload starter documents, guides, and journal notes.'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _confirmReset(context),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Local Vault Snapshot',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 10),
                  _InfoRow(label: 'Documents Tracked', value: '${controller.documents.length}'),
                  _InfoRow(
                    label: 'Overall Readiness',
                    value: '${(controller.overallReadiness * 100).round()}%',
                  ),
                  _InfoRow(
                    label: 'Guide Steps Done',
                    value: '${controller.completedGuideStepsCount}/${controller.totalGuideStepsCount}',
                  ),
                  _InfoRow(
                    label: 'Journal Entries',
                    value: '${controller.notes.length}',
                  ),
                  _InfoRow(
                    label: 'Activity Records',
                    value: '${controller.activityHistory.length}',
                  ),
                  const _InfoRow(
                    label: 'Data Storage',
                    value: '100% On-Device (Offline)',
                    showDivider: false,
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

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.label,
    required this.value,
    this.showDivider = true,
  });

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
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
              ),
              const Spacer(),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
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
