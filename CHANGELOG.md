# Changelog

All notable commit-by-commit progressions for this project are documented in this file (most recent first).

---

## [4fd9b20] - 2026-12-31 15:44:00 IST

- **Progression**: `7adc491` --> `9ccba17` --> `4fd9b20`
- **Old Commit Hash**: `7adc491` (changelog commit: `9ccba17`)
- **New Commit Hash**: `4fd9b20`
- **Timestamp (IST)**: `2026-12-31 15:44:00 IST`
- **Commit Message**: `test(verify): add full-app verification suite and fix dialog/form lifecycle bugs`

### Progression Summary
Added Source-Code/test/full_app_verification_test.dart (10 tests covering DocumentChecklistScreen, EligibilityScreen, GuideDetailScreen, DocumentFormSheet validation/save, NoteFormSheet save with reference, ProtectedAccessDialog PIN reject/unlock, NotificationsScreen CRUD/read-state, attachment upload/rename/remove lifecycle, Stopwatch performance benchmarks, and dark/light theme rendering).
Fixed two real production bugs caught by the suite: refactored ProtectedAccessDialog into StatefulWidget dialogs (_UnlockDocumentDialog, _SetPinDialog) so TextEditingControllers dispose cleanly in State.dispose(), and replaced lazy ListView inside Form in document_form_sheet.dart and note_form_sheet.dart with SingleChildScrollView+Column so scrolled-off required fields stay mounted and validated.
Verified with flutter analyze (0 issues, 3.8s) and flutter test (40/40 passed).

### Keylogger Report
Detected session log `2026-12-31__15-00-03.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `4fd9b20` reflects the staged VAULTA verification suite and bug-fix changes only.

---

## [7adc491] - 2026-12-31 15:43:43 IST

- **Progression**: `bfe61b2` --> `0b9227c` --> `7adc491`
- **Old Commit Hash**: `bfe61b2` (changelog commit: `0b9227c`)
- **New Commit Hash**: `7adc491`
- **Timestamp (IST)**: `2026-12-31 15:43:43 IST`
- **Commit Message**: `feat(notifications): add Notifications & Reminders center with smart alerts`

### Progression Summary
Added ReminderPriority, ReminderItem, and SmartAlert models plus initialReminders() sample data and local persistence (keyReminders, keyReadAlertIds) in StorageService.
Built NotificationsScreen with auto-generated smart alerts (expiring documents using expiryWarningDays, pending checklist/activity updates), custom reminder CRUD, mark-read/mark-all-read actions, and a StatefulWidget _AddReminderSheet with SingleChildScrollView+Column form layout.
Wired notification bell with unread Badge into DashboardScreen, added Notifications & Reminders tile in SettingsScreen, and added unit and widget tests.

### Keylogger Report
Detected session log `2026-12-31__15-00-03.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `7adc491` reflects the staged VAULTA notifications and reminders changes only.

---

## [bfe61b2] - 2026-12-31 15:25:36 IST

- **Progression**: `96f3110` --> `3366ce4` --> `bfe61b2`
- **Old Commit Hash**: `96f3110` (changelog commit: `3366ce4`)
- **New Commit Hash**: `bfe61b2`
- **Timestamp (IST)**: `2026-12-31 15:25:36 IST`
- **Commit Message**: `feat(profile,security): add Profile & Preferences, encrypted cloud sync, and PIN-protected docs`

### Progression Summary
Added ProfileScreen with Account Settings (edit profile, change password, logout, remove account) and Personal Preferences (theme, default folder/category, expiry alert window, privacy shield).
Built CloudSyncService and CloudSyncScreen with CSPRNG salt/nonce, 1,000-round SHA-256 KDF, CTR-style XOR encryption, constant-time HMAC-SHA256 verification, restore, and .vaulta bundle export.
Added protected document access (isProtected flag, salted SHA-256 Vault Access PIN, ProtectedAccessDialog, lock/unlock controls) plus unit and widget tests (flutter analyze: 0 issues, 29/29 tests passing).

### Keylogger Report
Detected session log `2026-12-31__15-00-03.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `bfe61b2` reflects the staged VAULTA profile, cloud sync, and protection changes only.

---

## [96f3110] - 2026-12-31 13:49:56 IST

- **Progression**: `7e4d4f0` --> `676d55d` --> `96f3110`
- **Old Commit Hash**: `7e4d4f0` (changelog commit: `676d55d`)
- **New Commit Hash**: `96f3110`
- **Timestamp (IST)**: `2026-12-31 13:49:56 IST`
- **Commit Message**: `feat(export): add Printable Summary preview with HTML and text report export`

### Progression Summary
Extended VaultExportService with buildPrintableText(), buildPrintableHtml() (print-ready A4 CSS), and savePrintableFile() for offline report saving.
Created PrintableSummaryScreen with section toggles (Saved Records, Progress, Learning Notes, Activities), white-paper preview, clipboard copy, Save .TXT, and Save Printable HTML actions.
Wired into SettingsScreen and ProgressTrackerScreen, with unit and widget test coverage (flutter analyze: 0 issues, 24/24 tests passing).

### Keylogger Report
Detected session log `2026-12-31__13-13-32.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `96f3110` reflects the staged VAULTA printable summary changes only.

---

## [7e4d4f0] - 2026-12-31 13:46:34 IST

- **Progression**: `4a14824` --> `36c3953` --> `7e4d4f0`
- **Old Commit Hash**: `4a14824` (changelog commit: `36c3953`)
- **New Commit Hash**: `7e4d4f0`
- **Timestamp (IST)**: `2026-12-31 13:46:34 IST`
- **Commit Message**: `feat(bookmarks): add Saved Bookmarks screen for important guidance topics`

### Progression Summary
Added BookmarkedGuidesScreen displaying saved guidance topics with search, undoable removal SnackBar, Clear All confirmation, and direct walkthrough launch.
Added bookmarkedGuides, bookmarkedGuidesCount, and clearBookmarkedGuides() to VaultController with offline persistence.
Wired Saved Bookmarks into GuidesScreen and SettingsScreen, plus unit and widget tests (flutter analyze: 0 issues, 23/23 tests passing).

### Keylogger Report
Detected session log `2026-12-31__13-13-32.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `7e4d4f0` reflects the staged VAULTA bookmark changes only.

---

## [4a14824] - 2026-12-31 13:44:23 IST

- **Progression**: `da87528` --> `bcf5052` --> `4a14824`
- **Old Commit Hash**: `da87528` (changelog commit: `bcf5052`)
- **New Commit Hash**: `4a14824`
- **Timestamp (IST)**: `2026-12-31 13:44:23 IST`
- **Commit Message**: `feat(progress): add Progress Tracker for completed and pending activities`

### Progression Summary
Added ProgressTrackerScreen consolidating completed and pending activities across Documents, Guide Steps, Service Checklists, and Learning Records.
Includes an Overall Completion hero banner, section progress bars, All/Pending/Completed filters, interactive completion toggles, and tap-to-open navigation.
Wired entry points on DashboardScreen, JournalScreen, and SettingsScreen, plus widget test coverage (flutter analyze: 0 issues, 23/23 tests passing).

### Keylogger Report
Detected session log `2026-12-31__13-13-32.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `4a14824` reflects the staged VAULTA progress tracker changes only.

---

## [da87528] - 2026-12-31 13:42:14 IST

- **Progression**: `24c0067` --> `1875a02` --> `da87528`
- **Old Commit Hash**: `24c0067` (changelog commit: `1875a02`)
- **New Commit Hash**: `da87528`
- **Timestamp (IST)**: `2026-12-31 13:42:14 IST`
- **Commit Message**: `feat(records): enhance Learning Records with references, important filter, and note copy`

### Progression Summary
Added sourceReference field on JournalNote, NoteFormSheet, and SampleData so users can save key portal notes, office hours, or helplines alongside learning records.
Upgraded JournalScreen into Learning Records with a Saved/Important/Completed summary banner, Important filter chip, and Save Note action.
Added one-tap Copy button and reference display to NoteCard, plus unit and widget test updates (flutter analyze: 0 issues, 23/23 tests passing).

### Keylogger Report
Detected session log `2026-12-31__13-13-32.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `da87528` reflects the staged VAULTA learning records changes only.

---

## [24c0067] - 2026-12-31 13:38:29 IST

- **Progression**: `031e7e3` --> `1902162` --> `24c0067`
- **Old Commit Hash**: `031e7e3` (changelog commit: `1902162`)
- **New Commit Hash**: `24c0067`
- **Timestamp (IST)**: `2026-12-31 13:38:29 IST`
- **Commit Message**: `feat(history): add personal activity history for completed tasks and accessed documents`

### Progression Summary
Added ActivityRecord model, persistent StorageService storage, and curated starter entries tracking completed tasks and previously accessed documents.
Built searchable ActivityHistoryScreen with summary metrics (Total, Tasks Done, Docs Viewed), filter chips, Today/Yesterday/Earlier grouping, clear confirmation, and tap-to-open navigation.
Wired automatic logging into VaultController and DocumentDetailScreen, plus entry points on DashboardScreen, JournalScreen, and SettingsScreen (flutter analyze: 0 issues, 23/23 tests passing).

### Keylogger Report
Detected session log `2026-12-31__13-13-32.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `24c0067` reflects the staged VAULTA activity history changes only.

---

## [031e7e3] - 2026-12-31 12:55:06 IST

- **Progression**: `7d050f6` --> `d257b4c` --> `031e7e3`
- **Old Commit Hash**: `7d050f6` (changelog commit: `d257b4c`)
- **New Commit Hash**: `031e7e3`
- **Timestamp (IST)**: `2026-12-31 12:55:06 IST`
- **Commit Message**: `feat(faq): add searchable Help & FAQ section with in-app references`

### Progression Summary
Added FaqItem model, FaqCatalog (10 practical Q&As across Privacy, Storage, Eligibility, Documents, and Process), and searchable FaqScreen.
Each FAQ expands to show a plain-English answer plus a clickable reference card linking directly to the relevant Guide, Checklist, Service Info, Eligibility Checker, Vault, or Settings screen.
Wired FAQ entry points into GuidesScreen and SettingsScreen, plus widget test coverage (flutter analyze: 0 issues, 5/5 widget tests passing).

### Keylogger Report
Detected session log `2026-12-31__12-00-50.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `031e7e3` reflects the staged VAULTA FAQ changes only.

---

## [7d050f6] - 2026-12-31 12:49:24 IST

- **Progression**: `5e48829` --> `7b7bd00` --> `7d050f6`
- **Old Commit Hash**: `5e48829` (changelog commit: `7b7bd00`)
- **New Commit Hash**: `7d050f6`
- **Timestamp (IST)**: `2026-12-31 12:49:24 IST`
- **Commit Message**: `feat(checklist): add per-service Document Checklist with Vault sync`

### Progression Summary
Added DocumentChecklistScreen with service selector pills, live completion percentage, Sync Ready Docs from Vault, clipboard export, and reset controls.
Persisted per-service checklist state in StorageService and VaultController, and added initialTitle/initialCategory support in DocumentFormSheet for one-tap missing-doc uploads.
Wired checklist shortcuts in ServiceInfoScreen and GuidesScreen, plus unit tests (flutter analyze: 0 issues, 22/22 tests passing).

### Keylogger Report
Detected session log `2026-12-31__12-00-50.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `7d050f6` reflects the staged VAULTA document checklist changes only.

---

## [5e48829] - 2026-12-31 12:46:48 IST

- **Progression**: `fc4f319` --> `00432e6` --> `5e48829`
- **Old Commit Hash**: `fc4f319` (changelog commit: `00432e6`)
- **New Commit Hash**: `5e48829`
- **Timestamp (IST)**: `2026-12-31 12:46:48 IST`
- **Commit Message**: `feat(guides): add interactive step-by-step ProcedureNavigatorScreen`

### Progression Summary
Added ProcedureNavigatorScreen delivering a focused one-step-at-a-time walkthrough across PREPARE, VERIFY, SUBMIT, and ARCHIVE phases.
Synced step completion live with VaultController, surfaced Vault document readiness checks, and added a Log Completion to Journal button when finished.
Wired launch buttons from GuideDetailScreen and ServiceInfoScreen, plus end-to-end widget test verification (flutter analyze: 0 issues, 5/5 widget tests passing).

### Keylogger Report
Detected session log `2026-12-31__12-00-50.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `5e48829` reflects the staged VAULTA step-by-step guide changes only.

---

## [fc4f319] - 2026-12-31 12:43:48 IST

- **Progression**: `c815ddb` --> `99370f0` --> `fc4f319`
- **Old Commit Hash**: `c815ddb` (changelog commit: `99370f0`)
- **New Commit Hash**: `fc4f319`
- **Timestamp (IST)**: `2026-12-31 12:43:48 IST`
- **Commit Message**: `feat(services): add Service Information page for eligibility, docs, and process`

### Progression Summary
Added ServiceInfo model, ServiceCatalog (5 key real-world services), and expandable ServiceInfoScreen explaining eligibility, live Vault-matched required documents, and step-by-step application processes.
Added Service Info quick access cards/links in GuidesScreen and DashboardScreen, with search, category filter chips, fee notes, and links to Eligibility Checker and full guides.
Updated widget_test.dart to exercise the Service Information page end-to-end (flutter analyze: 0 issues, 21/21 tests passing).

### Keylogger Report
Detected session log `2026-12-31__12-00-50.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `fc4f319` reflects the staged VAULTA service information changes only.

---

## [c815ddb] - 2026-12-31 12:39:54 IST

- **Progression**: `ca4ccb8` --> `3dbf3be` --> `c815ddb`
- **Old Commit Hash**: `ca4ccb8` (changelog commit: `3dbf3be`)
- **New Commit Hash**: `c815ddb`
- **Timestamp (IST)**: `2026-12-31 12:39:54 IST`
- **Commit Message**: `feat(guides): add topic category filters and save-to-journal takeaway action`

### Progression Summary
Added horizontal topic category filters and a plain-English intro banner to GuidesScreen.
Added a Save Key Takeaway to Journal button on GuideDetailScreen to capture tips directly into the Learning Journal.
Expanded widget_test.dart to verify Document Details overview fields and Topic Guides filtering (flutter analyze: 0 issues, 21/21 tests passing).

### Keylogger Report
Detected session log `2026-12-31__12-00-50.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `c815ddb` reflects the staged VAULTA changes only.

---

## [ca4ccb8] - 2026-12-31 12:39:49 IST

- **Progression**: `5a3c57c` --> `d2470f5` --> `ca4ccb8`
- **Old Commit Hash**: `5a3c57c` (changelog commit: `d2470f5`)
- **New Commit Hash**: `ca4ccb8`
- **Timestamp (IST)**: `2026-12-31 12:39:49 IST`
- **Commit Message**: `feat(vault): add file upload, folders, categories, preview, rename, download, and details`

### Progression Summary
Added real offline file upload (file_picker + path_provider), AttachedFile model, FileVaultService, and custom folder organization.
Updated DocumentCategory to lead with Personal, Educational, Government, Financial, and Other plus backward-compatible legacy ID mapping.
Implemented DocumentPreviewSheet, DocumentActions (rename/download/delete), Vault card menus, and Document Details overview card (Name, Category, Upload Date, Status).

### Keylogger Report
Detected session log `2026-12-31__12-00-50.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `ca4ccb8` reflects the staged VAULTA changes only.

---

## [5a3c57c] - 2026-12-31 12:24:19 IST

- **Progression**: `af17e99` --> `52df183` --> `5a3c57c`
- **Old Commit Hash**: `af17e99` (changelog commit: `52df183`)
- **New Commit Hash**: `5a3c57c`
- **Timestamp (IST)**: `2026-12-31 12:24:19 IST`
- **Commit Message**: `feat(home): add Profile, Storage, Guidance, and Recent Activities sections`

### Progression Summary
Redesigned DashboardScreen into 4 distinct sections: Profile summary card, Document Storage readiness overview, Guidance hub with Eligibility check and featured playbooks, and unified Recent Activities feed.
Added relative-timestamped activity entries merging latest document updates and Learning Journal milestones with tap-to-open detail access.
Updated widget_test.dart to scroll and verify all dashboard sections (flutter analyze: 0 issues, 5/5 widget tests passing).

### Keylogger Report
Detected session log `2026-12-31__12-00-50.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `5a3c57c` reflects the staged VAULTA dashboard changes only.

---

## [af17e99] - 2026-12-31 12:19:36 IST

- **Progression**: `ef4c6cc` --> `9b7977c` --> `af17e99`
- **Old Commit Hash**: `ef4c6cc` (changelog commit: `9b7977c`)
- **New Commit Hash**: `af17e99`
- **Timestamp (IST)**: `2026-12-31 12:19:36 IST`
- **Commit Message**: `feat(auth): add login screen, forgot password reset, and logout flow`

### Progression Summary
Added LoginScreen with email/password sign-in, mismatch error banner, password visibility toggle, and Forgot Password reset modal.
Added persistent session state (keySessionActive) supporting logout without deleting the local account, plus bidirectional Login/Register switching.
Updated SettingsScreen with Log Out action and added unit/widget tests covering sign-in, reset, and logout (flutter analyze: 0 issues, 18/18 tests passing).

### Keylogger Report
Detected session log `2026-12-31__12-00-50.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `af17e99` reflects the staged VAULTA login and logout changes only.

---

## [ef4c6cc] - 2026-12-31 12:14:33 IST

- **Progression**: `bc4670e` --> `4308028` --> `ef4c6cc`
- **Old Commit Hash**: `bc4670e` (changelog commit: `4308028`)
- **New Commit Hash**: `ef4c6cc`
- **Timestamp (IST)**: `2026-12-31 12:14:33 IST`
- **Commit Message**: `feat(auth): add secure local registration with salted SHA-256 hashing`

### Progression Summary
Added AuthService using CSPRNG random salt + 1,000-round SHA-256 password hashing (crypto package) and UserProfile persistence without storing plaintext passwords.
Built RegisterScreen with full name, email, password strength meter, live rule chips, confirm password, visibility toggles, and privacy consent.
Wired registration after onboarding, added Dashboard greeting and Settings account card/sign-out, plus auth/widget tests (flutter analyze: 0 issues, 17/17 tests passing).

### Keylogger Report
Detected session log `2026-12-31__12-00-50.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `ef4c6cc` reflects the staged VAULTA registration changes only.

---

## [bc4670e] - 2026-12-31 12:10:46 IST

- **Progression**: `f1c2d4d` --> `cbda07d` --> `bc4670e`
- **Old Commit Hash**: `f1c2d4d` (changelog commit: `cbda07d`)
- **New Commit Hash**: `bc4670e`
- **Timestamp (IST)**: `2026-12-31 12:10:46 IST`
- **Commit Message**: `feat(onboarding): add 3-slide tour for storage, guidance, and activity logs`

### Progression Summary
Added OnboardingScreen with 3 rich visual slides covering Document Storage, Topic-Specific Guidance, and Activity Records.
Persisted onboarding completion in StorageService and VaultController, wired after SplashScreen in VaultaApp, and added replay access in SettingsScreen.
Added unit and widget tests covering onboarding flow and persistence (flutter analyze: 0 issues, 13/13 tests passing).

### Keylogger Report
Detected session log `2026-12-31__12-00-50.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `bc4670e` reflects the staged VAULTA onboarding changes only.

---

## [f1c2d4d] - 2026-12-31 12:08:37 IST

- **Progression**: `5741824` --> `2498e47` --> `f1c2d4d`
- **Old Commit Hash**: `5741824` (changelog commit: `2498e47`)
- **New Commit Hash**: `f1c2d4d`
- **Timestamp (IST)**: `2026-12-31 12:08:37 IST`
- **Commit Message**: `feat(splash): add animated VAULTA opening splash screen`

### Progression Summary
Added SplashScreen with deep midnight-navy gradient, ambient glow, concentric vault rings, logo reveal, wordmark slide, divider sweep, and progress bar.
Wired AnimatedSwitcher cross-fade launch transition in VaultaApp and added a replay preview entry in SettingsScreen.
Added widget test verifying splash animation and transition (flutter analyze: 0 issues, 11/11 tests passing).

### Keylogger Report
Detected session log `2026-12-31__12-00-50.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `f1c2d4d` reflects the staged VAULTA splash screen changes only.

---

## [5741824] - 2026-12-31 12:03:22 IST

- **Progression**: `080b459` --> `1608167` --> `5741824`
- **Old Commit Hash**: `080b459` (changelog commit: `1608167`)
- **New Commit Hash**: `5741824`
- **Timestamp (IST)**: `2026-12-31 12:03:22 IST`
- **Commit Message**: `docs(readme): document VAULTA features, logo, architecture, and verification`

### Progression Summary
Rewrote README.md to present VAULTA's purpose, offline-first architecture, features, and icon preview.
Documented project structure, run/build commands, and two-commit changelog workflow.

### Keylogger Report
Detected session log `2026-12-31__12-00-50.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `5741824` reflects the staged VAULTA development changes only.

---

## [080b459] - 2026-12-31 12:03:19 IST

- **Progression**: `e0dc8f9` --> `5d66cc4` --> `080b459`
- **Old Commit Hash**: `e0dc8f9` (changelog commit: `5d66cc4`)
- **New Commit Hash**: `080b459`
- **Timestamp (IST)**: `2026-12-31 12:03:19 IST`
- **Commit Message**: `test(suite): add unit and widget tests for models, state, and navigation`

### Progression Summary
Added models_test.dart verifying JSON round-trips, expiry labels, status cycling, and validators.
Added vault_controller_test.dart covering CRUD, search, guide progress, eligibility scoring, and exports.
Updated widget_test.dart to exercise all 5 VAULTA navigation tabs (10/10 tests passing).

### Keylogger Report
Detected session log `2026-12-31__12-00-50.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `080b459` reflects the staged VAULTA development changes only.

---

## [e0dc8f9] - 2026-12-31 12:03:17 IST

- **Progression**: `1687dfb` --> `4174ff1` --> `e0dc8f9`
- **Old Commit Hash**: `1687dfb` (changelog commit: `4174ff1`)
- **New Commit Hash**: `e0dc8f9`
- **Timestamp (IST)**: `2026-12-31 12:03:17 IST`
- **Commit Message**: `refactor(state): use initializing formal for StorageService in VaultController`

### Progression Summary
Simplified VaultController constructor to use Dart initializing formal this._storage.
Verified flutter analyze now passes with 0 issues found.

### Keylogger Report
Detected session log `2026-12-31__12-00-50.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `e0dc8f9` reflects the staged VAULTA development changes only.

---

## [1687dfb] - 2026-12-31 12:03:15 IST

- **Progression**: `c87f2be` --> `c4dbaca` --> `1687dfb`
- **Old Commit Hash**: `c87f2be` (changelog commit: `c4dbaca`)
- **New Commit Hash**: `1687dfb`
- **Timestamp (IST)**: `2026-12-31 12:03:15 IST`
- **Commit Message**: `feat(settings): add theme switcher, privacy shield, export, and About card`

### Progression Summary
Implemented SettingsScreen with branded VAULTA card, System/Light/Dark picker, and privacy shield toggle.
Added clipboard readiness summary export, sample data reset confirmation, and live local Vault snapshot.

### Keylogger Report
Detected session log `2026-12-31__12-00-50.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `1687dfb` reflects the staged VAULTA development changes only.

---

## [c87f2be] - 2026-12-31 12:03:12 IST

- **Progression**: `e74be47` --> `69a857f` --> `c87f2be`
- **Old Commit Hash**: `e74be47` (changelog commit: `69a857f`)
- **New Commit Hash**: `c87f2be`
- **Timestamp (IST)**: `2026-12-31 12:03:12 IST`
- **Commit Message**: `feat(journal): add Learning Journal, tag filters, and note editor sheet`

### Progression Summary
Implemented JournalScreen with search, tag filters, completion/pin toggles, and summary copy.
Added NoteFormSheet modal supporting create, edit, delete, pinning, completion, and category linking.

### Keylogger Report
Detected session log `2026-12-31__12-00-50.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `c87f2be` reflects the staged VAULTA development changes only.

---

## [e74be47] - 2026-12-31 12:03:11 IST

- **Progression**: `3be25e7` --> `5da836f` --> `e74be47`
- **Old Commit Hash**: `3be25e7` (changelog commit: `5da836f`)
- **New Commit Hash**: `e74be47`
- **Timestamp (IST)**: `2026-12-31 12:03:11 IST`
- **Commit Message**: `feat(eligibility): build interactive readiness checker against Vault`

### Progression Summary
Added EligibilityScreen matching user Vault documents against real application scenarios.
Displays matched/missing document chips, confirmation checkboxes, readiness score, and guide links.

### Keylogger Report
Detected session log `2026-12-31__12-00-50.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `e74be47` reflects the staged VAULTA development changes only.

---

## [3be25e7] - 2026-12-31 12:03:09 IST

- **Progression**: `5e6e2ab` --> `3e33e0c` --> `3be25e7`
- **Old Commit Hash**: `5e6e2ab` (changelog commit: `3e33e0c`)
- **New Commit Hash**: `3be25e7`
- **Timestamp (IST)**: `2026-12-31 12:03:09 IST`
- **Commit Message**: `feat(guides): add Topic Guides hub and Vault-linked detail playbooks`

### Progression Summary
Implemented GuidesScreen with search, bookmark filter, and Eligibility Checker shortcut.
Built GuideDetailScreen showing eligibility rules, live Vault matches, step checkboxes, pitfalls, and pro tips.

### Keylogger Report
Detected session log `2026-12-31__12-00-50.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `3be25e7` reflects the staged VAULTA development changes only.

---

## [5e6e2ab] - 2026-12-31 11:58:51 IST

- **Progression**: `5434ec5` --> `d1fc828` --> `5e6e2ab`
- **Old Commit Hash**: `5434ec5` (changelog commit: `d1fc828`)
- **New Commit Hash**: `5e6e2ab`
- **Timestamp (IST)**: `2026-12-31 11:58:51 IST`
- **Commit Message**: `feat(vault): add DocumentDetailScreen and DocumentFormSheet CRUD flows`

### Progression Summary
Implemented DocumentDetailScreen with metadata summary, status stepper chips, checklist, and delete confirmation.
Built DocumentFormSheet modal with validation, expiry date picker, location presets, and requirements editing.

### Keylogger Report
Detected session log `2026-12-31__11-25-37.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `5e6e2ab` reflects the staged VAULTA development changes only.

---

## [5434ec5] - 2026-12-31 11:58:49 IST

- **Progression**: `4d7f3b1` --> `cfe2f9a` --> `5434ec5`
- **Old Commit Hash**: `4d7f3b1` (changelog commit: `cfe2f9a`)
- **New Commit Hash**: `5434ec5`
- **Timestamp (IST)**: `2026-12-31 11:58:49 IST`
- **Commit Message**: `feat(vault): implement searchable, filterable, sortable Document Vault`

### Progression Summary
Built VaultScreen with live search, category chips, status count chips, and sort menu.
Connected DocumentCard quick status cycling and floating action button to add new records.

### Keylogger Report
Detected session log `2026-12-31__11-25-37.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `5434ec5` reflects the staged VAULTA development changes only.

---

## [4d7f3b1] - 2026-12-31 11:58:47 IST

- **Progression**: `3d789f4` --> `2d4e58d` --> `4d7f3b1`
- **Old Commit Hash**: `3d789f4` (changelog commit: `2d4e58d`)
- **New Commit Hash**: `4d7f3b1`
- **Timestamp (IST)**: `2026-12-31 11:58:47 IST`
- **Commit Message**: `feat(home): build VAULTA dashboard with readiness ring and alerts`

### Progression Summary
Implemented DashboardScreen featuring VaultaLogo header, hero readiness ring, and status KPI tiles.
Added quick actions, 90-day expiry warning banner, horizontal category readiness cards, and next steps.

### Keylogger Report
Detected session log `2026-12-31__11-25-37.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `4d7f3b1` reflects the staged VAULTA development changes only.

---

## [3d789f4] - 2026-12-31 11:58:45 IST

- **Progression**: `300076d` --> `0826cfb` --> `3d789f4`
- **Old Commit Hash**: `300076d` (changelog commit: `0826cfb`)
- **New Commit Hash**: `3d789f4`
- **Timestamp (IST)**: `2026-12-31 11:58:45 IST`
- **Commit Message**: `feat(nav): wire VaultaApp shell, transitions, and 5-tab navigation`

### Progression Summary
Replaced RainWaterApp with VaultaApp backed by VaultController and StorageService initialization.
Configured 5-tab NavigationBar (Home, Vault, Guides, Journal, Settings) and fade-slide route helper.
Removed obsolete RainWater template screen stubs.

### Keylogger Report
Detected session log `2026-12-31__11-25-37.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `3d789f4` reflects the staged VAULTA development changes only.

---

## [300076d] - 2026-12-31 11:58:43 IST

- **Progression**: `0caace5` --> `8d1cecd` --> `300076d`
- **Old Commit Hash**: `0caace5` (changelog commit: `8d1cecd`)
- **New Commit Hash**: `300076d`
- **Timestamp (IST)**: `2026-12-31 11:58:43 IST`
- **Commit Message**: `feat(ui): add readiness ring, document, guide, note cards, and filter bar`

### Progression Summary
Built ProgressRingCard hero banner with gradient readiness arc and primary VAULTA actions.
Added DocumentCard, GuideCard, NoteCard, and horizontal category VaultFilterBar components.

### Keylogger Report
Detected session log `2026-12-31__11-25-37.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `300076d` reflects the staged VAULTA development changes only.

---

## [0caace5] - 2026-12-31 11:58:40 IST

- **Progression**: `768703f` --> `46dd16f` --> `0caace5`
- **Old Commit Hash**: `768703f` (changelog commit: `46dd16f`)
- **New Commit Hash**: `0caace5`
- **Timestamp (IST)**: `2026-12-31 11:58:40 IST`
- **Commit Message**: `feat(ui): add VaultaLogo emblem and shared badge, tile, and empty widgets`

### Progression Summary
Built VaultaLogo with both raster asset support and a custom geometric CustomPainter shield emblem.
Added reusable StatusBadge, StatTile, and EmptyStateView components matching VAULTA's design tokens.

### Keylogger Report
Detected session log `2026-12-31__11-25-37.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `0caace5` reflects the staged VAULTA development changes only.

---

## [768703f] - 2026-12-31 11:56:56 IST

- **Progression**: `e58f653` --> `cfe64cc` --> `768703f`
- **Old Commit Hash**: `e58f653` (changelog commit: `cfe64cc`)
- **New Commit Hash**: `768703f`
- **Timestamp (IST)**: `2026-12-31 11:56:56 IST`
- **Commit Message**: `feat(state): implement VaultController for CRUD, search, and readiness`

### Progression Summary
Added VaultController managing documents, topic guides, eligibility scoring, journal notes, and theme mode.
Implemented live search, category/status filtering, sorting, step tracking, and readiness calculations.

### Keylogger Report
Detected session log `2026-12-31__11-25-37.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `768703f` reflects the staged VAULTA development changes only.

---

## [e58f653] - 2026-12-31 11:56:55 IST

- **Progression**: `9e4376a` --> `f2f71b6` --> `e58f653`
- **Old Commit Hash**: `9e4376a` (changelog commit: `f2f71b6`)
- **New Commit Hash**: `e58f653`
- **Timestamp (IST)**: `2026-12-31 11:56:55 IST`
- **Commit Message**: `feat(services): add offline StorageService and summary export formatter`

### Progression Summary
Implemented StorageService over SharedPreferences for documents, notes, guide progress, bookmarks, and preferences.
Added VaultExportService to generate plain-text readiness and journal reports for clipboard sharing.

### Keylogger Report
Detected session log `2026-12-31__11-25-37.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `e58f653` reflects the staged VAULTA development changes only.

---

## [9e4376a] - 2026-12-31 11:56:53 IST

- **Progression**: `28e50be` --> `d043746` --> `9e4376a`
- **Old Commit Hash**: `28e50be` (changelog commit: `d043746`)
- **New Commit Hash**: `9e4376a`
- **Timestamp (IST)**: `2026-12-31 11:56:53 IST`
- **Commit Message**: `feat(data): add curated offline documents, guides, and journal seed data`

### Progression Summary
Added 12 realistic document items across Identity, Travel, Education, Financial, Property, Healthcare, and Business.
Added 6 detailed topic guides, 4 eligibility scenarios, and 5 initial learning journal notes.

### Keylogger Report
Detected session log `2026-12-31__11-25-37.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `9e4376a` reflects the staged VAULTA development changes only.

---

## [28e50be] - 2026-12-31 11:56:51 IST

- **Progression**: `ed13932` --> `eb28c4d` --> `28e50be`
- **Old Commit Hash**: `ed13932` (changelog commit: `eb28c4d`)
- **New Commit Hash**: `28e50be`
- **Timestamp (IST)**: `2026-12-31 11:56:51 IST`
- **Commit Message**: `feat(models): add TopicGuide, JournalNote, and eligibility models`

### Progression Summary
Added TopicGuide with eligibility criteria, required docs, process steps, and pitfalls.
Added JournalNote and NoteTag with JSON persistence, pinning, and completion tracking.
Added EligibilityScenario and EligibilityResult models for live Vault readiness scoring.

### Keylogger Report
Detected session log `2026-12-31__11-25-37.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `28e50be` reflects the staged VAULTA development changes only.

---

## [ed13932] - 2026-12-31 11:56:48 IST

- **Progression**: `e9d1970` --> `1b6b977` --> `ed13932`
- **Old Commit Hash**: `e9d1970` (changelog commit: `1b6b977`)
- **New Commit Hash**: `ed13932`
- **Timestamp (IST)**: `2026-12-31 11:56:48 IST`
- **Commit Message**: `feat(models): add DocumentCategory, DocumentStatus, and DocumentItem`

### Progression Summary
Defined 8 document categories and 4 readiness statuses with icons, accents, and weights.
Implemented DocumentItem with JSON serialization, search matching, and expiry helpers.

### Keylogger Report
Detected session log `2026-12-31__11-25-37.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `ed13932` reflects the staged VAULTA development changes only.

---

## [e9d1970] - 2026-12-31 11:56:46 IST

- **Progression**: `d88210f` --> `67742b2` --> `e9d1970`
- **Old Commit Hash**: `d88210f` (changelog commit: `67742b2`)
- **New Commit Hash**: `e9d1970`
- **Timestamp (IST)**: `2026-12-31 11:56:46 IST`
- **Commit Message**: `feat(utils): add date formatting and form validation helpers`

### Progression Summary
Added DateFormatters for short dates, relative update times, and expiry countdown labels.
Added Validators for required fields, optional reference numbers, and journal notes.

### Keylogger Report
Detected session log `2026-12-31__11-25-37.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `e9d1970` reflects the staged VAULTA development changes only.

---

## [d88210f] - 2026-12-31 11:56:44 IST

- **Progression**: `3db9c68` --> `2501b7c` --> `d88210f`
- **Old Commit Hash**: `3db9c68` (changelog commit: `2501b7c`)
- **New Commit Hash**: `d88210f`
- **Timestamp (IST)**: `2026-12-31 11:56:44 IST`
- **Commit Message**: `feat(theme): add Material 3 VAULTA light and dark design system`

### Progression Summary
Added VaultColors ThemeExtension with navy, slate, teal, champagne-gold, and status tokens.
Built cohesive Material 3 light and dark themes covering cards, inputs, chips, and navigation.
Added AppConstants with SharedPreferences keys, storage location presets, and app metadata.

### Keylogger Report
Detected session log `2026-12-31__11-25-37.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `d88210f` reflects the staged VAULTA development changes only.

---

## [3db9c68] - 2026-12-31 11:56:42 IST

- **Progression**: `4027794` --> `bfd0dd5` --> `3db9c68`
- **Old Commit Hash**: `4027794` (changelog commit: `bfd0dd5`)
- **New Commit Hash**: `3db9c68`
- **Timestamp (IST)**: `2026-12-31 11:56:42 IST`
- **Commit Message**: `feat(brand): add VAULTA logo and generate Android adaptive icons`

### Progression Summary
Added the 1024x1024 geometric VAULTA vault-shield icon asset and 512x512 in-app logo.
Generated Android default and adaptive launcher icons with flutter_launcher_icons.
Updated web app icons and midnight-navy (#0B1220) Android launch splash drawables.

### Keylogger Report
Detected session log `2026-12-31__11-25-37.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `3db9c68` reflects the staged VAULTA development changes only.

---

## [4027794] - 2026-12-31 11:54:11 IST

- **Progression**: `5724bbc` --> `9b94ff4` --> `4027794`
- **Old Commit Hash**: `5724bbc` (changelog commit: `9b94ff4`)
- **New Commit Hash**: `4027794`
- **Timestamp (IST)**: `2026-12-31 11:54:11 IST`
- **Commit Message**: `chore(brand): rebrand project and Android package to VAULTA`

### Progression Summary
Renamed Dart package to vaulta and Android namespace/applicationId to com.vaulta.app.
Updated AndroidManifest, MainActivity package path, web title, and manifest colors for VAULTA.
Updated .gitignore to exclude live keylogger logs and large APK/AAB binaries.

### Keylogger Report
Detected session log `2026-12-31__11-25-37.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `4027794` reflects the staged VAULTA development changes only.

---

## [5724bbc] - 2026-12-31 11:53:27 IST

- **Progression**: `a95a8d8` --> `5724bbc`
- **Old Commit Hash**: `a95a8d8`
- **New Commit Hash**: `5724bbc`
- **Timestamp (IST)**: `2026-12-31 11:53:27 IST`
- **Commit Message**: `docs(plan): add VAULTA architecture and milestone plan`

### Progression Summary
Added IMPLEMENTATION_PLAN.md outlining VAULTA's offline-first document storage and guidance scope.
Defined the 5-tab Material 3 navigation, data models, theme tokens, and custom logo strategy.
Mapped 22 sequential commit-and-changelog checkpoints to reach 40+ genuine commits.

### Keylogger Report
Detected session log `2026-12-31__11-25-37.log` in setup/keylogger/Windows/logs/.
Log contents were intentionally not read for privacy and workflow compliance.
Commit `5724bbc` reflects the staged VAULTA development changes only.

---

## [a2b4a70] - 2026-12-10 23:51:22 IST

- **Progression**: `a46535e` --> `57bde24` --> `a2b4a70`
- **Old Commit Hash**: `a46535e`
- **New Commit Hash**: `a2b4a70`
- **Timestamp (IST)**: `2026-12-10 23:51:22 IST`
- **Commit Message**: `chore(template): single-copy agent layout and 5-step build prompt`

### Progression Summary
Removed the duplicate root .agents/, keylogger/ and .opencode/commands copies so setup/ is the single home for the agent.
Added a root opencode.json that registers the nested skill, loads setup/AGENTS.md and defines /commit from setup/COMMIT_COMMAND.md.
Renamed the app folder SRC/ to Source-Code/ and rewrote PROMPT.md as a five-step build plan with commit checkpoints, screenshots, APK and AAB output.
Deleted the 53.63 MB apk/app-release.apk artifact and repointed setup docs, SKILL.md and update_changelog.py to setup/ paths.

### Keylogger Report
setup/keylogger/Windows/logs/2026-12-10__22-20-26.log (6.8 KB) covers this session in VS Code on application-02.
It records the OpenCode chat asking which files matter, the request to stop duplicating the agent, and the SRC to Source-Code rename.
It also shows edits to PROMPT.md, README.md and COMMIT_COMMAND.md, plus typing /commit.
A newer log, 2026-12-10__23-00-00.log, is empty, and no root keylogger/ logs exist because that folder was removed.

---

## [a46535e] - 2026-12-10 22:34:40 IST

- **Progression**: `None (Initial Commit)` --> `a46535e`
- **Old Commit Hash**: `None (Initial Commit)`
- **New Commit Hash**: `a46535e`
- **Timestamp (IST)**: `2026-12-10 22:34:40 IST`
- **Commit Message**: `first commit on the opencode`

### Progression Summary
Added the commit-progression-changelog-builder skill and the /commit slash command.
Documented the mandatory two-commit changelog workflow in AGENTS.md and PROMPT.md.
Promoted the keylogger to keylogger/ with logs/.gitkeep tracked and binaries/logs ignored.
Captured the initial project template (docs, assets, APK) in the repository's first commit.

### Keylogger Report
keylogger/Windows/logs/ contains only .gitkeep; no promoted-keylogger .log exists for this session.
The active keylogger is klog_main.exe (pid 11636) running from setup/keylogger/Windows/, writing to setup logs.
Its newest log, 2026-12-10__22-20-26.log, records the VS Code edits and git add/commit typing behind this commit.
No root-path keylog matched this commit; start the promoted keylogger/Windows copy to populate that folder.

---
