import 'document_category.dart';

/// A curated service guide explaining eligibility, required documents, and process steps.
class TopicGuide {
  const TopicGuide({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.estimatedTime,
    required this.difficulty,
    required this.eligibilityCriteria,
    required this.requiredDocuments,
    required this.steps,
    required this.commonPitfalls,
    required this.officialTip,
  });

  final String id;
  final String title;
  final String subtitle;
  final DocumentCategory category;
  final String estimatedTime;
  final String difficulty;
  final List<String> eligibilityCriteria;
  final List<String> requiredDocuments;
  final List<String> steps;
  final List<String> commonPitfalls;
  final String officialTip;

  bool matchesQuery(String rawQuery) {
    final q = rawQuery.trim().toLowerCase();
    if (q.isEmpty) return true;
    return title.toLowerCase().contains(q) ||
        subtitle.toLowerCase().contains(q) ||
        category.label.toLowerCase().contains(q) ||
        requiredDocuments.any((d) => d.toLowerCase().contains(q)) ||
        eligibilityCriteria.any((c) => c.toLowerCase().contains(q));
  }
}
