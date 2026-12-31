import 'package:material_ui/material_ui.dart';

enum ReminderPriority {
  high('high', 'High', Color(0xFFDC2626), Icons.priority_high_rounded),
  normal('normal', 'Normal', Color(0xFF0D9488), Icons.notifications_active_outlined),
  low('low', 'Low', Color(0xFF64748B), Icons.schedule_rounded);

  const ReminderPriority(this.id, this.label, this.color, this.icon);

  final String id;
  final String label;
  final Color color;
  final IconData icon;

  static ReminderPriority fromId(String id) {
    return ReminderPriority.values.firstWhere(
      (p) => p.id == id,
      orElse: () => ReminderPriority.normal,
    );
  }
}

/// Custom user reminder saved offline in VAULTA's Notifications & Reminders center.
class ReminderItem {
  const ReminderItem({
    required this.id,
    required this.title,
    required this.dueDate,
    this.note = '',
    this.priority = ReminderPriority.normal,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final DateTime dueDate;
  final String note;
  final ReminderPriority priority;
  final bool isCompleted;

  bool get isOverdue {
    if (isCompleted) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);
    return due.isBefore(today);
  }

  ReminderItem copyWith({
    String? id,
    String? title,
    DateTime? dueDate,
    String? note,
    ReminderPriority? priority,
    bool? isCompleted,
  }) {
    return ReminderItem(
      id: id ?? this.id,
      title: title ?? this.title,
      dueDate: dueDate ?? this.dueDate,
      note: note ?? this.note,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'dueDate': dueDate.toIso8601String(),
        'note': note,
        'priority': priority.id,
        'isCompleted': isCompleted,
      };

  factory ReminderItem.fromJson(Map<String, dynamic> json) {
    return ReminderItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Reminder',
      dueDate:
          DateTime.tryParse(json['dueDate'] as String? ?? '') ?? DateTime.now(),
      note: json['note'] as String? ?? '',
      priority: ReminderPriority.fromId(json['priority'] as String? ?? 'normal'),
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }
}

/// Generated smart notification representing a pending activity or important update.
class SmartAlert {
  const SmartAlert({
    required this.id,
    required this.title,
    required this.message,
    required this.badge,
    required this.icon,
    required this.color,
    required this.isRead,
    required this.targetType,
    this.targetId,
  });

  final String id;
  final String title;
  final String message;
  final String badge;
  final IconData icon;
  final Color color;
  final bool isRead;
  final String targetType; // 'document', 'note', 'sync', 'checklist'
  final String? targetId;
}
