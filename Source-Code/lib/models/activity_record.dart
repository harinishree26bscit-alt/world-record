import 'package:material_ui/material_ui.dart';

/// Classification for events tracked in the user's personal activity history.
enum ActivityType {
  documentAccessed(
    'document_accessed',
    'Viewed',
    Icons.visibility_outlined,
    Color(0xFF0284C7),
  ),
  documentUpdated(
    'document_updated',
    'Document',
    Icons.description_outlined,
    Color(0xFF0D9488),
  ),
  taskCompleted(
    'task_completed',
    'Completed',
    Icons.check_circle_rounded,
    Color(0xFF059669),
  ),
  guideStepCompleted(
    'guide_step',
    'Guide Step',
    Icons.menu_book_rounded,
    Color(0xFF4F46E5),
  ),
  checklistUpdated(
    'checklist',
    'Checklist',
    Icons.checklist_rtl_rounded,
    Color(0xFFC79334),
  );

  const ActivityType(this.id, this.label, this.icon, this.accentColor);

  final String id;
  final String label;
  final IconData icon;
  final Color accentColor;

  bool get isDocument =>
      this == ActivityType.documentAccessed || this == ActivityType.documentUpdated;

  bool get isCompletedTask =>
      this == ActivityType.taskCompleted ||
      this == ActivityType.guideStepCompleted ||
      this == ActivityType.checklistUpdated;

  static ActivityType fromId(String id) {
    return ActivityType.values.firstWhere(
      (t) => t.id == id,
      orElse: () => ActivityType.documentAccessed,
    );
  }
}

/// Persistent log entry capturing completed tasks and previously accessed documents.
class ActivityRecord {
  const ActivityRecord({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    required this.timestamp,
    this.targetId,
    this.categoryLabel,
  });

  final String id;
  final ActivityType type;
  final String title;
  final String subtitle;
  final DateTime timestamp;
  final String? targetId;
  final String? categoryLabel;

  bool matchesQuery(String rawQuery) {
    final q = rawQuery.trim().toLowerCase();
    if (q.isEmpty) return true;
    return title.toLowerCase().contains(q) ||
        subtitle.toLowerCase().contains(q) ||
        type.label.toLowerCase().contains(q) ||
        (categoryLabel?.toLowerCase().contains(q) ?? false);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.id,
        'title': title,
        'subtitle': subtitle,
        'timestamp': timestamp.toIso8601String(),
        'targetId': targetId,
        'categoryLabel': categoryLabel,
      };

  factory ActivityRecord.fromJson(Map<String, dynamic> json) {
    return ActivityRecord(
      id: json['id'] as String? ?? '',
      type: ActivityType.fromId(json['type'] as String? ?? ''),
      title: json['title'] as String? ?? 'Activity',
      subtitle: json['subtitle'] as String? ?? '',
      timestamp:
          DateTime.tryParse(json['timestamp'] as String? ?? '') ?? DateTime.now(),
      targetId: json['targetId'] as String?,
      categoryLabel: json['categoryLabel'] as String?,
    );
  }
}
