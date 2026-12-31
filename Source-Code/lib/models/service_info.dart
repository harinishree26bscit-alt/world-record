import 'document_category.dart';

/// Structured reference describing a service's eligibility, required documents, and process.
class ServiceInfo {
  const ServiceInfo({
    required this.id,
    required this.title,
    required this.summary,
    required this.category,
    required this.guideId,
    required this.applicationChannel,
    required this.estimatedTimeline,
    required this.feeNote,
    required this.eligibilityPoints,
    required this.requiredDocuments,
    required this.applicationSteps,
  });

  final String id;
  final String title;
  final String summary;
  final DocumentCategory category;
  final String guideId;
  final String applicationChannel;
  final String estimatedTimeline;
  final String feeNote;
  final List<String> eligibilityPoints;
  final List<String> requiredDocuments;
  final List<ApplicationStep> applicationSteps;

  bool matchesQuery(String rawQuery) {
    final q = rawQuery.trim().toLowerCase();
    if (q.isEmpty) return true;
    return title.toLowerCase().contains(q) ||
        summary.toLowerCase().contains(q) ||
        category.label.toLowerCase().contains(q) ||
        applicationChannel.toLowerCase().contains(q) ||
        requiredDocuments.any((d) => d.toLowerCase().contains(q)) ||
        eligibilityPoints.any((e) => e.toLowerCase().contains(q));
  }
}

class ApplicationStep {
  const ApplicationStep({
    required this.stepNumber,
    required this.title,
    required this.detail,
  });

  final int stepNumber;
  final String title;
  final String detail;
}
