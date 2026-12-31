import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../core/sample_data.dart';
import '../models/activity_record.dart';
import '../models/attached_file.dart';
import '../models/document_category.dart';
import '../models/document_item.dart';
import '../models/eligibility_profile.dart';
import '../models/journal_note.dart';
import '../models/reminder_item.dart';
import '../models/service_info.dart';
import '../models/sync_snapshot.dart';
import '../models/topic_guide.dart';
import '../models/user_profile.dart';
import '../services/auth_service.dart';
import '../services/cloud_sync_service.dart';
import '../services/file_vault_service.dart';
import '../services/storage_service.dart';
import '../services/vault_export_service.dart';
import '../utils/date_formatters.dart';

enum VaultSortOption { updated, name, expiry, status }

/// Central ChangeNotifier controller managing documents, guides, notes, and settings.
class VaultController extends ChangeNotifier {
  VaultController({this._storage});

  final StorageService? _storage;

  List<DocumentItem> _documents = [];
  List<JournalNote> _notes = [];
  List<ActivityRecord> _activityHistory = [];
  List<ReminderItem> _reminders = [];
  Set<String> _readAlertIds = {};
  Map<String, Set<int>> _guideProgress = {};
  Set<String> _bookmarkedGuides = {};
  Map<String, Set<String>> _serviceChecklists = {};
  ThemeMode _themeMode = ThemeMode.system;
  bool _privacyShieldEnabled = true;
  bool _hasSeenOnboarding = false;
  UserProfile? _userProfile;
  bool _isLoggedIn = false;
  String _defaultFolder = 'General';
  DocumentCategory _defaultCategory = DocumentCategory.personal;
  int _expiryWarningDays = AppConstants.expiryWarningDays;
  CloudProviderOption _syncProvider = CloudProviderOption.encryptedBundle;
  bool _autoSyncEnabled = false;
  SyncEnvelope? _lastSyncEnvelope;
  String? _vaultPinSalt;
  String? _vaultPinHash;
  final Set<String> _unlockedDocumentIds = {};
  bool _isInitialized = false;

  // Vault filter state
  String _vaultQuery = '';
  DocumentCategory? _selectedCategory;
  DocumentStatus? _selectedStatus;
  String? _selectedFolder;
  VaultSortOption _sortOption = VaultSortOption.updated;

  // Guides filter state
  String _guideQuery = '';
  bool _bookmarkedOnly = false;
  DocumentCategory? _selectedGuideCategory;

  // Journal filter state
  String _noteQuery = '';
  NoteTag? _selectedNoteTag;
  bool _pinnedNotesOnly = false;

  // Eligibility answers (scenarioId -> set of confirmed question indexes)
  final Map<String, Set<int>> _eligibilityAnswers = {};

  bool get isInitialized => _isInitialized;
  List<DocumentItem> get documents => List.unmodifiable(_documents);
  List<JournalNote> get notes => List.unmodifiable(_notes);
  List<ActivityRecord> get activityHistory => List.unmodifiable(_activityHistory);
  List<ReminderItem> get reminders {
    final sorted = [..._reminders];
    sorted.sort((a, b) {
      if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
      return a.dueDate.compareTo(b.dueDate);
    });
    return List.unmodifiable(sorted);
  }

  List<SmartAlert> get smartAlerts {
    final alerts = <SmartAlert>[];
    for (final doc in expiringSoonDocuments) {
      final expired = doc.isExpired();
      final id = 'alert-exp-${doc.id}';
      alerts.add(
        SmartAlert(
          id: id,
          title: expired ? 'Document expired: ${doc.title}' : 'Renewal due: ${doc.title}',
          message:
              '${DateFormatters.expiryLabel(doc.expiryDate!)} · Stored in ${doc.storageLocation}',
          badge: expired ? 'Expired' : 'Expiring',
          icon: Icons.schedule_rounded,
          color: expired ? const Color(0xFFDC2626) : const Color(0xFFD97706),
          isRead: _readAlertIds.contains(id),
          targetType: 'document',
          targetId: doc.id,
        ),
      );
    }
    for (final doc in _documents.where((d) => d.status == DocumentStatus.missing)) {
      final id = 'alert-miss-${doc.id}';
      alerts.add(
        SmartAlert(
          id: id,
          title: 'Missing document: ${doc.title}',
          message: '${doc.category.label} · Upload or update status in your Vault.',
          badge: 'Missing',
          icon: Icons.error_outline_rounded,
          color: const Color(0xFFDC2626),
          isRead: _readAlertIds.contains(id),
          targetType: 'document',
          targetId: doc.id,
        ),
      );
    }
    for (final note in _notes.where(
      (n) => !n.isCompleted && (n.tag == NoteTag.reminder || n.tag == NoteTag.todo),
    )) {
      final id = 'alert-note-${note.id}';
      alerts.add(
        SmartAlert(
          id: id,
          title: note.title,
          message: note.body,
          badge: note.tag.label,
          icon: note.tag.icon,
          color: note.tag.color,
          isRead: _readAlertIds.contains(id),
          targetType: 'note',
          targetId: note.id,
        ),
      );
    }
    if (_autoSyncEnabled && _lastSyncEnvelope == null) {
      const id = 'alert-sync-needed';
      alerts.add(
        SmartAlert(
          id: id,
          title: 'Create your first encrypted backup',
          message: 'Auto-Sync reminder is enabled. Save an HMAC-verified snapshot.',
          badge: 'Security',
          icon: Icons.cloud_upload_outlined,
          color: const Color(0xFF0D9488),
          isRead: _readAlertIds.contains(id),
          targetType: 'sync',
        ),
      );
    }
    return alerts;
  }

  int get unreadNotificationsCount =>
      smartAlerts.where((a) => !a.isRead).length +
      _reminders.where((r) => !r.isCompleted && r.isOverdue).length;

  int get pendingRemindersCount => _reminders.where((r) => !r.isCompleted).length;
  int get completedTaskActivitiesCount =>
      _activityHistory.where((a) => a.type.isCompletedTask).length;
  int get accessedDocumentActivitiesCount =>
      _activityHistory.where((a) => a.type == ActivityType.documentAccessed).length;
  List<TopicGuide> get guides => SampleData.guides;
  List<EligibilityScenario> get eligibilityScenarios => SampleData.eligibilityScenarios;
  ThemeMode get themeMode => _themeMode;
  bool get privacyShieldEnabled => _privacyShieldEnabled;
  bool get hasSeenOnboarding => _hasSeenOnboarding;
  UserProfile? get userProfile => _userProfile;
  bool get isRegistered => _userProfile != null;
  bool get isLoggedIn => _isLoggedIn;
  String get defaultFolder => _defaultFolder;
  DocumentCategory get defaultCategory => _defaultCategory;
  int get expiryWarningDays => _expiryWarningDays;
  CloudProviderOption get syncProvider => _syncProvider;
  bool get autoSyncEnabled => _autoSyncEnabled;
  SyncEnvelope? get lastSyncEnvelope => _lastSyncEnvelope;
  bool get hasVaultPin =>
      _vaultPinSalt != null &&
      _vaultPinHash != null &&
      _vaultPinSalt!.isNotEmpty &&
      _vaultPinHash!.isNotEmpty;
  int get protectedDocumentsCount =>
      _documents.where((d) => d.isProtected).length;
  int get unlockedProtectedCount => _documents
      .where((d) => d.isProtected && _unlockedDocumentIds.contains(d.id))
      .length;

  String get vaultQuery => _vaultQuery;
  DocumentCategory? get selectedCategory => _selectedCategory;
  DocumentStatus? get selectedStatus => _selectedStatus;
  String? get selectedFolder => _selectedFolder;
  VaultSortOption get sortOption => _sortOption;

  List<String> get availableFolders {
    final set = <String>{
      ...AppConstants.defaultFolders,
      for (final d in _documents)
        if (d.folder.trim().isNotEmpty) d.folder.trim(),
    };
    return set.toList();
  }

  int get totalAttachedFilesCount =>
      _documents.fold<int>(0, (sum, d) => sum + d.attachedFiles.length);

  String get guideQuery => _guideQuery;
  bool get bookmarkedOnly => _bookmarkedOnly;
  DocumentCategory? get selectedGuideCategory => _selectedGuideCategory;

  List<DocumentCategory> get availableGuideCategories {
    final seen = <DocumentCategory>{};
    return [
      for (final g in guides)
        if (seen.add(g.category)) g.category,
    ];
  }

  String get noteQuery => _noteQuery;
  NoteTag? get selectedNoteTag => _selectedNoteTag;
  bool get pinnedNotesOnly => _pinnedNotesOnly;
  int get pinnedNotesCount => _notes.where((n) => n.isPinned).length;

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
    _defaultFolder = _storage.loadDefaultFolder();
    _defaultCategory = _storage.loadDefaultCategory();
    _expiryWarningDays = _storage.loadExpiryWarningDays();
    _syncProvider = _storage.loadSyncProvider();
    _autoSyncEnabled = _storage.loadAutoSync();
    _lastSyncEnvelope = _storage.loadSyncEnvelope();
    final pinCreds = _storage.loadVaultPinCredentials();
    if (pinCreds != null) {
      _vaultPinSalt = pinCreds.$1;
      _vaultPinHash = pinCreds.$2;
    }
    _bookmarkedGuides = _storage.loadBookmarkedGuides();
    _guideProgress = _storage.loadGuideProgress();
    _serviceChecklists = _storage.loadServiceChecklists();

    if (!_storage.isSeeded) {
      _seedInMemory();
      await _persistAll();
      await _storage.markSeeded();
    } else {
      _documents = _storage.loadDocuments();
      _notes = _storage.loadNotes();
      _activityHistory = _storage.loadActivityHistory();
      _reminders = _storage.loadReminders();
      _readAlertIds = _storage.loadReadAlertIds();
    }

    _isInitialized = true;
    notifyListeners();
  }

  void _seedInMemory() {
    _documents = SampleData.initialDocuments();
    _notes = SampleData.initialNotes();
    _activityHistory = SampleData.initialActivities();
    _reminders = SampleData.initialReminders();
    _readAlertIds = {};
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
    await _storage.saveActivityHistory(_activityHistory);
    await _storage.saveReminders(_reminders);
    await _storage.saveReadAlertIds(_readAlertIds);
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
    _selectedFolder = null;
    _guideQuery = '';
    _bookmarkedOnly = false;
    _selectedGuideCategory = null;
    _noteQuery = '';
    _selectedNoteTag = null;
    _pinnedNotesOnly = false;
    _eligibilityAnswers.clear();
    _serviceChecklists.clear();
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
        .where((d) => d.isExpired() || d.isExpiringSoon(null, _expiryWarningDays))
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
      if (_selectedFolder != null && doc.folder != _selectedFolder) return false;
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
      if (_selectedGuideCategory != null && g.category != _selectedGuideCategory) {
        return false;
      }
      return g.matchesQuery(_guideQuery);
    }).toList();
  }

  List<JournalNote> get filteredNotes {
    final list = _notes.where((n) {
      if (_pinnedNotesOnly && !n.isPinned) return false;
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

  void setSelectedFolder(String? folder) {
    _selectedFolder = _selectedFolder == folder ? null : folder;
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
    _selectedFolder = null;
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
    await _recordActivityInternal(
      type: ActivityType.documentUpdated,
      title: item.title,
      subtitle: 'Added to ${item.folder} (${item.status.label})',
      targetId: item.id,
      categoryLabel: item.category.label,
    );
    notifyListeners();
    await _storage?.saveDocuments(_documents);
  }

  Future<void> updateDocument(DocumentItem updated) async {
    _documents = [
      for (final d in _documents) d.id == updated.id ? updated : d,
    ];
    await _recordActivityInternal(
      type: ActivityType.documentUpdated,
      title: updated.title,
      subtitle: 'Updated record · ${updated.status.label} (${updated.folder})',
      targetId: updated.id,
      categoryLabel: updated.category.label,
    );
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
    final doc = findDocumentById(id);
    if (doc != null) {
      for (final file in doc.attachedFiles) {
        await FileVaultService.deleteStoredFile(file);
      }
    }
    _documents = _documents.where((d) => d.id != id).toList();
    notifyListeners();
    await _storage?.saveDocuments(_documents);
  }

  Future<void> attachFileToDocument(String documentId, AttachedFile file) async {
    final doc = findDocumentById(documentId);
    if (doc == null) return;
    await updateDocument(
      doc.copyWith(
        attachedFiles: [file, ...doc.attachedFiles],
        status: doc.status == DocumentStatus.missing
            ? DocumentStatus.ready
            : doc.status,
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> removeFileFromDocument(String documentId, String fileId) async {
    final doc = findDocumentById(documentId);
    if (doc == null) return;
    final removed = doc.attachedFiles.where((f) => f.id == fileId).toList();
    for (final file in removed) {
      await FileVaultService.deleteStoredFile(file);
    }
    await updateDocument(
      doc.copyWith(
        attachedFiles: doc.attachedFiles.where((f) => f.id != fileId).toList(),
        updatedAt: DateTime.now(),
      ),
    );
  }

  Future<void> moveDocumentToFolder(String documentId, String folder) async {
    final doc = findDocumentById(documentId);
    if (doc == null) return;
    final trimmed = folder.trim().isEmpty ? 'General' : folder.trim();
    await updateDocument(doc.copyWith(folder: trimmed, updatedAt: DateTime.now()));
  }

  Future<void> renameDocument(String documentId, String newTitle) async {
    final doc = findDocumentById(documentId);
    final trimmed = newTitle.trim();
    if (doc == null || trimmed.isEmpty) return;
    await updateDocument(doc.copyWith(title: trimmed, updatedAt: DateTime.now()));
  }

  Future<void> renameAttachedFile(
    String documentId,
    String fileId,
    String newFileName,
  ) async {
    final doc = findDocumentById(documentId);
    final trimmed = newFileName.trim();
    if (doc == null || trimmed.isEmpty) return;
    final updatedFiles = [
      for (final f in doc.attachedFiles)
        if (f.id == fileId)
          f.copyWith(fileName: _preserveExtension(trimmed, f.extension))
        else
          f,
    ];
    await updateDocument(
      doc.copyWith(attachedFiles: updatedFiles, updatedAt: DateTime.now()),
    );
  }

  String _preserveExtension(String name, String originalExt) {
    if (originalExt.isEmpty || originalExt == 'file') return name;
    final lower = name.toLowerCase();
    final suffix = '.${originalExt.toLowerCase()}';
    return lower.endsWith(suffix) ? name : '$name$suffix';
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

  void setSelectedGuideCategory(DocumentCategory? category) {
    _selectedGuideCategory = _selectedGuideCategory == category ? null : category;
    notifyListeners();
  }

  bool isGuideBookmarked(String guideId) => _bookmarkedGuides.contains(guideId);

  List<TopicGuide> get bookmarkedGuides =>
      guides.where((g) => _bookmarkedGuides.contains(g.id)).toList();

  int get bookmarkedGuidesCount => bookmarkedGuides.length;

  Future<void> toggleGuideBookmark(String guideId) async {
    if (_bookmarkedGuides.contains(guideId)) {
      _bookmarkedGuides.remove(guideId);
    } else {
      _bookmarkedGuides.add(guideId);
    }
    notifyListeners();
    await _storage?.saveBookmarkedGuides(_bookmarkedGuides);
  }

  Future<void> clearBookmarkedGuides() async {
    _bookmarkedGuides.clear();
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
    final completedNow = set.add(stepIndex);
    if (!completedNow) {
      set.remove(stepIndex);
    }
    _guideProgress[guideId] = set;
    if (completedNow) {
      final guide = guides.where((g) => g.id == guideId).firstOrNull;
      await _recordActivityInternal(
        type: ActivityType.guideStepCompleted,
        title: guide?.title ?? 'Topic Guide',
        subtitle: 'Completed step ${stepIndex + 1}',
        targetId: guideId,
        categoryLabel: guide?.category.label,
      );
    }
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

  // --- Service document checklist ---

  bool isChecklistDocumentChecked(String serviceId, String docName) =>
      _serviceChecklists[serviceId]?.contains(docName) ?? false;

  Set<String> checkedDocumentsFor(String serviceId) =>
      Set.unmodifiable(_serviceChecklists[serviceId] ?? const <String>{});

  Future<void> toggleChecklistDocument(String serviceId, String docName) async {
    final set = {...?_serviceChecklists[serviceId]};
    final checkedNow = set.add(docName);
    if (!checkedNow) {
      set.remove(docName);
    }
    _serviceChecklists[serviceId] = set;
    if (checkedNow) {
      await _recordActivityInternal(
        type: ActivityType.checklistUpdated,
        title: docName,
        subtitle: 'Checked off in service document checklist',
        targetId: serviceId,
      );
    }
    notifyListeners();
    await _storage?.saveServiceChecklists(_serviceChecklists);
  }

  Future<int> syncChecklistWithVault(ServiceInfo service) async {
    final set = {...?_serviceChecklists[service.id]};
    var added = 0;
    for (final doc in service.requiredDocuments) {
      if (hasReadyDocumentNamed(doc) && set.add(doc)) {
        added++;
      }
    }
    _serviceChecklists[service.id] = set;
    notifyListeners();
    await _storage?.saveServiceChecklists(_serviceChecklists);
    return added;
  }

  Future<void> clearServiceChecklist(String serviceId) async {
    _serviceChecklists.remove(serviceId);
    notifyListeners();
    await _storage?.saveServiceChecklists(_serviceChecklists);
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

  void togglePinnedNotesOnly() {
    _pinnedNotesOnly = !_pinnedNotesOnly;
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
    final nextDone = !note.isCompleted;
    await updateNote(
      note.copyWith(isCompleted: nextDone, updatedAt: DateTime.now()),
    );
    if (nextDone) {
      await recordActivity(
        type: ActivityType.taskCompleted,
        title: note.title,
        subtitle: 'Completed in Learning Journal',
        targetId: note.id,
        categoryLabel: note.linkedCategory?.label,
      );
    }
  }

  // --- Personal activity history ---

  Future<void> _recordActivityInternal({
    required ActivityType type,
    required String title,
    required String subtitle,
    String? targetId,
    String? categoryLabel,
  }) async {
    final now = DateTime.now();
    // Deduplicate rapid consecutive views of the same document.
    if (type == ActivityType.documentAccessed &&
        _activityHistory.isNotEmpty &&
        _activityHistory.first.type == ActivityType.documentAccessed &&
        _activityHistory.first.targetId == targetId &&
        now.difference(_activityHistory.first.timestamp).inSeconds < 10) {
      return;
    }

    final record = ActivityRecord(
      id: 'act-${now.microsecondsSinceEpoch}',
      type: type,
      title: title,
      subtitle: subtitle,
      timestamp: now,
      targetId: targetId,
      categoryLabel: categoryLabel,
    );
    _activityHistory = [record, ..._activityHistory].take(120).toList();
    await _storage?.saveActivityHistory(_activityHistory);
  }

  Future<void> recordActivity({
    required ActivityType type,
    required String title,
    required String subtitle,
    String? targetId,
    String? categoryLabel,
  }) async {
    await _recordActivityInternal(
      type: type,
      title: title,
      subtitle: subtitle,
      targetId: targetId,
      categoryLabel: categoryLabel,
    );
    notifyListeners();
  }

  Future<void> recordDocumentAccess(DocumentItem doc, {String? action}) async {
    await recordActivity(
      type: ActivityType.documentAccessed,
      title: doc.title,
      subtitle: action ?? 'Opened document details · ${doc.folder}',
      targetId: doc.id,
      categoryLabel: doc.category.label,
    );
  }

  Future<void> clearActivityHistory() async {
    _activityHistory = [];
    notifyListeners();
    await _storage?.saveActivityHistory(_activityHistory);
  }

  // --- Notifications & Reminders ---

  Future<void> addReminder(ReminderItem item) async {
    _reminders = [item, ..._reminders];
    notifyListeners();
    await _storage?.saveReminders(_reminders);
  }

  Future<void> toggleReminderCompleted(String id) async {
    final existing = _reminders.where((r) => r.id == id).firstOrNull;
    if (existing == null) return;
    final nextDone = !existing.isCompleted;
    _reminders = [
      for (final r in _reminders)
        if (r.id == id) r.copyWith(isCompleted: nextDone) else r,
    ];
    if (nextDone) {
      await _recordActivityInternal(
        type: ActivityType.taskCompleted,
        title: existing.title,
        subtitle: 'Completed reminder',
        categoryLabel: 'Reminder',
      );
    }
    notifyListeners();
    await _storage?.saveReminders(_reminders);
  }

  Future<void> deleteReminder(String id) async {
    _reminders = _reminders.where((r) => r.id != id).toList();
    notifyListeners();
    await _storage?.saveReminders(_reminders);
  }

  Future<void> markAlertRead(String alertId) async {
    if (_readAlertIds.add(alertId)) {
      notifyListeners();
      await _storage?.saveReadAlertIds(_readAlertIds);
    }
  }

  Future<void> markAllAlertsRead() async {
    for (final a in smartAlerts) {
      _readAlertIds.add(a.id);
    }
    notifyListeners();
    await _storage?.saveReadAlertIds(_readAlertIds);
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
    _unlockedDocumentIds.clear();
    notifyListeners();
    await _storage?.saveSessionActive(false);
  }

  // --- Profile & Personal Preferences ---

  Future<void> setDefaultFolder(String folder) async {
    _defaultFolder = folder.trim().isEmpty ? 'General' : folder.trim();
    notifyListeners();
    await _storage?.saveDefaultFolder(_defaultFolder);
  }

  Future<void> setDefaultCategory(DocumentCategory category) async {
    _defaultCategory = category;
    notifyListeners();
    await _storage?.saveDefaultCategory(category);
  }

  Future<void> setExpiryWarningDays(int days) async {
    _expiryWarningDays = days;
    notifyListeners();
    await _storage?.saveExpiryWarningDays(days);
  }

  Future<void> updateProfileDetails({
    required String fullName,
    required String email,
    String phone = '',
    String bio = '',
  }) async {
    final existing = _userProfile;
    if (existing == null) return;
    final updated = existing.copyWith(
      fullName: fullName.trim(),
      email: email.trim().toLowerCase(),
      phone: phone.trim(),
      bio: bio.trim(),
    );
    _userProfile = updated;
    notifyListeners();
    await _storage?.saveUserProfile(updated);
  }

  Future<bool> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    final profile = _userProfile;
    if (profile == null) return false;
    if (!AuthService.verifyPassword(profile, currentPassword)) {
      return false;
    }
    final updated = AuthService.resetPassword(profile, newPassword);
    _userProfile = updated;
    notifyListeners();
    await _storage?.saveUserProfile(updated);
    return true;
  }

  // --- Protected Document Access (Salted SHA-256 PIN) ---

  bool isDocumentLocked(DocumentItem doc) {
    if (!doc.isProtected) return false;
    if (!hasVaultPin && !isRegistered) return false;
    return !_unlockedDocumentIds.contains(doc.id);
  }

  Future<void> setVaultPin(String pin) async {
    final salt = AuthService.generateSalt();
    final hash = AuthService.hashPassword(pin, salt);
    _vaultPinSalt = salt;
    _vaultPinHash = hash;
    _unlockedDocumentIds.clear();
    notifyListeners();
    await _storage?.saveVaultPinCredentials(salt, hash);
  }

  Future<void> removeVaultPin() async {
    _vaultPinSalt = null;
    _vaultPinHash = null;
    _unlockedDocumentIds.clear();
    notifyListeners();
    await _storage?.clearVaultPinCredentials();
  }

  bool verifyVaultPin(String candidate) {
    if (!hasVaultPin) return false;
    return AuthService.verifySecretHash(
      candidate: candidate,
      salt: _vaultPinSalt!,
      expectedHash: _vaultPinHash!,
    );
  }

  bool verifyProtectionCredential(String candidate) {
    if (verifyVaultPin(candidate)) return true;
    final profile = _userProfile;
    if (profile != null && AuthService.verifyPassword(profile, candidate)) {
      return true;
    }
    return false;
  }

  void unlockDocument(String documentId) {
    _unlockedDocumentIds.add(documentId);
    notifyListeners();
  }

  void lockDocument(String documentId) {
    _unlockedDocumentIds.remove(documentId);
    notifyListeners();
  }

  void lockAllProtectedDocuments() {
    _unlockedDocumentIds.clear();
    notifyListeners();
  }

  Future<void> toggleDocumentProtection(String documentId) async {
    final doc = findDocumentById(documentId);
    if (doc == null) return;
    final nextProtected = !doc.isProtected;
    if (!nextProtected) {
      _unlockedDocumentIds.remove(documentId);
    } else {
      _unlockedDocumentIds.add(documentId);
    }
    await updateDocument(
      doc.copyWith(isProtected: nextProtected, updatedAt: DateTime.now()),
    );
  }

  // --- Secure Cloud Sync Envelope ---

  Future<void> setSyncProvider(CloudProviderOption provider) async {
    _syncProvider = provider;
    notifyListeners();
    await _storage?.saveSyncProvider(provider);
  }

  Future<void> setAutoSyncEnabled(bool enabled) async {
    _autoSyncEnabled = enabled;
    notifyListeners();
    await _storage?.saveAutoSync(enabled);
  }

  Future<SyncEnvelope> createEncryptedSyncSnapshot({
    required String passphrase,
  }) async {
    final payload = <String, dynamic>{
      'documents': _documents.map((d) => d.toJson()).toList(),
      'notes': _notes.map((n) => n.toJson()).toList(),
      'bookmarkedGuides': _bookmarkedGuides.toList(),
      'guideProgress': _guideProgress.map(
        (k, v) => MapEntry(k, v.toList()..sort()),
      ),
      'serviceChecklists': _serviceChecklists.map(
        (k, v) => MapEntry(k, v.toList()..sort()),
      ),
    };
    final envelope = CloudSyncService.encryptSnapshot(
      payload: payload,
      passphrase: passphrase,
      providerLabel: _syncProvider.label,
      itemCount: _documents.length,
      noteCount: _notes.length,
    );
    _lastSyncEnvelope = envelope;
    await _storage?.saveSyncEnvelope(envelope);
    await _recordActivityInternal(
      type: ActivityType.taskCompleted,
      title: 'Encrypted Sync Snapshot',
      subtitle:
          '${envelope.itemCount} records encrypted for ${_syncProvider.label} (${envelope.shortChecksum})',
      categoryLabel: 'Security',
    );
    notifyListeners();
    return envelope;
  }

  bool verifyLastSyncIntegrity(String passphrase) {
    final env = _lastSyncEnvelope;
    if (env == null) return false;
    return CloudSyncService.verifyEnvelopeIntegrity(env, passphrase);
  }

  Future<bool> restoreFromEncryptedSnapshot({
    required String passphrase,
    SyncEnvelope? sourceEnvelope,
  }) async {
    final envelope = sourceEnvelope ?? _lastSyncEnvelope;
    if (envelope == null) return false;
    try {
      final data = CloudSyncService.decryptSnapshot(envelope, passphrase);
      final rawDocs = data['documents'] as List<dynamic>? ?? const [];
      final rawNotes = data['notes'] as List<dynamic>? ?? const [];
      _documents = rawDocs
          .map((e) => DocumentItem.fromJson(e as Map<String, dynamic>))
          .toList();
      _notes = rawNotes
          .map((e) => JournalNote.fromJson(e as Map<String, dynamic>))
          .toList();

      final rawBookmarks = data['bookmarkedGuides'] as List<dynamic>?;
      if (rawBookmarks != null) {
        _bookmarkedGuides = rawBookmarks.map((e) => e.toString()).toSet();
      }
      final rawProgress = data['guideProgress'] as Map<String, dynamic>?;
      if (rawProgress != null) {
        _guideProgress = rawProgress.map(
          (k, v) => MapEntry(k, (v as List<dynamic>).map((e) => e as int).toSet()),
        );
      }
      final rawChecklists = data['serviceChecklists'] as Map<String, dynamic>?;
      if (rawChecklists != null) {
        _serviceChecklists = rawChecklists.map(
          (k, v) => MapEntry(
            k,
            (v as List<dynamic>).map((e) => e.toString()).toSet(),
          ),
        );
      }

      _unlockedDocumentIds.clear();
      await _persistAll();
      await _recordActivityInternal(
        type: ActivityType.taskCompleted,
        title: 'Restored Encrypted Backup',
        subtitle:
            'Verified HMAC & restored ${_documents.length} records (${envelope.shortChecksum})',
        categoryLabel: 'Security',
      );
      notifyListeners();
      return true;
    } on FormatException {
      return false;
    }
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
