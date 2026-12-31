/// Target destination when a user taps a helpful reference inside an FAQ answer.
enum FaqReferenceTarget {
  guides,
  serviceInfo,
  checklist,
  eligibility,
  vault,
  settings,
}

/// A single frequently asked question with a simple answer and helpful reference.
class FaqItem {
  const FaqItem({
    required this.id,
    required this.topic,
    required this.question,
    required this.answer,
    required this.referenceLabel,
    required this.referenceNote,
    this.referenceTarget = FaqReferenceTarget.guides,
    this.guideId,
  });

  final String id;
  final String topic;
  final String question;
  final String answer;
  final String referenceLabel;
  final String referenceNote;
  final FaqReferenceTarget referenceTarget;
  final String? guideId;

  bool matchesQuery(String rawQuery) {
    final q = rawQuery.trim().toLowerCase();
    if (q.isEmpty) return true;
    return question.toLowerCase().contains(q) ||
        answer.toLowerCase().contains(q) ||
        topic.toLowerCase().contains(q) ||
        referenceLabel.toLowerCase().contains(q) ||
        referenceNote.toLowerCase().contains(q);
  }
}
