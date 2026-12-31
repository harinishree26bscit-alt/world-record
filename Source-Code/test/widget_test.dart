import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vaulta/app.dart';

void main() {
  testWidgets('VAULTA splash screen animates and transitions into onboarding', (tester) async {
    await tester.pumpWidget(const VaultaApp());
    await tester.pump(const Duration(milliseconds: 500));

    // Splash branding visible during opening animation
    expect(find.text('VAULTA'), findsOneWidget);
    expect(find.text('MODERN DOCUMENT VAULT'), findsOneWidget);
    expect(find.text('Preparing your offline vault'), findsOneWidget);

    // Wait for splash animation and cross-fade into onboarding
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('DOCUMENT STORAGE'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
  });

  testWidgets('Onboarding explains all three pillars and opens registration', (tester) async {
    await tester.pumpWidget(const VaultaApp(showSplash: false, showOnboarding: true));
    await tester.pumpAndSettle();

    // Slide 1: Document Storage
    expect(find.text('DOCUMENT STORAGE'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Slide 2: Topic-Specific Guidance
    expect(find.text('TOPIC-SPECIFIC GUIDANCE'), findsOneWidget);
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    // Slide 3: Activity Records
    expect(find.text('ACTIVITY RECORDS'), findsOneWidget);
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();

    expect(find.text('Create your secure VAULTA account'), findsOneWidget);
    expect(find.text('Create Account'), findsOneWidget);
  });

  testWidgets('Registration screen validates and creates a local account', (tester) async {
    await tester.pumpWidget(
      const VaultaApp(
        showSplash: false,
        showOnboarding: false,
        showRegistration: true,
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Harini Shree');
    await tester.enterText(fields.at(1), 'harini@vaulta.app');
    await tester.enterText(fields.at(2), 'Vaulta@2026');
    await tester.enterText(fields.at(3), 'Vaulta@2026');
    await tester.pumpAndSettle();

    expect(find.text('Strong'), findsOneWidget);

    await tester.ensureVisible(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('VAULT READINESS'), findsOneWidget);
    expect(find.text('Welcome back, Harini'), findsOneWidget);

    // Log out via Settings and verify Login screen appears
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Log Out'), findsOneWidget);
    await tester.tap(find.text('Log Out'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back to VAULTA'), findsOneWidget);
    expect(find.text('Forgot Password?'), findsOneWidget);

    // Sign back in with wrong password first
    final loginFields = find.byType(TextFormField);
    await tester.enterText(loginFields.at(0), 'harini@vaulta.app');
    await tester.enterText(loginFields.at(1), 'WrongPass1');
    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(
      find.text('Invalid email or password. Try again or use Forgot Password.'),
      findsOneWidget,
    );

    // Sign in with correct password
    await tester.enterText(loginFields.at(1), 'Vaulta@2026');
    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('VAULT READINESS'), findsOneWidget);
  });

  testWidgets('Forgot password resets local account password', (tester) async {
    await tester.pumpWidget(
      const VaultaApp(
        showSplash: false,
        showOnboarding: false,
        showRegistration: true,
      ),
    );
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Harini Shree');
    await tester.enterText(fields.at(1), 'harini@vaulta.app');
    await tester.enterText(fields.at(2), 'Vaulta@2026');
    await tester.enterText(fields.at(3), 'Vaulta@2026');
    await tester.ensureVisible(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox));
    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log Out'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Forgot Password?'));
    await tester.pumpAndSettle();
    expect(find.text('Reset Password'), findsOneWidget);

    final sheetFields = find.byType(TextFormField);
    await tester.enterText(sheetFields.at(2), 'harini@vaulta.app');
    await tester.enterText(sheetFields.at(3), 'NewPass@99');
    await tester.enterText(sheetFields.at(4), 'NewPass@99');
    await tester.tap(find.text('Update Password'));
    await tester.pumpAndSettle();

    final loginFields = find.byType(TextFormField);
    await tester.enterText(loginFields.at(0), 'harini@vaulta.app');
    await tester.enterText(loginFields.at(1), 'NewPass@99');
    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('VAULT READINESS'), findsOneWidget);
  });

  testWidgets('VAULTA app renders 5-tab navigation and core flows', (tester) async {
    await tester.pumpWidget(
      const VaultaApp(
        showSplash: false,
        showOnboarding: false,
        showRegistration: false,
      ),
    );
    await tester.pumpAndSettle();

    // Home dashboard branding & core sections
    expect(find.text('VAULTA'), findsOneWidget);
    expect(find.text('Guest Workspace'), findsOneWidget);
    expect(find.text('Document Storage'), findsOneWidget);
    expect(find.text('VAULT READINESS'), findsOneWidget);

    // Open Notifications & Reminders from Home top bar
    await tester.tap(find.byTooltip('Notifications & Reminders'));
    await tester.pumpAndSettle();
    expect(find.text('Notifications & Reminders'), findsOneWidget);
    expect(find.text('IMPORTANT UPDATES & ALERTS'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('CUSTOM REMINDERS'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('CUSTOM REMINDERS'), findsOneWidget);
    expect(find.text('Add Reminder'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Profile & Preferences from Dashboard profile card
    await tester.tap(find.text('Guest Workspace'));
    await tester.pumpAndSettle();
    expect(find.text('Profile & Preferences'), findsOneWidget);
    expect(find.text('ACCOUNT SETTINGS'), findsOneWidget);
    expect(find.text('PERSONAL PREFERENCES'), findsOneWidget);

    // Open Cloud Sync & Protected Access from Profile
    await tester.scrollUntilVisible(
      find.text('Cloud Sync & Protected Access'),
      300,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cloud Sync & Protected Access'));
    await tester.pumpAndSettle();
    expect(find.text('Cloud Sync & Security'), findsOneWidget);
    expect(find.text('Protected Document Access'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    final homeList = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('Guidance'), 300, scrollable: homeList);
    expect(find.text('Guidance'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('Recent Activities'), 300, scrollable: homeList);
    expect(find.text('Recent Activities'), findsOneWidget);

    // Navigate to Vault
    await tester.tap(find.text('Vault'));
    await tester.pumpAndSettle();
    expect(find.text('Document Vault'), findsOneWidget);
    expect(find.text('National Identity Card'), findsOneWidget);

    // Open Document Details page and verify key fields
    await tester.tap(find.text('National Identity Card'));
    await tester.pumpAndSettle();
    expect(find.text('Document Details'), findsOneWidget);
    expect(find.text('DOCUMENT NAME'), findsOneWidget);
    expect(find.text('CATEGORY'), findsOneWidget);
    expect(find.text('UPLOAD DATE'), findsOneWidget);
    expect(find.text('STATUS'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Navigate to Guides
    await tester.tap(find.text('Guides'));
    await tester.pumpAndSettle();
    expect(find.text('Topic Guides'), findsOneWidget);
    expect(find.text('All Topics'), findsOneWidget);
    expect(find.text('Eligibility Check'), findsOneWidget);
    expect(find.text('Service Info'), findsOneWidget);

    // Open Saved Bookmarks screen from Guides
    await tester.tap(find.byTooltip('Saved Bookmarks (2)'));
    await tester.pumpAndSettle();
    expect(find.text('Saved Bookmarks'), findsOneWidget);
    expect(find.text('2 Saved Topics'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Service Information page
    await tester.tap(find.text('Service Info'));
    await tester.pumpAndSettle();
    expect(find.text('Service Information'), findsOneWidget);
    expect(find.text('Passport Issuance & Renewal'), findsOneWidget);
    expect(find.text('Eligibility Criteria'), findsOneWidget);
    expect(find.text('Application Process'), findsOneWidget);

    // Launch step-by-step guided walkthrough
    await tester.ensureVisible(find.text('Walkthrough'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Walkthrough'));
    await tester.pumpAndSettle();
    expect(find.text('Guided Walkthrough'), findsOneWidget);
    expect(find.text('Mark Done & Next'), findsOneWidget);
    await tester.tap(find.text('Mark Done & Next'));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Navigate to Journal (Learning Records) and open Activity History
    await tester.tap(find.text('Journal'));
    await tester.pumpAndSettle();
    expect(find.text('Learning Records'), findsOneWidget);
    expect(find.text('IMPORTANT'), findsOneWidget);
    expect(find.text('Save Note'), findsOneWidget);
    await tester.tap(find.byTooltip('Activity History'));
    await tester.pumpAndSettle();
    expect(find.text('Activity History'), findsOneWidget);
    expect(find.text('TASKS DONE'), findsOneWidget);
    expect(find.text('DOCS VIEWED'), findsOneWidget);
    expect(find.text('Completed Tasks'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Progress Tracker from Learning Records
    await tester.tap(find.byTooltip('Progress Tracker'));
    await tester.pumpAndSettle();
    expect(find.text('Progress Tracker'), findsOneWidget);
    expect(find.text('OVERALL COMPLETION'), findsOneWidget);
    expect(find.text('Progress by Section'), findsOneWidget);

    // Open Printable Summary from Progress Tracker
    await tester.tap(find.byTooltip('Printable Summary'));
    await tester.pumpAndSettle();
    expect(find.text('Printable Summary'), findsOneWidget);
    expect(find.text('Save Printable'), findsOneWidget);
    expect(find.text('Save .TXT'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Navigate to Settings
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Create Local Account'), findsOneWidget);
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Preview Opening Animation'), findsOneWidget);
    expect(find.text('Replay Onboarding Tour'), findsOneWidget);
    expect(find.text('Help & Frequently Asked Questions'), findsOneWidget);
    expect(find.text('Offline Privacy Shield'), findsOneWidget);

    // Open FAQ screen and verify content
    await tester.ensureVisible(find.text('Help & Frequently Asked Questions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Help & Frequently Asked Questions'));
    await tester.pumpAndSettle();
    expect(find.text('Help & FAQ'), findsOneWidget);
    expect(find.text('FREQUENTLY ASKED QUESTIONS'), findsOneWidget);
    expect(
      find.text('Are my uploaded documents sent to any cloud server?'),
      findsOneWidget,
    );
  });
}
