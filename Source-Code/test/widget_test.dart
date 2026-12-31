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

    // Home dashboard branding
    expect(find.text('VAULTA'), findsOneWidget);
    expect(find.text('VAULT READINESS'), findsOneWidget);

    // Navigate to Vault
    await tester.tap(find.text('Vault'));
    await tester.pumpAndSettle();
    expect(find.text('Document Vault'), findsOneWidget);
    expect(find.text('National Identity Card'), findsOneWidget);

    // Navigate to Guides
    await tester.tap(find.text('Guides'));
    await tester.pumpAndSettle();
    expect(find.text('Topic Guides'), findsOneWidget);
    expect(find.text('Eligibility & Readiness Checker'), findsOneWidget);

    // Navigate to Journal
    await tester.tap(find.text('Journal'));
    await tester.pumpAndSettle();
    expect(find.text('Learning Journal'), findsOneWidget);

    // Navigate to Settings
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Create Local Account'), findsOneWidget);
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Preview Opening Animation'), findsOneWidget);
    expect(find.text('Replay Onboarding Tour'), findsOneWidget);
    expect(find.text('Offline Privacy Shield'), findsOneWidget);
  });
}
