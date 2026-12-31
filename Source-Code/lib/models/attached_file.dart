/// Metadata for a real file uploaded into VAULTA's private offline vault directory.
class AttachedFile {
  const AttachedFile({
    required this.id,
    required this.fileName,
    required this.localPath,
    required this.extension,
    required this.sizeBytes,
    required this.uploadedAt,
  });

  final String id;
  final String fileName;
  final String localPath;
  final String extension;
  final int sizeBytes;
  final DateTime uploadedAt;

  bool get isImage {
    final ext = extension.toLowerCase();
    return ext == 'png' || ext == 'jpg' || ext == 'jpeg' || ext == 'webp';
  }

  bool get isPdf => extension.toLowerCase() == 'pdf';

  bool get isText {
    final ext = extension.toLowerCase();
    return ext == 'txt' || ext == 'md' || ext == 'csv' || ext == 'json';
  }

  AttachedFile copyWith({
    String? id,
    String? fileName,
    String? localPath,
    String? extension,
    int? sizeBytes,
    DateTime? uploadedAt,
  }) {
    return AttachedFile(
      id: id ?? this.id,
      fileName: fileName ?? this.fileName,
      localPath: localPath ?? this.localPath,
      extension: extension ?? this.extension,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      uploadedAt: uploadedAt ?? this.uploadedAt,
    );
  }

  String get formattedSize {
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'fileName': fileName,
        'localPath': localPath,
        'extension': extension,
        'sizeBytes': sizeBytes,
        'uploadedAt': uploadedAt.toIso8601String(),
      };

  factory AttachedFile.fromJson(Map<String, dynamic> json) {
    return AttachedFile(
      id: json['id'] as String? ?? '',
      fileName: json['fileName'] as String? ?? 'file',
      localPath: json['localPath'] as String? ?? '',
      extension: json['extension'] as String? ?? '',
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      uploadedAt:
          DateTime.tryParse(json['uploadedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
