import 'package:material_ui/material_ui.dart';

import 'core/app_constants.dart';
import 'providers/vault_controller.dart';
import 'screens/dashboard_screen.dart';
import 'screens/document_form_sheet.dart';
import 'screens/eligibility_screen.dart';
import 'screens/guides_screen.dart';
import 'screens/journal_screen.dart';
import 'screens/login_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/register_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/vault_screen.dart';
import 'theme/app_theme.dart';
import 'routes/app_routes.dart';

/// Root VAULTA application widget with Material 3 light/dark themes and 5-tab navigation.
class VaultaApp extends StatefulWidget {
  const VaultaApp({
    super.key,
    this.controller,
    this.showSplash = true,
    this.showOnboarding,
    this.showRegistration,
    this.showLogin,
  });

  final VaultController? controller;
  final bool showSplash;
  final bool? showOnboarding;
  final bool? showRegistration;
  final bool? showLogin;

  @override
  State<VaultaApp> createState() => _VaultaAppState();
}

class _VaultaAppState extends State<VaultaApp> {
  late final VaultController _controller;
  late final bool _ownsController;
  late bool _showingSplash;
  late bool _showingOnboarding;
  late bool _showingRegistration;
  late bool _showingLogin;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? VaultController();
    _showingSplash = widget.showSplash;
    if (!_controller.isInitialized) {
      _controller.initialize();
    }
    _showingOnboarding = widget.showOnboarding ?? !_controller.hasSeenOnboarding;
    _showingRegistration = widget.showRegistration ?? false;
    _showingLogin = widget.showLogin ?? (_controller.isRegistered && !_controller.isLoggedIn);
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  Future<void> _openAddDocument(BuildContext navContext) async {
    await DocumentFormSheet.show(navContext, controller: _controller);
  }

  void _openEligibility(BuildContext navContext) {
    Navigator.of(navContext).push(
      AppRoutes.slide(EligibilityScreen(controller: _controller)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _controller.themeMode,
          home: Builder(
            builder: (navContext) {
              final screens = <Widget>[
                DashboardScreen(
                  controller: _controller,
                  onOpenTab: (index) => setState(() => _selectedIndex = index),
                  onAddDocument: () => _openAddDocument(navContext),
                  onOpenEligibility: () => _openEligibility(navContext),
                  onLoggedOut: () {
                    setState(() {
                      _selectedIndex = 0;
                      _showingLogin = true;
                    });
                  },
                ),
                VaultScreen(controller: _controller),
                GuidesScreen(
                  controller: _controller,
                  onOpenEligibility: () => _openEligibility(navContext),
                ),
                JournalScreen(controller: _controller),
                SettingsScreen(
                  controller: _controller,
                  onLoggedOut: () {
                    setState(() {
                      _selectedIndex = 0;
                      _showingLogin = true;
                    });
                  },
                ),
              ];

              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 420),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: _showingSplash
                    ? SplashScreen(
                        key: const ValueKey('vaulta_splash'),
                        onFinished: () {
                          if (mounted) {
                            setState(() => _showingSplash = false);
                          }
                        },
                      )
                    : _showingOnboarding
                        ? OnboardingScreen(
                            key: const ValueKey('vaulta_onboarding'),
                            onComplete: () async {
                              await _controller.completeOnboarding();
                              if (mounted) {
                                setState(() {
                                  _showingOnboarding = false;
                                  if (!_controller.isRegistered) {
                                    _showingRegistration = true;
                                  }
                                });
                              }
                            },
                          )
                        : _showingRegistration
                            ? RegisterScreen(
                                key: const ValueKey('vaulta_register'),
                                controller: _controller,
                                onRegistered: () {
                                  if (mounted) {
                                    setState(() {
                                      _showingRegistration = false;
                                      _showingLogin = false;
                                    });
                                  }
                                },
                                onSwitchToLogin: () {
                                  if (mounted) {
                                    setState(() {
                                      _showingRegistration = false;
                                      _showingLogin = true;
                                    });
                                  }
                                },
                                onContinueAsGuest: () {
                                  if (mounted) {
                                    setState(() => _showingRegistration = false);
                                  }
                                },
                              )
                            : _showingLogin
                                ? LoginScreen(
                                    key: const ValueKey('vaulta_login'),
                                    controller: _controller,
                                    onLoggedIn: () {
                                      if (mounted) {
                                        setState(() => _showingLogin = false);
                                      }
                                    },
                                    onCreateAccount: () {
                                      if (mounted) {
                                        setState(() {
                                          _showingLogin = false;
                                          _showingRegistration = true;
                                        });
                                      }
                                    },
                                    onContinueAsGuest: () {
                                      if (mounted) {
                                        setState(() => _showingLogin = false);
                                      }
                                    },
                                  )
                                : Scaffold(
                        key: const ValueKey('vaulta_shell'),
                        body: IndexedStack(index: _selectedIndex, children: screens),
                        bottomNavigationBar: Container(
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(
                                color: Theme.of(navContext).colorScheme.outlineVariant,
                              ),
                            ),
                          ),
                          child: NavigationBar(
                            selectedIndex: _selectedIndex,
                            onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
                            destinations: const [
                              NavigationDestination(
                                icon: Icon(Icons.space_dashboard_outlined),
                                selectedIcon: Icon(Icons.space_dashboard_rounded),
                                label: 'Home',
                              ),
                              NavigationDestination(
                                icon: Icon(Icons.folder_outlined),
                                selectedIcon: Icon(Icons.folder_rounded),
                                label: 'Vault',
                              ),
                              NavigationDestination(
                                icon: Icon(Icons.menu_book_outlined),
                                selectedIcon: Icon(Icons.menu_book_rounded),
                                label: 'Guides',
                              ),
                              NavigationDestination(
                                icon: Icon(Icons.edit_note_outlined),
                                selectedIcon: Icon(Icons.edit_note_rounded),
                                label: 'Journal',
                              ),
                              NavigationDestination(
                                icon: Icon(Icons.settings_outlined),
                                selectedIcon: Icon(Icons.settings_rounded),
                                label: 'Settings',
                              ),
                            ],
                          ),
                        ),
                      ),
              );
            },
          ),
        );
      },
    );
  }
}
