import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../models/sync_snapshot.dart';

/// Real client-side encryption & HMAC-SHA256 integrity helper for VAULTA sync envelopes.
///
/// Uses CSPRNG salt + nonce, iterated SHA-256 key derivation into separate
/// encryption and authentication keys, counter-mode SHA-256 stream XOR cipher,
/// and constant-time HMAC-SHA256 verification before decryption.
abstract final class CloudSyncService {
  static const int _kdfRounds = 1000;

  static List<int> _randomBytes(int length) {
    final rng = Random.secure();
    return List<int>.generate(length, (_) => rng.nextInt(256));
  }

  static (List<int>, List<int>) _deriveKeys(String passphrase, List<int> salt) {
    List<int> material = [...salt, ...utf8.encode('::VAULTA-SYNC-V1::$passphrase')];
    for (var i = 0; i < _kdfRounds; i++) {
      material = sha256.convert(material).bytes;
    }
    final encKey = sha256.convert([...material, 0x01]).bytes;
    final macKey = sha256.convert([...material, 0x02]).bytes;
    return (encKey, macKey);
  }

  static List<int> _xorKeystream(
    List<int> input,
    List<int> encKey,
    List<int> nonce,
  ) {
    final output = List<int>.filled(input.length, 0);
    var offset = 0;
    var blockIndex = 0;
    while (offset < input.length) {
      final counterBytes = utf8.encode(':$blockIndex');
      final block = sha256.convert([...encKey, ...nonce, ...counterBytes]).bytes;
      final remaining = input.length - offset;
      final chunk = remaining < block.length ? remaining : block.length;
      for (var i = 0; i < chunk; i++) {
        output[offset + i] = input[offset + i] ^ block[i];
      }
      offset += chunk;
      blockIndex++;
    }
    return output;
  }

  static String _computeMac(
    List<int> macKey,
    List<int> salt,
    List<int> nonce,
    List<int> ciphertextBytes,
    String provider,
  ) {
    final hmac = Hmac(sha256, macKey);
    final payload = <int>[
      ...salt,
      ...nonce,
      ...utf8.encode('|$provider|'),
      ...ciphertextBytes,
    ];
    return base64UrlEncode(hmac.convert(payload).bytes);
  }

  static bool _constantTimeEquals(String a, String b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a.codeUnitAt(i) ^ b.codeUnitAt(i);
    }
    return diff == 0;
  }

  /// Encrypts a JSON backup payload into a tamper-evident [SyncEnvelope].
  static SyncEnvelope encryptSnapshot({
    required Map<String, dynamic> payload,
    required String passphrase,
    required String providerLabel,
    required int itemCount,
    required int noteCount,
  }) {
    final salt = _randomBytes(16);
    final nonce = _randomBytes(16);
    final (encKey, macKey) = _deriveKeys(passphrase, salt);

    final plainBytes = utf8.encode(jsonEncode(payload));
    final cipherBytes = _xorKeystream(plainBytes, encKey, nonce);
    final mac = _computeMac(macKey, salt, nonce, cipherBytes, providerLabel);
    final checksum = sha256.convert(cipherBytes).toString();

    return SyncEnvelope(
      version: 1,
      provider: providerLabel,
      salt: base64UrlEncode(salt),
      nonce: base64UrlEncode(nonce),
      ciphertext: base64UrlEncode(cipherBytes),
      hmac: mac,
      checksum: checksum,
      itemCount: itemCount,
      noteCount: noteCount,
      syncedAt: DateTime.now(),
    );
  }

  /// Verifies the HMAC-SHA256 tag before decrypting. Returns null on tampering or wrong passphrase.
  static bool verifyEnvelopeIntegrity(SyncEnvelope envelope, String passphrase) {
    try {
      final salt = base64Url.decode(envelope.salt);
      final nonce = base64Url.decode(envelope.nonce);
      final cipherBytes = base64Url.decode(envelope.ciphertext);
      final (_, macKey) = _deriveKeys(passphrase, salt);
      final expectedMac = _computeMac(
        macKey,
        salt,
        nonce,
        cipherBytes,
        envelope.provider,
      );
      if (!_constantTimeEquals(expectedMac, envelope.hmac)) return false;
      final expectedChecksum = sha256.convert(cipherBytes).toString();
      return _constantTimeEquals(expectedChecksum, envelope.checksum);
    } catch (_) {
      return false;
    }
  }

  /// Decrypts a verified [SyncEnvelope] back into its JSON map.
  /// Throws [FormatException] if integrity verification fails.
  static Map<String, dynamic> decryptSnapshot(
    SyncEnvelope envelope,
    String passphrase,
  ) {
    if (!verifyEnvelopeIntegrity(envelope, passphrase)) {
      throw const FormatException(
        'Integrity verification failed. Check your passphrase or snapshot file.',
      );
    }
    final salt = base64Url.decode(envelope.salt);
    final nonce = base64Url.decode(envelope.nonce);
    final cipherBytes = base64Url.decode(envelope.ciphertext);
    final (encKey, _) = _deriveKeys(passphrase, salt);
    final plainBytes = _xorKeystream(cipherBytes, encKey, nonce);
    return jsonDecode(utf8.decode(plainBytes)) as Map<String, dynamic>;
  }

  /// Writes the encrypted `.vaulta` JSON envelope to Downloads (or app fallback directory).
  static Future<String?> exportEnvelopeFile(SyncEnvelope envelope) async {
    if (kIsWeb) return null;
    Directory? dir;
    try {
      dir = await getDownloadsDirectory();
    } catch (_) {
      dir = null;
    }
    dir ??= Directory(
      '${(await getApplicationDocumentsDirectory()).path}${Platform.pathSeparator}VAULTA_Sync',
    );
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final now = DateTime.now();
    final stamp =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final path =
        '${dir.path}${Platform.pathSeparator}VAULTA_Encrypted_Backup_$stamp.vaulta';
    final file = File(path);
    await file.writeAsString(jsonEncode(envelope.toJson()));
    return file.path;
  }
}
