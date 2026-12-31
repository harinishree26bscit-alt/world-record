import 'package:flutter_test/flutter_test.dart';
import 'package:vaulta/core/service_catalog.dart';
import 'package:vaulta/models/activity_record.dart';
import 'package:vaulta/models/attached_file.dart';
import 'package:vaulta/models/document_category.dart';
import 'package:vaulta/models/document_item.dart';
import 'package:vaulta/models/journal_note.dart';
import 'package:vaulta/models/reminder_item.dart';
import 'package:vaulta/providers/vault_controller.dart';
import 'package:vaulta/services/vault_export_service.dart';

void main() {
  late VaultController controller;

  setUp(() async {
    controller = VaultController();
    await controller.initialize();
  });

  tearDown(() => controller.dispose());

  test('initializes with curated starter Vault, guides, and notes', () {
    expect(controller.isInitialized, isTrue);
    expect(controller.documents.length, greaterThanOrEqualTo(10));
    expect(controller.guides.length, greaterThanOrEqualTo(5));
    expect(controller.notes.length, greaterThanOrEqualTo(4));
    expect(controller.overallReadiness, inInclusiveRange(0.1, 1.0));
  });

  test('supports document CRUD and filtering', () async {
    final initialCount = controller.documents.length;
    final added = DocumentItem(
      id: 'doc-test-visa',
      title: 'Schengen Visa Sticker',
      category: DocumentCategory.travel,
      status: DocumentStatus.verified,
      issuingAuthority: 'Embassy',
      storageLocation: 'Home Safe',
      updatedAt: DateTime.now(),
    );

    await controller.addDocument(added);
    expect(controller.documents.length, initialCount + 1);

    controller.setVaultQuery('Schengen');
    expect(controller.filteredDocuments.length, 1);
    expect(controller.filteredDocuments.first.id, 'doc-test-visa');

    await controller.deleteDocument('doc-test-visa');
    expect(controller.findDocumentById('doc-test-visa'), isNull);
  });

  test('tracks guide steps, bookmarks, and eligibility scoring', () async {
    final guide = controller.guides.first;
    final before = controller.completedStepsFor(guide.id).length;
    await controller.toggleGuideStep(guide.id, guide.steps.length - 1);
    expect(controller.completedStepsFor(guide.id).length, before + 1);

    final scenario = controller.eligibilityScenarios.first;
    final resBefore = controller.evaluateScenario(scenario);
    controller.toggleEligibilityQuestion(scenario.id, 0);
    final resAfter = controller.evaluateScenario(scenario);
    expect(resAfter.questionsConfirmed, resBefore.questionsConfirmed + 1);

    final initialBookmarks = controller.bookmarkedGuidesCount;
    expect(initialBookmarks, greaterThanOrEqualTo(1));
    await controller.clearBookmarkedGuides();
    expect(controller.bookmarkedGuidesCount, 0);
    await controller.toggleGuideBookmark(guide.id);
    expect(controller.isGuideBookmarked(guide.id), isTrue);
    expect(controller.bookmarkedGuidesCount, 1);
  });

  test('supports journal notes CRUD and summary export', () async {
    final initial = controller.notes.length;
    await controller.addNote(
      JournalNote(
        id: 'note-test',
        title: 'Scholarship PDF tip',
        body: 'Keep scan under 1 MB.',
        tag: NoteTag.insight,
        updatedAt: DateTime.now(),
      ),
    );
    expect(controller.notes.length, initial + 1);

    final report = controller.generateExportReport();
    expect(report, contains('VAULTA'));
    expect(report, contains('Scholarship PDF tip'));

    await controller.toggleNoteCompleted('note-test');
    expect(
      controller.notes.firstWhere((n) => n.id == 'note-test').isCompleted,
      isTrue,
    );
  });

  test('supports folder organization and file attachments', () async {
    final doc = controller.documents.first;
    await controller.moveDocumentToFolder(doc.id, 'Visa 2027');
    expect(controller.availableFolders, contains('Visa 2027'));

    controller.setSelectedFolder('Visa 2027');
    expect(controller.filteredDocuments.map((d) => d.id), contains(doc.id));
    controller.clearVaultFilters();

    final attachment = AttachedFile(
      id: 'att-1',
      fileName: 'receipt.pdf',
      localPath: '',
      extension: 'pdf',
      sizeBytes: 4096,
      uploadedAt: DateTime.now(),
    );
    await controller.attachFileToDocument(doc.id, attachment);
    expect(controller.totalAttachedFilesCount, greaterThanOrEqualTo(1));
    expect(controller.findDocumentById(doc.id)!.attachedFiles.first.fileName, 'receipt.pdf');

    await controller.renameAttachedFile(doc.id, 'att-1', 'passport_receipt');
    expect(
      controller.findDocumentById(doc.id)!.attachedFiles.first.fileName,
      'passport_receipt.pdf',
    );

    await controller.renameDocument(doc.id, 'Updated Vault Record');
    expect(controller.findDocumentById(doc.id)!.title, 'Updated Vault Record');

    await controller.removeFileFromDocument(doc.id, 'att-1');
    expect(controller.findDocumentById(doc.id)!.attachedFiles, isEmpty);
  });

  test('tracks service document checklist and syncs with Vault', () async {
    final passportService = ServiceCatalog.services.first;
    final added = await controller.syncChecklistWithVault(passportService);
    expect(added, greaterThanOrEqualTo(1));
    expect(
      controller.isChecklistDocumentChecked(
        passportService.id,
        'National Identity Card',
      ),
      isTrue,
    );

    await controller.toggleChecklistDocument(
      passportService.id,
      'National Identity Card',
    );
    expect(
      controller.isChecklistDocumentChecked(
        passportService.id,
        'National Identity Card',
      ),
      isFalse,
    );

    await controller.clearServiceChecklist(passportService.id);
    expect(controller.checkedDocumentsFor(passportService.id), isEmpty);
  });

  test('records accessed documents and completed tasks in activity history', () async {
    final before = controller.activityHistory.length;
    final doc = controller.documents.first;
    await controller.recordDocumentAccess(doc);
    expect(controller.activityHistory.length, before + 1);
    expect(controller.activityHistory.first.type, ActivityType.documentAccessed);
    expect(controller.activityHistory.first.targetId, doc.id);

    // Rapid duplicate view is deduplicated
    await controller.recordDocumentAccess(doc);
    expect(controller.activityHistory.length, before + 1);

    final pendingNote = controller.notes.firstWhere((n) => !n.isCompleted);
    final tasksBefore = controller.completedTaskActivitiesCount;
    await controller.toggleNoteCompleted(pendingNote.id);
    expect(controller.completedTaskActivitiesCount, tasksBefore + 1);
    expect(controller.activityHistory.first.type, ActivityType.taskCompleted);

    await controller.clearActivityHistory();
    expect(controller.activityHistory, isEmpty);
  });

  test('manages reminders and smart notification read states', () async {
    expect(controller.smartAlerts, isNotEmpty);
    final initialUnread = controller.unreadNotificationsCount;
    expect(initialUnread, greaterThan(0));

    final added = ReminderItem(
      id: 'rem-test-1',
      title: 'Renew health policy',
      dueDate: DateTime.now().add(const Duration(days: 7)),
      priority: ReminderPriority.high,
    );
    await controller.addReminder(added);
    expect(controller.reminders.any((r) => r.id == 'rem-test-1'), isTrue);

    await controller.toggleReminderCompleted('rem-test-1');
    expect(
      controller.reminders.firstWhere((r) => r.id == 'rem-test-1').isCompleted,
      isTrue,
    );

    await controller.markAllAlertsRead();
    expect(controller.smartAlerts.where((a) => !a.isRead), isEmpty);

    await controller.deleteReminder('rem-test-1');
    expect(controller.reminders.any((r) => r.id == 'rem-test-1'), isFalse);
  });

  test('generates printable text and HTML summaries', () {
    final text = VaultExportService.buildPrintableText(
      profile: controller.userProfile,
      documents: controller.documents,
      notes: controller.notes,
      activities: controller.activityHistory,
      guides: controller.guides,
      guideProgress: controller.guideProgressRatio,
      checklistDoneCount: (_) => 1,
      readiness: controller.overallReadiness,
    );
    expect(text, contains('PRINTABLE SUMMARY REPORT'));
    expect(text, contains('SAVED RECORDS'));
    expect(text, contains('LEARNING & CHECKLIST PROGRESS'));

    final html = VaultExportService.buildPrintableHtml(
      profile: controller.userProfile,
      documents: controller.documents,
      notes: controller.notes,
      activities: controller.activityHistory,
      guides: controller.guides,
      guideProgress: controller.guideProgressRatio,
      checklistDoneCount: (_) => 1,
      readiness: controller.overallReadiness,
    );
    expect(html, contains('<!DOCTYPE html>'));
    expect(html, contains('@media print'));
    expect(html, contains('VAULTA'));
  });

  test('tracks onboarding completion state', () async {
    expect(controller.hasSeenOnboarding, isFalse);
    await controller.completeOnboarding();
    expect(controller.hasSeenOnboarding, isTrue);
    await controller.resetOnboarding();
    expect(controller.hasSeenOnboarding, isFalse);
  });
}
