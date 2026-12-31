import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import '../models/user_profile.dart';

/// Secure local credential helper using CSPRNG salt and SHA-256 hashing.
abstract final class AuthService {
  static String generateSalt({int length = 16}) {
    final rng = Random.secure();
    final bytes = List<int>.generate(length, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
  }

  /// Computes a salted SHA-256 digest (iterated for basic stretching).
  static String hashPassword(String password, String salt) {
    List<int> digest = utf8.encode('$salt::$password');
    for (var i = 0; i < 1000; i++) {
      digest = sha256.convert(digest).bytes;
    }
    return base64UrlEncode(digest);
  }

  static UserProfile createProfile({
    required String fullName,
    required String email,
    required String password,
  }) {
    final salt = generateSalt();
    final hash = hashPassword(password, salt);
    return UserProfile(
      fullName: fullName.trim(),
      email: email.trim().toLowerCase(),
      passwordSalt: salt,
      passwordHash: hash,
      createdAt: DateTime.now(),
    );
  }

  static UserProfile resetPassword(UserProfile profile, String newPassword) {
    final salt = generateSalt();
    final hash = hashPassword(newPassword, salt);
    return profile.copyWith(
      passwordSalt: salt,
      passwordHash: hash,
    );
  }

  static bool verifySecretHash({
    required String candidate,
    required String salt,
    required String expectedHash,
  }) {
    if (salt.isEmpty || expectedHash.isEmpty) return false;
    final candidateHash = hashPassword(candidate, salt);
    if (candidateHash.length != expectedHash.length) return false;
    var diff = 0;
    for (var i = 0; i < candidateHash.length; i++) {
      diff |= candidateHash.codeUnitAt(i) ^ expectedHash.codeUnitAt(i);
    }
    return diff == 0;
  }

  static bool verifyPassword(UserProfile profile, String candidate) {
    return verifySecretHash(
      candidate: candidate,
      salt: profile.passwordSalt,
      expectedHash: profile.passwordHash,
    );
  }

  /// Returns a 0–4 password strength score based on length and character classes.
  static int passwordStrength(String password) {
    if (password.isEmpty) return 0;
    var score = 0;
    if (password.length >= 8) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password) || password.length >= 12) {
      score++;
    }
    return score;
  }
}
