import '../core/app_constants.dart';
import 'attached_file.dart';
import 'document_category.dart';

/// Represents a single document tracked in the user's offline VAULTA storage.
class DocumentItem {
  const DocumentItem({
    required this.id,
    required this.title,
    required this.category,
    required this.status,
    required this.issuingAuthority,
    required this.storageLocation,
    required this.updatedAt,
    this.folder = 'General',
    this.referenceNumber = '',
    this.expiryDate,
    this.notes = '',
    this.requirements = const [],
    this.attachedFiles = const [],
    this.isImportant = false,
    this.isProtected = false,
  });

  final String id;
  final String title;
  final DocumentCategory category;
  final DocumentStatus status;
  final String issuingAuthority;
  final String storageLocation;
  final DateTime updatedAt;
  final String folder;
  final String referenceNumber;
  final DateTime? expiryDate;
  final String notes;
  final List<String> requirements;
  final List<AttachedFile> attachedFiles;
  final bool isImportant;
  final bool isProtected;

  /// Earliest attached file upload date, falling back to the record's updated date.
  DateTime get uploadDate {
    if (attachedFiles.isEmpty) return updatedAt;
    var earliest = attachedFiles.first.uploadedAt;
    for (final file in attachedFiles.skip(1)) {
      if (file.uploadedAt.isBefore(earliest)) {
        earliest = file.uploadedAt;
      }
    }
    return earliest;
  }

  bool isExpired([DateTime? now]) {
    if (expiryDate == null) return false;
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    return expiryDate!.isBefore(today);
  }

  bool isExpiringSoon([DateTime? now, int warningDays = AppConstants.expiryWarningDays]) {
    if (expiryDate == null) return false;
    final ref = now ?? DateTime.now();
    final today = DateTime(ref.year, ref.month, ref.day);
    final diff = expiryDate!.difference(today).inDays;
    return diff >= 0 && diff <= warningDays;
  }

  bool matchesQuery(String rawQuery) {
    final q = rawQuery.trim().toLowerCase();
    if (q.isEmpty) return true;
    return title.toLowerCase().contains(q) ||
        category.label.toLowerCase().contains(q) ||
        folder.toLowerCase().contains(q) ||
        issuingAuthority.toLowerCase().contains(q) ||
        storageLocation.toLowerCase().contains(q) ||
        referenceNumber.toLowerCase().contains(q) ||
        attachedFiles.any((f) => f.fileName.toLowerCase().contains(q)) ||
        notes.toLowerCase().contains(q);
  }

  DocumentItem copyWith({
    String? id,
    String? title,
    DocumentCategory? category,
    DocumentStatus? status,
    String? issuingAuthority,
    String? storageLocation,
    DateTime? updatedAt,
    String? folder,
    String? referenceNumber,
    DateTime? expiryDate,
    bool clearExpiry = false,
    String? notes,
    List<String>? requirements,
    List<AttachedFile>? attachedFiles,
    bool? isImportant,
    bool? isProtected,
  }) {
    return DocumentItem(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      status: status ?? this.status,
      issuingAuthority: issuingAuthority ?? this.issuingAuthority,
      storageLocation: storageLocation ?? this.storageLocation,
      updatedAt: updatedAt ?? this.updatedAt,
      folder: folder ?? this.folder,
      referenceNumber: referenceNumber ?? this.referenceNumber,
      expiryDate: clearExpiry ? null : (expiryDate ?? this.expiryDate),
      notes: notes ?? this.notes,
      requirements: requirements ?? this.requirements,
      attachedFiles: attachedFiles ?? this.attachedFiles,
      isImportant: isImportant ?? this.isImportant,
      isProtected: isProtected ?? this.isProtected,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category.id,
        'status': status.id,
        'issuingAuthority': issuingAuthority,
        'storageLocation': storageLocation,
        'updatedAt': updatedAt.toIso8601String(),
        'folder': folder,
        'referenceNumber': referenceNumber,
        'expiryDate': expiryDate?.toIso8601String(),
        'notes': notes,
        'requirements': requirements,
        'attachedFiles': attachedFiles.map((f) => f.toJson()).toList(),
        'isImportant': isImportant,
        'isProtected': isProtected,
      };

  factory DocumentItem.fromJson(Map<String, dynamic> json) {
    return DocumentItem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Untitled Document',
      category: DocumentCategory.fromId(json['category'] as String? ?? 'personal'),
      status: DocumentStatus.fromId(json['status'] as String? ?? 'missing'),
      issuingAuthority: json['issuingAuthority'] as String? ?? '',
      storageLocation: json['storageLocation'] as String? ?? '',
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
      folder: json['folder'] as String? ?? 'General',
      referenceNumber: json['referenceNumber'] as String? ?? '',
      expiryDate: json['expiryDate'] != null
          ? DateTime.tryParse(json['expiryDate'] as String)
          : null,
      notes: json['notes'] as String? ?? '',
      requirements: (json['requirements'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      attachedFiles: (json['attachedFiles'] as List<dynamic>?)
              ?.map((e) => AttachedFile.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
      isImportant: json['isImportant'] as bool? ?? false,
      isProtected: json['isProtected'] as bool? ?? false,
    );
  }
}
