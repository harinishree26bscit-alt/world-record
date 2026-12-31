/// Global constants and storage keys for VAULTA.
abstract final class AppConstants {
  static const String appName = 'VAULTA';
  static const String appTagline = 'Modern Document Vault & Guidance Hub';
  static const String appVersion = '1.0.0';
  static const String packageId = 'com.vaulta.app';

  // Local SharedPreferences keys
  static const String keyDocuments = 'vaulta_documents_v1';
  static const String keyGuideProgress = 'vaulta_guide_progress_v1';
  static const String keyBookmarkedGuides = 'vaulta_bookmarked_guides_v1';
  static const String keyServiceChecklists = 'vaulta_service_checklists_v1';
  static const String keyJournalNotes = 'vaulta_journal_notes_v1';
  static const String keyActivityHistory = 'vaulta_activity_history_v1';
  static const String keyReminders = 'vaulta_reminders_v1';
  static const String keyReadAlertIds = 'vaulta_read_alerts_v1';
  static const String keyThemeMode = 'vaulta_theme_mode_v1';
  static const String keyPrivacyShield = 'vaulta_privacy_shield_v1';
  static const String keyOnboardingSeen = 'vaulta_onboarding_seen_v1';
  static const String keyUserProfile = 'vaulta_user_profile_v1';
  static const String keySessionActive = 'vaulta_session_active_v1';
  static const String keyDefaultFolder = 'vaulta_default_folder_v1';
  static const String keyDefaultCategory = 'vaulta_default_category_v1';
  static const String keyExpiryWarningDays = 'vaulta_expiry_warning_days_v1';
  static const String keySyncEnvelope = 'vaulta_sync_envelope_v1';
  static const String keySyncProvider = 'vaulta_sync_provider_v1';
  static const String keyAutoSync = 'vaulta_auto_sync_v1';
  static const String keyVaultPinSalt = 'vaulta_pin_salt_v1';
  static const String keyVaultPinHash = 'vaulta_pin_hash_v1';
  static const String keySeeded = 'vaulta_seeded_v1';

  // Common storage location presets
  static const List<String> storageLocations = [
    'Physical Fireproof Folder',
    'Home Safe',
    'Encrypted Cloud Drive',
    'DigiLocker / Govt Portal',
    'Encrypted USB Backup',
    'Office HR Locker',
    'Bank Safe Deposit',
  ];

  static const List<String> defaultFolders = [
    'General',
    'KYC Pack',
    'Travel & Visa',
    'Education',
    'Tax & Finance',
    'Medical & Safety',
  ];

  static const int expiryWarningDays = 90;
}
