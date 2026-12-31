import 'package:material_ui/material_ui.dart';

import '../models/reminder_item.dart';
import '../providers/vault_controller.dart';
import '../routes/app_routes.dart';
import '../theme/vault_colors.dart';
import '../utils/date_formatters.dart';
import '../utils/validators.dart';
import '../widgets/empty_state_view.dart';
import 'cloud_sync_screen.dart';
import 'document_detail_screen.dart';
import 'note_form_sheet.dart';

/// Unified Notifications & Reminders center for pending activities and important updates.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    super.key,
    required this.controller,
  });

  final VaultController controller;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  Future<void> _showAddReminderSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _AddReminderSheet(controller: widget.controller),
    );
  }

  void _openAlert(SmartAlert alert) {
    final c = widget.controller;
    c.markAlertRead(alert.id);
    if (alert.targetType == 'document' && alert.targetId != null) {
      Navigator.of(context).push(
        AppRoutes.slide(
          DocumentDetailScreen(controller: c, documentId: alert.targetId!),
        ),
      );
    } else if (alert.targetType == 'note' && alert.targetId != null) {
      final note = c.notes.where((n) => n.id == alert.targetId).firstOrNull;
      if (note != null) {
        NoteFormSheet.show(context, controller: c, existing: note);
      }
    } else if (alert.targetType == 'sync') {
      Navigator.of(context).push(
        AppRoutes.slide(CloudSyncScreen(controller: c)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final c = widget.controller;
        final alerts = c.smartAlerts;
        final reminders = c.reminders;
        final unread = c.unreadNotificationsCount;
        final colors = Theme.of(context).colorScheme;
        final vc = context.vaultColors;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Notifications & Reminders'),
            actions: [
              if (unread > 0)
                TextButton(
                  onPressed: c.markAllAlertsRead,
                  child: const Text('Mark read'),
                ),
              const SizedBox(width: 4),
            ],
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 96),
            children: [
              // Summary banner
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF0E1B33), Color(0xFF15294A), Color(0xFF0F2F42)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFF2DD4BF).withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5C46B).withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(
                        Icons.notifications_active_rounded,
                        color: Color(0xFFF5C46B),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            unread > 0
                                ? '$unread Unread Update${unread == 1 ? '' : 's'}'
                                : 'All caught up',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            '${c.pendingRemindersCount} pending reminder${c.pendingRemindersCount == 1 ? '' : 's'} · ${alerts.length} smart alert${alerts.length == 1 ? '' : 's'}',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.74),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),
              Text(
                'IMPORTANT UPDATES & ALERTS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              if (alerts.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('No urgent alerts right now.'),
                  ),
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < alerts.length; i++) ...[
                        _AlertTile(
                          alert: alerts[i],
                          onTap: () => _openAlert(alerts[i]),
                        ),
                        if (i != alerts.length - 1) const Divider(height: 1, indent: 64),
                      ],
                    ],
                  ),
                ),

              const SizedBox(height: 20),
              Text(
                'CUSTOM REMINDERS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              if (reminders.isEmpty)
                EmptyStateView(
                  icon: Icons.alarm_add_outlined,
                  title: 'No custom reminders yet',
                  subtitle: 'Schedule reminders for renewals, pickups, or backups.',
                  actionLabel: 'Add Reminder',
                  onAction: _showAddReminderSheet,
                )
              else
                Card(
                  child: Column(
                    children: [
                      for (var i = 0; i < reminders.length; i++) ...[
                        Builder(
                          builder: (_) {
                            final r = reminders[i];
                            return ListTile(
                              leading: InkWell(
                                onTap: () => c.toggleReminderCompleted(r.id),
                                borderRadius: BorderRadius.circular(99),
                                child: Icon(
                                  r.isCompleted
                                      ? Icons.check_circle_rounded
                                      : Icons.radio_button_unchecked_rounded,
                                  color: r.isCompleted ? vc.verified : r.priority.color,
                                ),
                              ),
                              title: Text(
                                r.title,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  decoration:
                                      r.isCompleted ? TextDecoration.lineThrough : null,
                                  color: r.isCompleted
                                      ? colors.onSurfaceVariant
                                      : colors.onSurface,
                                ),
                              ),
                              subtitle: Text(
                                '${DateFormatters.expiryLabel(r.dueDate)}${r.note.isNotEmpty ? ' · ${r.note}' : ''}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: r.isOverdue
                                      ? vc.missing
                                      : colors.onSurfaceVariant,
                                ),
                              ),
                              trailing: IconButton(
                                tooltip: 'Delete reminder',
                                onPressed: () => c.deleteReminder(r.id),
                                icon: Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            );
                          },
                        ),
                        if (i != reminders.length - 1) const Divider(height: 1),
                      ],
                    ],
                  ),
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'reminders_fab',
            onPressed: _showAddReminderSheet,
            icon: const Icon(Icons.add_alert_rounded),
            label: const Text('Add Reminder'),
          ),
        );
      },
    );
  }
}

class _AddReminderSheet extends StatefulWidget {
  const _AddReminderSheet({required this.controller});

  final VaultController controller;

  @override
  State<_AddReminderSheet> createState() => _AddReminderSheetState();
}

class _AddReminderSheetState extends State<_AddReminderSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  DateTime _dueDate = DateTime.now().add(const Duration(days: 3));
  ReminderPriority _priority = ReminderPriority.normal;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    await widget.controller.addReminder(
      ReminderItem(
        id: 'rem-${DateTime.now().microsecondsSinceEpoch}',
        title: _titleCtrl.text.trim(),
        note: _noteCtrl.text.trim(),
        dueDate: _dueDate,
        priority: _priority,
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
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
              'New Reminder',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Reminder Title *',
                hintText: 'e.g., Renew utility bill proof',
                prefixIcon: Icon(Icons.notifications_active_outlined),
              ),
              validator: (v) => Validators.requiredText(v, label: 'Title'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _noteCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<ReminderPriority>(
              initialValue: _priority,
              decoration: const InputDecoration(
                labelText: 'Priority',
                prefixIcon: Icon(Icons.flag_outlined),
              ),
              items: [
                for (final p in ReminderPriority.values)
                  DropdownMenuItem(value: p, child: Text(p.label)),
              ],
              onChanged: (v) {
                if (v != null) setState(() => _priority = v);
              },
            ),
            const SizedBox(height: 10),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_outlined),
              title: const Text('Due Date'),
              subtitle: Text(DateFormatters.shortDate(_dueDate)),
              trailing: TextButton(
                onPressed: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _dueDate,
                    firstDate: DateTime.now().subtract(const Duration(days: 1)),
                    lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
                  );
                  if (picked != null) {
                    setState(() => _dueDate = picked);
                  }
                },
                child: const Text('Change'),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.add_alert_rounded),
              label: const Text('Save Reminder'),
            ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AlertTile extends StatelessWidget {
  const _AlertTile({required this.alert, required this.onTap});

  final SmartAlert alert;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: alert.color.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(alert.icon, color: alert.color, size: 19),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (!alert.isRead)
                        Container(
                          width: 7,
                          height: 7,
                          margin: const EdgeInsets.only(right: 6),
                          decoration: BoxDecoration(
                            color: alert.color,
                            shape: BoxShape.circle,
                          ),
                        ),
                      Expanded(
                        child: Text(
                          alert.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight:
                                    alert.isRead ? FontWeight.w600 : FontWeight.w800,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    alert.message,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                          height: 1.32,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
              decoration: BoxDecoration(
                color: alert.color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(99),
              ),
              child: Text(
                alert.badge,
                style: TextStyle(
                  color: alert.color,
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
