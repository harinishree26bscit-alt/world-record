/// Local VAULTA account profile storing only salted password hash metadata.
class UserProfile {
  const UserProfile({
    required this.fullName,
    required this.email,
    required this.passwordSalt,
    required this.passwordHash,
    required this.createdAt,
  });

  final String fullName;
  final String email;
  final String passwordSalt;
  final String passwordHash;
  final DateTime createdAt;

  String get firstName {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    return parts.isNotEmpty && parts.first.isNotEmpty ? parts.first : fullName;
  }

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'email': email,
        'passwordSalt': passwordSalt,
        'passwordHash': passwordHash,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      passwordSalt: json['passwordSalt'] as String? ?? '',
      passwordHash: json['passwordHash'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }
}
