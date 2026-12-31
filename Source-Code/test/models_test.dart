import 'package:flutter_test/flutter_test.dart';
import 'package:vaulta/models/attached_file.dart';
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

    test('DocumentCategory exposes core categories and legacy mapping', () {
      final labels = DocumentCategory.values.map((c) => c.label).toList();
      expect(labels, containsAll(['Personal', 'Educational', 'Government', 'Financial', 'Other']));
      expect(DocumentCategory.fromId('identity'), DocumentCategory.government);
      expect(DocumentCategory.fromId('educational'), DocumentCategory.education);
      expect(DocumentCategory.fromId('unknown_cat'), DocumentCategory.other);
    });

    test('AttachedFile formats sizes and detects file types', () {
      final pdf = AttachedFile(
        id: 'f1',
        fileName: 'passport_scan.pdf',
        localPath: '/vault/passport_scan.pdf',
        extension: 'pdf',
        sizeBytes: 2048,
        uploadedAt: DateTime(2026, 12, 31),
      );
      expect(pdf.isPdf, isTrue);
      expect(pdf.isImage, isFalse);
      expect(pdf.formattedSize, '2.0 KB');
      final restored = AttachedFile.fromJson(pdf.toJson());
      expect(restored.fileName, 'passport_scan.pdf');
      expect(restored.sizeBytes, 2048);

      final img = AttachedFile(
        id: 'f2',
        fileName: 'id_front.png',
        localPath: '/vault/id_front.png',
        extension: 'png',
        sizeBytes: 1572864,
        uploadedAt: DateTime(2026, 12, 31),
      );
      expect(img.isImage, isTrue);
      expect(img.formattedSize, '1.50 MB');
    });
  });

  group('JournalNote serialization', () {
    test('round-trips through JSON with category and flags', () {
      final note = JournalNote(
        id: 'n1',
        title: 'KYC takeaway',
        body: 'Watermark copies before sharing.',
        tag: NoteTag.insight,
        linkedCategory: DocumentCategory.personal,
        sourceReference: 'Official KYC Checklist',
        isPinned: true,
        isCompleted: false,
        updatedAt: DateTime(2026, 12, 31),
      );
      final restored = JournalNote.fromJson(note.toJson());
      expect(restored.title, 'KYC takeaway');
      expect(restored.tag, NoteTag.insight);
      expect(restored.linkedCategory, DocumentCategory.personal);
      expect(restored.sourceReference, 'Official KYC Checklist');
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
