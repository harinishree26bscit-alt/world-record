/// Local VAULTA account profile storing only salted password hash metadata.
class UserProfile {
  const UserProfile({
    required this.fullName,
    required this.email,
    required this.passwordSalt,
    required this.passwordHash,
    required this.createdAt,
    this.phone = '',
    this.bio = '',
  });

  final String fullName;
  final String email;
  final String passwordSalt;
  final String passwordHash;
  final DateTime createdAt;
  final String phone;
  final String bio;

  String get firstName {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    return parts.isNotEmpty && parts.first.isNotEmpty ? parts.first : fullName;
  }

  String get initials {
    final parts = fullName
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'V';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserProfile copyWith({
    String? fullName,
    String? email,
    String? passwordSalt,
    String? passwordHash,
    DateTime? createdAt,
    String? phone,
    String? bio,
  }) {
    return UserProfile(
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      passwordSalt: passwordSalt ?? this.passwordSalt,
      passwordHash: passwordHash ?? this.passwordHash,
      createdAt: createdAt ?? this.createdAt,
      phone: phone ?? this.phone,
      bio: bio ?? this.bio,
    );
  }

  Map<String, dynamic> toJson() => {
        'fullName': fullName,
        'email': email,
        'passwordSalt': passwordSalt,
        'passwordHash': passwordHash,
        'createdAt': createdAt.toIso8601String(),
        'phone': phone,
        'bio': bio,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      passwordSalt: json['passwordSalt'] as String? ?? '',
      passwordHash: json['passwordHash'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      phone: json['phone'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
    );
  }
}
