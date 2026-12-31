import 'package:material_ui/material_ui.dart';

import '../core/sample_data.dart';
import '../models/document_category.dart';
import '../models/document_item.dart';
import '../models/eligibility_profile.dart';
import '../models/journal_note.dart';
import '../models/topic_guide.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../services/vault_export_service.dart';

enum VaultSortOption { updated, name, expiry, status }

/// Central ChangeNotifier controller managing documents, guides, notes, and settings.
class VaultController extends ChangeNotifier {
  VaultController({this._storage});

  final StorageService? _storage;

  List<DocumentItem> _documents = [];
  List<JournalNote> _notes = [];
  Map<String, Set<int>> _guideProgress = {};
  Set<String> _bookmarkedGuides = {};
  ThemeMode _themeMode = ThemeMode.system;
  bool _privacyShieldEnabled = true;
  bool _hasSeenOnboarding = false;
  UserProfile? _userProfile;
  bool _isLoggedIn = false;
  bool _isInitialized = false;

  // Vault filter state
  String _vaultQuery = '';
  DocumentCategory? _selectedCategory;
  DocumentStatus? _selectedStatus;
  VaultSortOption _sortOption = VaultSortOption.updated;

  // Guides filter state
  String _guideQuery = '';
  bool _bookmarkedOnly = false;

  // Journal filter state
  String _noteQuery = '';
  NoteTag? _selectedNoteTag;

  // Eligibility answers (scenarioId -> set of confirmed question indexes)
  final Map<String, Set<int>> _eligibilityAnswers = {};

  bool get isInitialized => _isInitialized;
  List<DocumentItem> get documents => List.unmodifiable(_documents);
  List<JournalNote> get notes => List.unmodifiable(_notes);
  List<TopicGuide> get guides => SampleData.guides;
  List<EligibilityScenario> get eligibilityScenarios => SampleData.eligibilityScenarios;
  ThemeMode get themeMode => _themeMode;
  bool get privacyShieldEnabled => _privacyShieldEnabled;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  UserProfile? get userProfile => _userProfile;
  bool get isRegistered => _userProfile != null;
  bool get isLoggedIn => _isLoggedIn;

  String get vaultQuery => _vaultQuery;
  DocumentCategory? get selectedCategory => _selectedCategory;
  DocumentStatus? get selectedStatus => _selectedStatus;
  VaultSortOption get sortOption => _sortOption;

  String get guideQuery => _guideQuery;
  bool get bookmarkedOnly => _bookmarkedOnly;

  String get noteQuery => _noteQuery;
  NoteTag? get selectedNoteTag => _selectedNoteTag;

  Future<void> initialize() async {
    if (_storage == null) {
      _seedInMemory();
      _isInitialized = true;
      notifyListeners();
      return;
    }

    _themeMode = _storage.loadThemeMode();
    _privacyShieldEnabled = _storage.loadPrivacyShield();
    _hasSeenOnboarding = _storage.loadOnboardingSeen();
    _userProfile = _storage.loadUserProfile();
    _isLoggedIn = _userProfile != null && _storage.loadSessionActive();
    _bookmarkedGuides = _storage.loadBookmarkedGuides();
    _guideProgress = _storage.loadGuideProgress();

    if (!_storage.isSeeded) {
      _seedInMemory();
      await _persistAll();
      await _storage.markSeeded();
    } else {
      _documents = _storage.loadDocuments();
      _notes = _storage.loadNotes();
    }

    _isInitialized = true;
    notifyListeners();
  }

  void _seedInMemory() {
    _documents = SampleData.initialDocuments();
    _notes = SampleData.initialNotes();
    _bookmarkedGuides = {'guide-identity-kyc', 'guide-passport-travel'};
    _guideProgress = {
      'guide-identity-kyc': {0, 1, 2},
      'guide-passport-travel': {0},
    };
  }

  Future<void> _persistAll() async {
    if (_storage == null) return;
    await _storage.saveDocuments(_documents);
    await _storage.saveNotes(_notes);
    await _storage.saveGuideProgress(_guideProgress);
    await _storage.saveBookmarkedGuides(_bookmarkedGuides);
  }

  Future<void> resetToSampleData() async {
    if (_storage != null) {
      await _storage.clearAll();
      _seedInMemory();
      await _persistAll();
      await _storage.markSeeded();
    } else {
      _seedInMemory();
    }
    _vaultQuery = '';
    _selectedCategory = null;
    _selectedStatus = null;
    _guideQuery = '';
    _bookmarkedOnly = false;
    _noteQuery = '';
    _selectedNoteTag = null;
    _eligibilityAnswers.clear();
    notifyListeners();
  }

  // --- Computed metrics ---

  double get overallReadiness {
    if (_documents.isEmpty) return 0.0;
    final total = _documents.fold<double>(0, (sum, d) => sum + d.status.weight);
    return (total / _documents.length).clamp(0.0, 1.0);
  }

  int countByStatus(DocumentStatus status) =>
      _documents.where((d) => d.status == status).length;

  int countByCategory(DocumentCategory category) =>
      _documents.where((d) => d.category == category).length;

  double categoryReadiness(DocumentCategory category) {
    final items = _documents.where((d) => d.category == category).toList();
    if (items.isEmpty) return 0.0;
    final total = items.fold<double>(0, (sum, d) => sum + d.status.weight);
    return (total / items.length).clamp(0.0, 1.0);
  }

  List<DocumentItem> get expiringSoonDocuments {
    final list = _documents
        .where((d) => d.isExpired() || d.isExpiringSoon())
        .toList();
    list.sort((a, b) => a.expiryDate!.compareTo(b.expiryDate!));
    return list;
  }

  List<DocumentItem> get actionNeededDocuments {
    return _documents
        .where((d) => d.status == DocumentStatus.missing || d.status == DocumentStatus.drafting)
        .take(4)
        .toList();
  }

  List<DocumentItem> get filteredDocuments {
    final list = _documents.where((doc) {
      if (_selectedCategory != null && doc.category != _selectedCategory) return false;
      if (_selectedStatus != null && doc.status != _selectedStatus) return false;
      return doc.matchesQuery(_vaultQuery);
    }).toList();

    switch (_sortOption) {
      case VaultSortOption.updated:
        list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      case VaultSortOption.name:
        list.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
      case VaultSortOption.expiry:
        list.sort((a, b) {
          if (a.expiryDate == null && b.expiryDate == null) return 0;
          if (a.expiryDate == null) return 1;
          if (b.expiryDate == null) return -1;
          return a.expiryDate!.compareTo(b.expiryDate!);
        });
      case VaultSortOption.status:
        list.sort((a, b) => a.status.index.compareTo(b.status.index));
    }
    return list;
  }

  List<TopicGuide> get filteredGuides {
    return guides.where((g) {
      if (_bookmarkedOnly && !_bookmarkedGuides.contains(g.id)) return false;
      return g.matchesQuery(_guideQuery);
    }).toList();
  }

  List<JournalNote> get filteredNotes {
    final list = _notes.where((n) {
      if (_selectedNoteTag != null && n.tag != _selectedNoteTag) return false;
      return n.matchesQuery(_noteQuery);
    }).toList();

    list.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return list;
  }

  int get completedGuideStepsCount =>
      _guideProgress.values.fold<int>(0, (sum, set) => sum + set.length);

  int get totalGuideStepsCount =>
      guides.fold<int>(0, (sum, g) => sum + g.steps.length);

  int get completedNotesCount => _notes.where((n) => n.isCompleted).length;

  // --- Vault actions ---

  void setVaultQuery(String value) {
    _vaultQuery = value;
    notifyListeners();
  }

  void setSelectedCategory(DocumentCategory? category) {
    _selectedCategory = _selectedCategory == category ? null : category;
    notifyListeners();
  }

  void setSelectedStatus(DocumentStatus? status) {
    _selectedStatus = _selectedStatus == status ? null : status;
    notifyListeners();
  }

  void setSortOption(VaultSortOption option) {
    _sortOption = option;
    notifyListeners();
  }

  void clearVaultFilters() {
    _vaultQuery = '';
    _selectedCategory = null;
    _selectedStatus = null;
    notifyListeners();
  }

  DocumentItem? findDocumentById(String id) {
    for (final doc in _documents) {
      if (doc.id == id) return doc;
    }
    return null;
  }

  bool hasReadyDocumentNamed(String title) {
    final target = title.trim().toLowerCase();
    return _documents.any(
      (d) =>
          d.title.trim().toLowerCase() == target &&
          (d.status == DocumentStatus.ready || d.status == DocumentStatus.verified),
    );
  }

  Future<void> addDocument(DocumentItem item) async {
    _documents = [item, ..._documents];
    notifyListeners();
    await _storage?.saveDocuments(_documents);
  }

  Future<void> updateDocument(DocumentItem updated) async {
    _documents = [
      for (final d in _documents) d.id == updated.id ? updated : d,
    ];
    notifyListeners();
    await _storage?.saveDocuments(_documents);
  }

  Future<void> cycleDocumentStatus(String id) async {
    final doc = findDocumentById(id);
    if (doc == null) return;
    await updateDocument(
      doc.copyWith(status: doc.status.next, updatedAt: DateTime.now()),
    );
  }

  Future<void> setDocumentStatus(String id, DocumentStatus status) async {
    final doc = findDocumentById(id);
    if (doc == null) return;
    await updateDocument(doc.copyWith(status: status, updatedAt: DateTime.now()));
  }

  Future<void> deleteDocument(String id) async {
    _documents = _documents.where((d) => d.id != id).toList();
    notifyListeners();
    await _storage?.saveDocuments(_documents);
  }

  // --- Guide actions ---

  void setGuideQuery(String value) {
    _guideQuery = value;
    notifyListeners();
  }

  void toggleBookmarkedOnly() {
    _bookmarkedOnly = !_bookmarkedOnly;
    notifyListeners();
  }

  bool isGuideBookmarked(String guideId) => _bookmarkedGuides.contains(guideId);

  Future<void> toggleGuideBookmark(String guideId) async {
    if (_bookmarkedGuides.contains(guideId)) {
      _bookmarkedGuides.remove(guideId);
    } else {
      _bookmarkedGuides.add(guideId);
    }
    notifyListeners();
    await _storage?.saveBookmarkedGuides(_bookmarkedGuides);
  }

  Set<int> completedStepsFor(String guideId) =>
      Set.unmodifiable(_guideProgress[guideId] ?? const <int>{});

  double guideProgressRatio(TopicGuide guide) {
    if (guide.steps.isEmpty) return 0.0;
    final done = (_guideProgress[guide.id]?.length ?? 0).clamp(0, guide.steps.length);
    return done / guide.steps.length;
  }

  Future<void> toggleGuideStep(String guideId, int stepIndex) async {
    final set = {...?_guideProgress[guideId]};
    if (!set.add(stepIndex)) {
      set.remove(stepIndex);
    }
    _guideProgress[guideId] = set;
    notifyListeners();
    await _storage?.saveGuideProgress(_guideProgress);
  }

  // --- Eligibility checker ---

  bool isQuestionConfirmed(String scenarioId, int index) =>
      _eligibilityAnswers[scenarioId]?.contains(index) ?? false;

  void toggleEligibilityQuestion(String scenarioId, int index) {
    final set = {...?_eligibilityAnswers[scenarioId]};
    if (!set.add(index)) {
      set.remove(index);
    }
    _eligibilityAnswers[scenarioId] = set;
    notifyListeners();
  }

  EligibilityResult evaluateScenario(EligibilityScenario scenario) {
    final matched = <String>[];
    final missing = <String>[];
    for (final req in scenario.requiredDocKeywords) {
      if (hasReadyDocumentNamed(req)) {
        matched.add(req);
      } else {
        missing.add(req);
      }
    }
    final confirmed = _eligibilityAnswers[scenario.id]?.length ?? 0;
    final totalParts = scenario.requiredDocKeywords.length + scenario.qualifyingQuestions.length;
    final doneParts = matched.length + confirmed;
    final ratio = totalParts == 0 ? 0.0 : (doneParts / totalParts).clamp(0.0, 1.0);
    return EligibilityResult(
      scenario: scenario,
      matchedDocuments: matched,
      missingDocuments: missing,
      readinessRatio: ratio,
      questionsConfirmed: confirmed,
      totalQuestions: scenario.qualifyingQuestions.length,
    );
  }

  // --- Journal actions ---

  void setNoteQuery(String value) {
    _noteQuery = value;
    notifyListeners();
  }

  void setSelectedNoteTag(NoteTag? tag) {
    _selectedNoteTag = _selectedNoteTag == tag ? null : tag;
    notifyListeners();
  }

  Future<void> addNote(JournalNote note) async {
    _notes = [note, ..._notes];
    notifyListeners();
    await _storage?.saveNotes(_notes);
  }

  Future<void> updateNote(JournalNote updated) async {
    _notes = [
      for (final n in _notes) n.id == updated.id ? updated : n,
    ];
    notifyListeners();
    await _storage?.saveNotes(_notes);
  }

  Future<void> toggleNoteCompleted(String id) async {
    final note = _notes.firstWhere((n) => n.id == id);
    await updateNote(
      note.copyWith(isCompleted: !note.isCompleted, updatedAt: DateTime.now()),
    );
  }

  Future<void> toggleNotePinned(String id) async {
    final note = _notes.firstWhere((n) => n.id == id);
    await updateNote(
      note.copyWith(isPinned: !note.isPinned, updatedAt: DateTime.now()),
    );
  }

  Future<void> deleteNote(String id) async {
    _notes = _notes.where((n) => n.id != id).toList();
    notifyListeners();
    await _storage?.saveNotes(_notes);
  }

  // --- Settings actions ---

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _storage?.saveThemeMode(mode);
  }

  Future<void> setPrivacyShield(bool enabled) async {
    _privacyShieldEnabled = enabled;
    notifyListeners();
    await _storage?.savePrivacyShield(enabled);
  }

  Future<void> completeOnboarding() async {
    _hasSeenOnboarding = true;
    notifyListeners();
    await _storage?.saveOnboardingSeen(true);
  }

  Future<void> resetOnboarding() async {
    _hasSeenOnboarding = false;
    notifyListeners();
    await _storage?.saveOnboardingSeen(false);
  }

  Future<UserProfile> registerAccount({
    required String fullName,
    required String email,
    required String password,
  }) async {
    final profile = AuthService.createProfile(
      fullName: fullName,
      email: email,
      password: password,
    );
    _userProfile = profile;
    _isLoggedIn = true;
    notifyListeners();
    await _storage?.saveUserProfile(profile);
    await _storage?.saveSessionActive(true);
    return profile;
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    final profile = _userProfile;
    if (profile == null) return false;
    final emailMatch = profile.email.toLowerCase() == email.trim().toLowerCase();
    final passMatch = AuthService.verifyPassword(profile, password);
    if (!emailMatch || !passMatch) return false;
    _isLoggedIn = true;
    notifyListeners();
    await _storage?.saveSessionActive(true);
    return true;
  }

  Future<void> logout() async {
    _isLoggedIn = false;
    notifyListeners();
    await _storage?.saveSessionActive(false);
  }

  Future<bool> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final profile = _userProfile;
    if (profile == null) return false;
    if (profile.email.toLowerCase() != email.trim().toLowerCase()) return false;
    final updated = AuthService.resetPassword(profile, newPassword);
    _userProfile = updated;
    notifyListeners();
    await _storage?.saveUserProfile(updated);
    return true;
  }

  Future<void> removeAccount() async {
    _userProfile = null;
    _isLoggedIn = false;
    notifyListeners();
    await _storage?.clearUserProfile();
    await _storage?.saveSessionActive(false);
  }

  String generateExportReport() {
    return VaultExportService.buildVaultSummary(
      documents: _documents,
      notes: _notes,
      readiness: overallReadiness,
    );
  }
}
