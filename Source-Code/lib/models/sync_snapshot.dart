/// Represents an encrypted, HMAC-authenticated cloud backup envelope.
class SyncEnvelope {
  const SyncEnvelope({
    required this.version,
    required this.provider,
    required this.salt,
    required this.nonce,
    required this.ciphertext,
    required this.hmac,
    required this.checksum,
    required this.itemCount,
    required this.noteCount,
    required this.syncedAt,
  });

  final int version;
  final String provider;
  final String salt;
  final String nonce;
  final String ciphertext;
  final String hmac;
  final String checksum;
  final int itemCount;
  final int noteCount;
  final DateTime syncedAt;

  String get shortChecksum =>
      checksum.length > 12 ? checksum.substring(0, 12).toUpperCase() : checksum.toUpperCase();

  Map<String, dynamic> toJson() => {
        'version': version,
        'provider': provider,
        'salt': salt,
        'nonce': nonce,
        'ciphertext': ciphertext,
        'hmac': hmac,
        'checksum': checksum,
        'itemCount': itemCount,
        'noteCount': noteCount,
        'syncedAt': syncedAt.toIso8601String(),
      };

  factory SyncEnvelope.fromJson(Map<String, dynamic> json) {
    return SyncEnvelope(
      version: (json['version'] as num?)?.toInt() ?? 1,
      provider: json['provider'] as String? ?? 'Encrypted Cloud Bundle',
      salt: json['salt'] as String? ?? '',
      nonce: json['nonce'] as String? ?? '',
      ciphertext: json['ciphertext'] as String? ?? '',
      hmac: json['hmac'] as String? ?? '',
      checksum: json['checksum'] as String? ?? '',
      itemCount: (json['itemCount'] as num?)?.toInt() ?? 0,
      noteCount: (json['noteCount'] as num?)?.toInt() ?? 0,
      syncedAt:
          DateTime.tryParse(json['syncedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

/// Supported cloud backup destination profiles for VAULTA encrypted exports.
enum CloudProviderOption {
  encryptedBundle(
    'encrypted_bundle',
    'Encrypted Cloud Bundle',
    'Save an HMAC-authenticated .vaulta snapshot locally or transfer anywhere.',
  ),
  googleDrive(
    'google_drive',
    'Google Drive Export',
    'Prepare an end-to-end encrypted bundle ready for your Drive folder.',
  ),
  webDavBackup(
    'webdav',
    'Private WebDAV / NAS',
    'Zero-knowledge encrypted payload suitable for self-hosted storage.',
  );

  const CloudProviderOption(this.id, this.label, this.description);

  final String id;
  final String label;
  final String description;

  static CloudProviderOption fromId(String id) {
    return CloudProviderOption.values.firstWhere(
      (o) => o.id == id,
      orElse: () => CloudProviderOption.encryptedBundle,
    );
  }
}
