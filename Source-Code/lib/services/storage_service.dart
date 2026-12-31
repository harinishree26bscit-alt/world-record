import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../models/activity_record.dart';
import '../models/document_item.dart';
import '../models/journal_note.dart';
import '../models/user_profile.dart';

/// Offline-first local persistence wrapper built on SharedPreferences.
class StorageService {
  StorageService(this._prefs);

  final SharedPreferences _prefs;

  static Future<StorageService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return StorageService(prefs);
  }

  bool get isSeeded => _prefs.getBool(AppConstants.keySeeded) ?? false;

  Future<void> markSeeded() async {
    await _prefs.setBool(AppConstants.keySeeded, true);
  }

  List<DocumentItem> loadDocuments() {
    final raw = _prefs.getString(AppConstants.keyDocuments);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => DocumentItem.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveDocuments(List<DocumentItem> items) async {
    final encoded = jsonEncode(items.map((e) => e.toJson()).toList());
    await _prefs.setString(AppConstants.keyDocuments, encoded);
  }

  List<JournalNote> loadNotes() {
    final raw = _prefs.getString(AppConstants.keyJournalNotes);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => JournalNote.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveNotes(List<JournalNote> notes) async {
    final encoded = jsonEncode(notes.map((e) => e.toJson()).toList());
    await _prefs.setString(AppConstants.keyJournalNotes, encoded);
  }

  List<ActivityRecord> loadActivityHistory() {
    final raw = _prefs.getString(AppConstants.keyActivityHistory);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => ActivityRecord.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveActivityHistory(List<ActivityRecord> records) async {
    final encoded = jsonEncode(records.map((e) => e.toJson()).toList());
    await _prefs.setString(AppConstants.keyActivityHistory, encoded);
  }

  Map<String, Set<int>> loadGuideProgress() {
    final raw = _prefs.getString(AppConstants.keyGuideProgress);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (k, v) => MapEntry(k, (v as List<dynamic>).map((e) => e as int).toSet()),
    );
  }

  Future<void> saveGuideProgress(Map<String, Set<int>> progress) async {
    final map = progress.map((k, v) => MapEntry(k, v.toList()..sort()));
    await _prefs.setString(AppConstants.keyGuideProgress, jsonEncode(map));
  }

  Set<String> loadBookmarkedGuides() {
    return (_prefs.getStringList(AppConstants.keyBookmarkedGuides) ?? const []).toSet();
  }

  Future<void> saveBookmarkedGuides(Set<String> ids) async {
    await _prefs.setStringList(AppConstants.keyBookmarkedGuides, ids.toList());
  }

  Map<String, Set<String>> loadServiceChecklists() {
    final raw = _prefs.getString(AppConstants.keyServiceChecklists);
    if (raw == null || raw.isEmpty) return {};
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    return decoded.map(
      (k, v) => MapEntry(k, (v as List<dynamic>).map((e) => e.toString()).toSet()),
    );
  }

  Future<void> saveServiceChecklists(Map<String, Set<String>> checklists) async {
    final map = checklists.map((k, v) => MapEntry(k, v.toList()..sort()));
    await _prefs.setString(AppConstants.keyServiceChecklists, jsonEncode(map));
  }

  ThemeMode loadThemeMode() {
    final raw = _prefs.getString(AppConstants.keyThemeMode) ?? 'system';
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs.setString(AppConstants.keyThemeMode, value);
  }

  bool loadPrivacyShield() => _prefs.getBool(AppConstants.keyPrivacyShield) ?? true;

  Future<void> savePrivacyShield(bool enabled) async {
    await _prefs.setBool(AppConstants.keyPrivacyShield, enabled);
  }

  bool loadOnboardingSeen() => _prefs.getBool(AppConstants.keyOnboardingSeen) ?? false;

  Future<void> saveOnboardingSeen(bool seen) async {
    await _prefs.setBool(AppConstants.keyOnboardingSeen, seen);
  }

  UserProfile? loadUserProfile() {
    final raw = _prefs.getString(AppConstants.keyUserProfile);
    if (raw == null || raw.isEmpty) return null;
    try {
      return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    await _prefs.setString(
      AppConstants.keyUserProfile,
      jsonEncode(profile.toJson()),
    );
  }

  Future<void> clearUserProfile() async {
    await _prefs.remove(AppConstants.keyUserProfile);
  }

  bool loadSessionActive() => _prefs.getBool(AppConstants.keySessionActive) ?? false;

  Future<void> saveSessionActive(bool active) async {
    await _prefs.setBool(AppConstants.keySessionActive, active);
  }

  Future<void> clearAll() async {
    await _prefs.remove(AppConstants.keyDocuments);
    await _prefs.remove(AppConstants.keyJournalNotes);
    await _prefs.remove(AppConstants.keyActivityHistory);
    await _prefs.remove(AppConstants.keyGuideProgress);
    await _prefs.remove(AppConstants.keyBookmarkedGuides);
    await _prefs.remove(AppConstants.keyServiceChecklists);
    await _prefs.remove(AppConstants.keySeeded);
  }
}
