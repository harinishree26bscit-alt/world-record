# VAULTA — Implementation Plan

## Goal
Build **VAULTA**, a premium offline-first Android document storage and service-guidance application in Flutter.

Accessing or understanding document storage often takes time when eligibility rules, required documents, or submission processes are unclear. VAULTA consolidates relevant service information in one place so users can organize documents, follow topic-specific guidance, check readiness, and record what they have learned or completed.

## Screens & Navigation
Bottom `NavigationBar` (5 destinations):
1. **Home (`DashboardScreen`)** — Branded VAULTA hero card, overall readiness ring, expiry alert banner, quick actions, category breakdown, and recommended next steps.
2. **Vault (`VaultScreen`)** — Searchable, filterable, sortable document tracker backed by local persistence; opens `DocumentDetailScreen` and `DocumentFormSheet` (create/edit/delete).
3. **Guides (`GuidesScreen`)** — Curated topic-specific guidance library (eligibility criteria, required documents linked to the user's Vault, step-by-step checklists, common pitfalls, timelines) plus `GuideDetailScreen` and `EligibilityScreen`.
4. **Journal (`JournalScreen`)** — Learning & completion log for insights, todos, reminders, and verified milestones; opens `NoteFormSheet` and supports plain-text summary copy.
5. **Settings (`SettingsScreen`)** — System/Light/Dark theme switch, offline privacy reminder toggle, vault readiness snapshot, plain-text report export, demo data reset, and About VAULTA branding card.

## Data Model & Local Persistence
Offline-first via `shared_preferences` (JSON serialization, no login required, zero external network dependency):
- `DocumentCategory` — 8 structured categories (Identity, Education, Financial, Property, Healthcare, Legal, Travel, Business).
- `DocumentItem` — title, category, status (`missing`, `drafting`, `ready`, `verified`), issuing authority, reference number, storage location, expiry date, requirements checklist, notes, timestamps.
- `TopicGuide` — title, category, summary, estimated timeline, eligibility rules, required document keywords, step-by-step process items, common pitfalls, portal tips, bookmark flag.
- `JournalNote` — title, body, tag (`insight`, `todo`, `verified`, `reminder`), optional linked category/topic, pinned flag, completed flag, updated timestamp.
- `EligibilityScenario` — goal profile used to evaluate live document readiness and highlight gaps.

## Visual Identity & Theme
- **Material 3** with custom Light and Dark palettes (`AppTheme` + `VaultColors` theme extension):
  - Deep midnight navy (`#0B1220` / `#14233C`)
  - Secure teal accent (`#0D9488` light / `#2DD4BF` dark)
  - Champagne gold vault highlight (`#C79334` light / `#F5C46B` dark)
- **Professional Logo:** Custom `1024×1024` geometric folded-document shield launcher icon (`assets/icon.png`) applied via `flutter_launcher_icons`, paired with a vector `VaultaLogo` (`CustomPainter`) widget in the app UI.

## Milestones & Two-Commit Progression Plan
Each checkpoint produces 1 primary commit plus 1 `docs(changelog): record progression for <hash>` commit (40+ genuine commits total):
1. Implementation plan (`IMPLEMENTATION_PLAN.md`)
2. Project rebrand (`vaulta`, `com.vaulta.app`, Android & web metadata)
3. Launcher icon asset and Android mipmap generation
4. Material 3 theme tokens (`VaultColors`, `AppTheme`, `AppConstants`)
5. Date formatting and form validation utilities
6. Document domain models (`DocumentCategory`, `DocumentItem`)
7. Guidance, journal, and eligibility domain models
8. Realistic curated seed data (`SampleData`)
9. Local persistence (`StorageService`) and export service (`VaultExportService`)
10. Reactive state controller (`VaultController`)
11. Brand logo widget (`VaultaLogo`) and base UI components
12. Progress ring, card, and filter bar components
13. App shell, routes, and 5-tab navigation wiring
14. Home Dashboard screen
15. Document Vault list, search, and filter screen
16. Document detail view and add/edit form sheet
17. Topic Guides library and interactive detail screen
18. Eligibility & Readiness Checker screen
19. Learning Journal and note editor sheet
20. Settings, privacy preferences, and About VAULTA screen
21. Unit and widget test suite + full `flutter analyze` / `flutter test` verification
22. Updated `README.md` and release verification notes

## Verification
- `flutter analyze` → 0 errors / 0 warnings target
- `flutter test` → all unit and widget tests passing
- Release build check (`flutter build apk --release`) if SDK/Gradle toolchain completes cleanly

## Risks & Open Notes
- `flutter` and `adb` are installed outside `PATH` (`C:\src\flutter\bin\flutter.bat`, `C:\Android\Sdk\platform-tools\adb.exe`).
- `python` points to the Windows Store stub (`py` provides Python 3.7.5); `update_changelog.py` uses Python 3.9+ type hints, so `CHANGELOG.md` entries will be prepended carefully in the exact required format without modifying the template script.
- Live keylogger `.log` files in `setup/keylogger/Windows/logs/` will not be read or committed.
