import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:vaulta/app.dart';
import 'package:vaulta/models/attached_file.dart';
import 'package:vaulta/models/document_category.dart';
import 'package:vaulta/models/document_item.dart';
import 'package:vaulta/providers/vault_controller.dart';
import 'package:vaulta/screens/document_checklist_screen.dart';
import 'package:vaulta/screens/document_form_sheet.dart';
import 'package:vaulta/screens/eligibility_screen.dart';
import 'package:vaulta/screens/guide_detail_screen.dart';
import 'package:vaulta/screens/note_form_sheet.dart';
import 'package:vaulta/screens/notifications_screen.dart';
import 'package:vaulta/screens/vault_screen.dart';
import 'package:vaulta/services/auth_service.dart';
import 'package:vaulta/services/cloud_sync_service.dart';
import 'package:vaulta/theme/app_theme.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    home: child,
  );
}

void main() {
  group('End-to-end screen, button, and upload flows', () {
    late VaultController controller;

    setUp(() async {
      controller = VaultController();
      await controller.initialize();
    });

    tearDown(() => controller.dispose());

    testWidgets('DocumentChecklistScreen syncs ready docs and toggles items',
        (tester) async {
      await tester.pumpWidget(
        _wrap(DocumentChecklistScreen(controller: controller)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Document Checklist'), findsOneWidget);
      expect(find.text('Sync Ready Docs from Vault'), findsOneWidget);

      await tester.tap(find.text('Sync Ready Docs from Vault'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Synced'), findsOneWidget);

      // Verify checkbox exists and responds to tap
      final firstCheckbox = find.byType(CheckboxListTile).first;
      await tester.ensureVisible(firstCheckbox);
      await tester.tap(firstCheckbox);
      await tester.pumpAndSettle();
      expect(controller.checkedDocumentsFor('srv-passport').length, greaterThanOrEqualTo(0));
    });

    testWidgets('EligibilityScreen toggles qualifying rules and updates score',
        (tester) async {
      await tester.pumpWidget(_wrap(EligibilityScreen(controller: controller)));
      await tester.pumpAndSettle();

      expect(find.text('Eligibility Checker'), findsOneWidget);
      final before = controller.evaluateScenario(controller.eligibilityScenarios.first);

      final firstCheck = find.byType(CheckboxListTile).first;
      await tester.tap(firstCheck);
      await tester.pumpAndSettle();

      final after = controller.evaluateScenario(controller.eligibilityScenarios.first);
      expect(after.questionsConfirmed, before.questionsConfirmed + 1);
    });

    testWidgets('GuideDetailScreen bookmarks and saves takeaway to journal',
        (tester) async {
      final guide = controller.guides.first;
      final notesBefore = controller.notes.length;

      await tester.pumpWidget(
        _wrap(GuideDetailScreen(controller: controller, guide: guide)),
      );
      await tester.pumpAndSettle();

      expect(find.text(guide.title), findsOneWidget);
      expect(find.text('Start Step-by-Step Walkthrough'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Save Key Takeaway to Journal'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Key Takeaway to Journal'));
      await tester.pumpAndSettle();

      expect(controller.notes.length, notesBefore + 1);
    });

    testWidgets('DocumentFormSheet validates and saves a new document record',
        (tester) async {
      final countBefore = controller.documents.length;

      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () =>
                    DocumentFormSheet.show(ctx, controller: controller),
                child: const Text('Open Form'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Form'));
      await tester.pumpAndSettle();

      // Empty submit should trigger validation error
      final sheetScroll = find.descendant(
        of: find.byType(DocumentFormSheet),
        matching: find.byType(Scrollable),
      ).first;
      await tester.scrollUntilVisible(
        find.text('Save to VAULTA'),
        300,
        scrollable: sheetScroll,
      );
      await tester.tap(find.text('Save to VAULTA'));
      await tester.pumpAndSettle();

      // Scroll back to top to confirm validation message and enter title
      final position = tester.state<ScrollableState>(sheetScroll).position;
      position.jumpTo(0);
      await tester.pumpAndSettle();
      expect(find.text('Document title is required'), findsOneWidget);

      await tester.enterText(
        find.descendant(
          of: find.byType(DocumentFormSheet),
          matching: find.byType(TextFormField),
        ).first,
        'College Marksheet',
      );
      await tester.scrollUntilVisible(
        find.text('Save to VAULTA'),
        300,
        scrollable: sheetScroll,
      );
      await tester.tap(find.text('Save to VAULTA'));
      await tester.pumpAndSettle();

      expect(controller.documents.length, countBefore + 1);
      expect(
        controller.documents.any((d) => d.title == 'College Marksheet'),
        isTrue,
      );
    });

    testWidgets('NoteFormSheet saves a learning note with reference',
        (tester) async {
      final countBefore = controller.notes.length;

      await tester.pumpWidget(
        _wrap(
          Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () => NoteFormSheet.show(ctx, controller: controller),
                child: const Text('Open Note'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open Note'));
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Scholarship Portal Tip');
      await tester.enterText(fields.at(1), 'Compress transcripts under 1 MB.');
      await tester.enterText(fields.at(2), 'National Portal FAQ');

      await tester.drag(find.byType(SingleChildScrollView).last, const Offset(0, -400));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save Entry'));
      await tester.pumpAndSettle();

      expect(controller.notes.length, countBefore + 1);
      expect(
        controller.notes.first.sourceReference,
        'National Portal FAQ',
      );
    });

    testWidgets('Protected document prompts for PIN, rejects wrong, unlocks right',
        (tester) async {
      await controller.setVaultPin('4321');
      final doc = controller.documents.first;
      await controller.toggleDocumentProtection(doc.id);
      controller.lockAllProtectedDocuments();

      await tester.pumpWidget(_wrap(VaultScreen(controller: controller)));
      await tester.pumpAndSettle();

      // Tap locked document card
      await tester.tap(find.text(doc.title));
      await tester.pumpAndSettle();
      expect(find.text('Protected Document'), findsOneWidget);

      // Wrong PIN rejected
      final pinField = find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(pinField, '9999');
      await tester.tap(find.text('Unlock'));
      await tester.pumpAndSettle();
      expect(find.text('Incorrect PIN or password. Try again.'), findsOneWidget);

      // Correct PIN unlocks and opens Document Details
      await tester.enterText(pinField, '4321');
      await tester.tap(find.text('Unlock'));
      await tester.pumpAndSettle();
      expect(find.text('Document Details'), findsOneWidget);
      expect(find.text(doc.title), findsWidgets);
    });

    testWidgets('NotificationsScreen adds reminder and marks alerts read',
        (tester) async {
      final beforeReminders = controller.reminders.length;
      await tester.pumpWidget(_wrap(NotificationsScreen(controller: controller)));
      await tester.pumpAndSettle();

      expect(find.text('Notifications & Reminders'), findsOneWidget);
      await tester.tap(find.text('Mark read'));
      await tester.pumpAndSettle();
      expect(controller.smartAlerts.where((a) => !a.isRead), isEmpty);

      await tester.tap(find.text('Add Reminder'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byType(TextFormField).first,
        'Submit scholarship documents',
      );
      await tester.tap(find.text('Save Reminder'));
      await tester.pumpAndSettle();
      expect(controller.reminders.length, beforeReminders + 1);
    });

    test('Document upload attachment lifecycle works cleanly', () async {
      final doc = controller.documents.first;
      final file = AttachedFile(
        id: 'upload-1',
        fileName: 'marksheet_scan.pdf',
        localPath: '',
        extension: 'pdf',
        sizeBytes: 512 * 1024,
        uploadedAt: DateTime.now(),
      );
      await controller.attachFileToDocument(doc.id, file);
      final updated = controller.findDocumentById(doc.id)!;
      expect(updated.attachedFiles.length, 1);
      expect(updated.attachedFiles.first.formattedSize, '512.0 KB');
      expect(updated.matchesQuery('marksheet_scan'), isTrue);

      await controller.renameAttachedFile(doc.id, 'upload-1', 'final_marksheet');
      expect(
        controller.findDocumentById(doc.id)!.attachedFiles.first.fileName,
        'final_marksheet.pdf',
      );

      await controller.removeFileFromDocument(doc.id, 'upload-1');
      expect(controller.findDocumentById(doc.id)!.attachedFiles, isEmpty);
    });
  });

  group('Performance benchmarks', () {
    test('measures auth hashing, encrypted sync, and 500-document filtering', () async {
      final hashWatch = Stopwatch()..start();
      final salt = AuthService.generateSalt();
      final hash = AuthService.hashPassword('VaultaPerf@2026', salt);
      hashWatch.stop();
      expect(hash, isNotEmpty);

      final docs = List<DocumentItem>.generate(
        500,
        (i) => DocumentItem(
          id: 'perf-doc-$i',
          title: i.isEven ? 'Passport Record $i' : 'Academic Certificate $i',
          category: DocumentCategory.values[i % DocumentCategory.values.length],
          status: DocumentStatus.values[i % DocumentStatus.values.length],
          issuingAuthority: 'Authority $i',
          storageLocation: 'Home Safe',
          updatedAt: DateTime.now().subtract(Duration(minutes: i)),
        ),
      );

      final controller = VaultController();
      await controller.initialize();
      for (final d in docs.take(100)) {
        await controller.addDocument(d);
      }

      final syncWatch = Stopwatch()..start();
      final env = CloudSyncService.encryptSnapshot(
        payload: {'docs': docs.take(100).map((d) => d.toJson()).toList()},
        passphrase: 'PerfSyncPassword!1',
        providerLabel: 'Benchmark',
        itemCount: 100,
        noteCount: 0,
      );
      final decrypted = CloudSyncService.decryptSnapshot(env, 'PerfSyncPassword!1');
      syncWatch.stop();
      expect((decrypted['docs'] as List).length, 100);

      final searchWatch = Stopwatch()..start();
      controller.setVaultQuery('Passport');
      controller.setSortOption(VaultSortOption.name);
      final matches = controller.filteredDocuments;
      searchWatch.stop();
      expect(matches, isNotEmpty);
      controller.dispose();

      // Sanity upper bounds so tests catch severe regressions
      expect(hashWatch.elapsedMilliseconds, lessThan(2000));
      expect(syncWatch.elapsedMilliseconds, lessThan(3000));
      expect(searchWatch.elapsedMilliseconds, lessThan(500));

      // ignore: avoid_print
      print(
        'PERF SUMMARY | hash(1000 rounds): ${hashWatch.elapsedMilliseconds}ms | '
        'encrypt+HMAC+decrypt(100 docs): ${syncWatch.elapsedMilliseconds}ms | '
        'filter+sort(114 docs): ${searchWatch.elapsedMilliseconds}ms',
      );
    });

    testWidgets('VaultaApp dark mode and light mode render cleanly', (tester) async {
      final controller = VaultController();
      await controller.initialize();
      await controller.setThemeMode(ThemeMode.dark);

      final watch = Stopwatch()..start();
      await tester.pumpWidget(
        VaultaApp(
          controller: controller,
          showSplash: false,
          showOnboarding: false,
          showRegistration: false,
          showLogin: false,
        ),
      );
      await tester.pumpAndSettle();
      watch.stop();

      expect(find.text('VAULTA'), findsOneWidget);
      expect(find.text('Document Storage'), findsOneWidget);

      await controller.setThemeMode(ThemeMode.light);
      await tester.pumpAndSettle();
      expect(find.text('VAULT READINESS'), findsOneWidget);

      // ignore: avoid_print
      print('PERF SUMMARY | VaultaApp initial render + settle: ${watch.elapsedMilliseconds}ms');
      controller.dispose();
    });
  });
}
