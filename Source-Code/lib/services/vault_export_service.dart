import '../core/app_constants.dart';
import '../models/document_item.dart';
import '../models/journal_note.dart';
import '../utils/date_formatters.dart';

/// Generates clean, human-readable offline summaries for clipboard export.
abstract final class VaultExportService {
  static String buildVaultSummary({
    required List<DocumentItem> documents,
    required List<JournalNote> notes,
    required double readiness,
  }) {
    final buffer = StringBuffer();
    buffer.writeln('${AppConstants.appName} — Document Readiness Summary');
    buffer.writeln('Generated: ${DateFormatters.shortDate(DateTime.now())}');
    buffer.writeln('Overall Readiness: ${(readiness * 100).round()}%');
    buffer.writeln('Documents Tracked: ${documents.length}');
    buffer.writeln('Journal Entries: ${notes.length}');
    buffer.writeln('');
    buffer.writeln('=== DOCUMENTS ===');
    for (final doc in documents) {
      final expiry = doc.expiryDate != null
          ? ' | ${DateFormatters.expiryLabel(doc.expiryDate!)}'
          : '';
      buffer.writeln(
        '- [${doc.status.label}] ${doc.title} (${doc.category.label})$expiry'
        ' — Stored in: ${doc.storageLocation}',
      );
    }
    if (notes.isNotEmpty) {
      buffer.writeln('');
      buffer.writeln('=== JOURNAL & KEY LEARNINGS ===');
      for (final note in notes) {
        final mark = note.isCompleted ? '[Done]' : '[${note.tag.label}]';
        buffer.writeln('- $mark ${note.title}: ${note.body}');
      }
    }
    return buffer.toString().trimRight();
  }
}
