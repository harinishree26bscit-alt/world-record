import 'package:material_ui/material_ui.dart';

import 'document_category.dart';

enum NoteTag {
  insight('insight', 'Insight', Icons.lightbulb_outline_rounded, Color(0xFF0D9488)),
  todo('todo', 'Action Item', Icons.check_box_outlined, Color(0xFF4F46E5)),
  verified('verified', 'Completed', Icons.verified_outlined, Color(0xFF059669)),
  reminder('reminder', 'Reminder', Icons.notifications_active_outlined, Color(0xFFD97706));

  const NoteTag(this.id, this.label, this.icon, this.color);

  final String id;
  final String label;
  final IconData icon;
  final Color color;

  static NoteTag fromId(String id) {
    return NoteTag.values.firstWhere(
      (t) => t.id == id,
      orElse: () => NoteTag.insight,
    );
  }
}

/// A learning or completion journal note linked to a document category or process.
class JournalNote {
  const JournalNote({
    required this.id,
    required this.title,
    required this.body,
    required this.tag,
    required this.updatedAt,
    this.linkedCategory,
    this.sourceReference = '',
    this.isPinned = false,
    this.isCompleted = false,
  });

  final String id;
  final String title;
  final String body;
  final NoteTag tag;
  final DateTime updatedAt;
  final DocumentCategory? linkedCategory;
  final String sourceReference;
  final bool isPinned;
  final bool isCompleted;

  bool matchesQuery(String rawQuery) {
    final q = rawQuery.trim().toLowerCase();
    if (q.isEmpty) return true;
    return title.toLowerCase().contains(q) ||
        body.toLowerCase().contains(q) ||
        sourceReference.toLowerCase().contains(q) ||
        tag.label.toLowerCase().contains(q) ||
        (linkedCategory?.label.toLowerCase().contains(q) ?? false);
  }

  JournalNote copyWith({
    String? id,
    String? title,
    String? body,
    NoteTag? tag,
    DateTime? updatedAt,
    DocumentCategory? linkedCategory,
    bool clearCategory = false,
    String? sourceReference,
    bool? isPinned,
    bool? isCompleted,
  }) {
    return JournalNote(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      tag: tag ?? this.tag,
      updatedAt: updatedAt ?? this.updatedAt,
      linkedCategory: clearCategory ? null : (linkedCategory ?? this.linkedCategory),
      sourceReference: sourceReference ?? this.sourceReference,
      isPinned: isPinned ?? this.isPinned,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'tag': tag.id,
        'updatedAt': updatedAt.toIso8601String(),
        'linkedCategory': linkedCategory?.id,
        'sourceReference': sourceReference,
        'isPinned': isPinned,
        'isCompleted': isCompleted,
      };

  factory JournalNote.fromJson(Map<String, dynamic> json) {
    final catId = json['linkedCategory'] as String?;
    return JournalNote(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled Note',
      body: json['body'] as String? ?? '',
      tag: NoteTag.fromId(json['tag'] as String? ?? 'insight'),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
      linkedCategory: catId != null && catId.isNotEmpty ? DocumentCategory.fromId(catId) : null,
      sourceReference: json['sourceReference'] as String? ?? '',
      isPinned: json['isPinned'] as bool? ?? false,
      isCompleted: json['isCompleted'] as bool? ?? false,
    );
  }
}
