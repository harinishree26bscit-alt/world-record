import 'package:flutter_test/flutter_test.dart';
import 'package:vaulta/models/document_category.dart';
import 'package:vaulta/models/document_item.dart';
import 'package:vaulta/models/journal_note.dart';
import 'package:vaulta/utils/date_formatters.dart';
import 'package:vaulta/utils/validators.dart';

void main() {
  group('DocumentItem serialization and helpers', () {
    test('round-trips through JSON cleanly', () {
      final now = DateTime(2026, 12, 31, 10, 0);
      final expiry = DateTime(2027, 2, 15);
      final doc = DocumentItem(
        id: 'd1',
        title: 'International Passport',
        category: DocumentCategory.travel,
        status: DocumentStatus.ready,
        issuingAuthority: 'Passport Office',
        storageLocation: 'Home Safe',
        referenceNumber: 'P-123456',
        expiryDate: expiry,
        notes: 'Keep photocopy',
        requirements: const ['2 blank pages'],
        isImportant: true,
        updatedAt: now,
      );

      final restored = DocumentItem.fromJson(doc.toJson());
      expect(restored.id, doc.id);
      expect(restored.title, doc.title);
      expect(restored.category, DocumentCategory.travel);
      expect(restored.status, DocumentStatus.ready);
      expect(restored.expiryDate, expiry);
      expect(restored.isImportant, isTrue);
      expect(restored.requirements, ['2 blank pages']);
      expect(restored.isExpiringSoon(now), isTrue);
      expect(restored.isExpired(now), isFalse);
      expect(restored.matchesQuery('passport'), isTrue);
      expect(restored.matchesQuery('degree'), isFalse);
    });

    test('DocumentStatus cycles through all stages', () {
      expect(DocumentStatus.missing.next, DocumentStatus.drafting);
      expect(DocumentStatus.drafting.next, DocumentStatus.ready);
      expect(DocumentStatus.ready.next, DocumentStatus.verified);
      expect(DocumentStatus.verified.next, DocumentStatus.missing);
    });
  });

  group('JournalNote serialization', () {
    test('round-trips through JSON with category and flags', () {
      final note = JournalNote(
        id: 'n1',
        title: 'KYC takeaway',
        body: 'Watermark copies before sharing.',
        tag: NoteTag.insight,
        linkedCategory: DocumentCategory.identity,
        isPinned: true,
        isCompleted: false,
        updatedAt: DateTime(2026, 12, 31),
      );
      final restored = JournalNote.fromJson(note.toJson());
      expect(restored.title, 'KYC takeaway');
      expect(restored.tag, NoteTag.insight);
      expect(restored.linkedCategory, DocumentCategory.identity);
      expect(restored.isPinned, isTrue);
    });
  });

  group('Formatters and Validators', () {
    test('DateFormatters produces accurate labels', () {
      final ref = DateTime(2026, 12, 31);
      expect(DateFormatters.shortDate(ref), '31 Dec 2026');
      expect(DateFormatters.expiryLabel(DateTime(2026, 12, 31), now: ref), 'Expires today');
      expect(DateFormatters.expiryLabel(DateTime(2026, 12, 29), now: ref), 'Expired 2d ago');
      expect(DateFormatters.expiryLabel(DateTime(2027, 1, 10), now: ref), 'Expires in 10d');
    });

    test('Validators enforce required text and optional reference rules', () {
      expect(Validators.requiredText('', label: 'Title'), isNotNull);
      expect(Validators.requiredText('A', label: 'Title'), isNotNull);
      expect(Validators.requiredText('Passport', label: 'Title'), isNull);
      expect(Validators.optionalReference(''), isNull);
      expect(Validators.optionalReference('AB'), isNotNull);
      expect(Validators.optionalReference('REF-100'), isNull);
    });
  });
}
