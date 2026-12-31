import 'document_category.dart';

/// Scenario used by the Eligibility & Readiness Checker to evaluate a user's Vault.
class EligibilityScenario {
  const EligibilityScenario({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.guideId,
    required this.requiredDocKeywords,
    required this.qualifyingQuestions,
  });

  final String id;
  final String title;
  final String description;
  final DocumentCategory category;
  final String guideId;
  final List<String> requiredDocKeywords;
  final List<String> qualifyingQuestions;
}

class EligibilityResult {
  const EligibilityResult({
    required this.scenario,
    required this.matchedDocuments,
    required this.missingDocuments,
    required this.readinessRatio,
    required this.questionsConfirmed,
    required this.totalQuestions,
  });

  final EligibilityScenario scenario;
  final List<String> matchedDocuments;
  final List<String> missingDocuments;
  final double readinessRatio;
  final int questionsConfirmed;
  final int totalQuestions;

  bool get isReadyToApply =>
      missingDocuments.isEmpty && questionsConfirmed == totalQuestions;

  int get readinessPercent => (readinessRatio * 100).round();
}
