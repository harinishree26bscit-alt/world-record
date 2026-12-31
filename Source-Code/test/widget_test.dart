import 'package:flutter_test/flutter_test.dart';
import 'package:vaulta/app.dart';

void main() {
  testWidgets('VAULTA splash screen animates and transitions into home shell', (tester) async {
    await tester.pumpWidget(const VaultaApp());
    await tester.pump(const Duration(milliseconds: 500));

    // Splash branding visible during opening animation
    expect(find.text('VAULTA'), findsOneWidget);
    expect(find.text('MODERN DOCUMENT VAULT'), findsOneWidget);
    expect(find.text('Preparing your offline vault'), findsOneWidget);

    // Wait for splash animation and cross-fade transition to finish
    await tester.pumpAndSettle(const Duration(milliseconds: 300));
    expect(find.text('VAULT READINESS'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('VAULTA app renders 5-tab navigation and core flows', (tester) async {
    await tester.pumpWidget(const VaultaApp(showSplash: false));
    await tester.pumpAndSettle();

    // Home dashboard branding
    expect(find.text('VAULTA'), findsOneWidget);
    expect(find.text('VAULT READINESS'), findsOneWidget);

    // Navigation bar tabs
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Vault'), findsOneWidget);
    expect(find.text('Guides'), findsOneWidget);
    expect(find.text('Journal'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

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
    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Preview Opening Animation'), findsOneWidget);
    expect(find.text('Offline Privacy Shield'), findsOneWidget);
  });
}
