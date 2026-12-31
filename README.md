# VAULTA

> **Tagline:** Modern Document Vault & Guidance Hub  
> **Platform:** Android & Web (Flutter, Material 3)  
> **Package ID:** `com.vaulta.app`  
> **Version:** `v1.0.0`  
> **Status:** Complete offline-first prototype

---

## Description

Accessing or understanding document storage often takes time when eligibility rules, required records, or verification processes are unclear. **VAULTA** brings relevant service information, document tracking, and learning notes together in one calm, premium workspace.

Users can organize personal documents across 8 categories (Identity, Education, Financial, Property, Healthcare, Travel, Legal, Business), track expiry dates and readiness statuses, follow topic-specific guidance playbooks linked live to their Vault, verify eligibility before applying, and record key insights or completed steps in an offline Learning Journal.

Everything runs **100% offline / on-device** with `shared_preferences` JSON persistence, Material 3 light and dark themes, and a custom geometric VAULTA logo.

---

## Outcome

- **Unified Preparation Hub:** Combines document organization, eligibility checklists, topic guides, and progress notes inside one structured app.
- **Practical Readiness Tracking:** Live readiness percentage ring, 90-day expiry alerts, and Vault-matched document verification inside guides and eligibility checks.
- **Premium Android Identity:** Custom `1024×1024` geometric folded-document shield logo (`assets/icon.png`), adaptive Android launcher icons, midnight-navy splash screen, and crisp vector `VaultaLogo` branding.
- **Verified Quality:** Clean `flutter analyze` check and automated unit + widget tests covering models, state controller, and 5-tab navigation.

---

## Technology Used

| Category | Technology |
| --- | --- |
| **Framework & Language** | Flutter 3.50.4, Dart 3.14.4 |
| **UI & Design** | Material 3 (`material_ui`), Light & Dark themes, `VaultColors` ThemeExtension |
| **State Management** | `ChangeNotifier` (`VaultController`) + `ListenableBuilder` |
| **Local Persistence** | `shared_preferences` (JSON, offline-first) |
| **Branding & Icons** | Custom `assets/icon.png` + `flutter_launcher_icons` + `CustomPainter` `VaultaLogo` |
| **Testing & Quality** | `flutter_test`, `flutter analyze` |
| **Version Control** | Git, GitHub (2-commit progression workflow with `CHANGELOG.md`) |

---

## Key Features

- **Home Dashboard:** Hero readiness ring, status KPI tiles (Verified / Ready / Missing), quick actions, 90-day expiry warning banner, horizontal category readiness strip, and recommended next steps.
- **Document Vault:** Full offline CRUD, live search, category & status filtering, sorting (Updated / Name / Expiry / Status), storage location presets, verification checklists, and one-tap status cycling.
- **Topic Guides:** 6 curated playbooks (Identity & KYC, Passport & Travel, Higher Education & Scholarships, Tax & Financial, Property & Rental, Healthcare & Emergency) with eligibility criteria, Vault-linked required docs, interactive step checklists, common pitfalls, pro tips, and bookmarking.
- **Eligibility & Readiness Checker:** Interactive scenario evaluator matching your stored documents and confirmed eligibility rules into a live readiness score.
- **Learning Journal:** Record insights, action items, reminders, and completed milestones with tags, pinning, completion toggles, search, and clipboard summary export.
- **Settings & Privacy:** System / Light / Dark theme picker, Offline Privacy Shield reminder toggle, Vault snapshot export, starter data reset, and About VAULTA branding card.

---

## App Icon

| VAULTA Icon (`1024×1024`) |
| :---: |
| ![VAULTA Logo](assets/icon.png) |

Generated adaptive Android launcher icons are configured in `Source-Code/pubspec.yaml` via `flutter_launcher_icons` and output to `Source-Code/android/app/src/main/res/`.

---

## Project Structure

```text
.
├── Source-Code/
│   ├── lib/
│   │   ├── core/          # AppConstants & curated SampleData
│   │   ├── models/        # DocumentItem, TopicGuide, JournalNote, Eligibility models
│   │   ├── providers/     # VaultController state management
│   │   ├── routes/        # Shared slide/fade transitions
│   │   ├── screens/       # 10 screens & modal editors
│   │   ├── services/      # StorageService & VaultExportService
│   │   ├── theme/         # AppTheme & VaultColors design tokens
│   │   ├── utils/         # DateFormatters & Validators
│   │   ├── widgets/       # VaultaLogo, ProgressRingCard, cards, badges
│   │   ├── app.dart       # VaultaApp root & 5-tab NavigationBar
│   │   └── main.dart      # App entrypoint
│   └── test/              # Unit and widget test suite
├── assets/
│   ├── icon.png           # Master 1024x1024 VAULTA logo
│   └── screenshots/
├── IMPLEMENTATION_PLAN.md # Architecture & milestone roadmap
├── CHANGELOG.md           # Two-commit progression history
└── README.md
```

---

## Getting Started

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run
```

To build a release Android APK:

```powershell
cd Source-Code
flutter build apk --release
```

---

## Changelog

Every checkpoint follows the repository's two-commit progression workflow (feature commit + `docs(changelog): record progression for <hash>`). See [CHANGELOG.md](CHANGELOG.md) for the complete history.
