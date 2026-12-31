import 'package:flutter_test/flutter_test.dart';
import 'package:vaulta/services/auth_service.dart';
import 'package:vaulta/utils/validators.dart';

void main() {
  group('AuthService secure password hashing', () {
    test('hashes password with random salt and never stores plaintext', () {
      final profile = AuthService.createProfile(
        fullName: 'Harini Shree',
        email: 'Harini@Example.com',
        password: 'Vaulta@2026',
      );

      expect(profile.email, 'harini@example.com');
      expect(profile.firstName, 'Harini');
      expect(profile.passwordSalt.isNotEmpty, isTrue);
      expect(profile.passwordHash, isNot('Vaulta@2026'));
      expect(AuthService.verifyPassword(profile, 'Vaulta@2026'), isTrue);
      expect(AuthService.verifyPassword(profile, 'WrongPass1'), isFalse);

      final updated = AuthService.resetPassword(profile, 'NewVault#99');
      expect(updated.passwordSalt, isNot(profile.passwordSalt));
      expect(AuthService.verifyPassword(updated, 'Vaulta@2026'), isFalse);
      expect(AuthService.verifyPassword(updated, 'NewVault#99'), isTrue);
    });

    test('scores password strength accurately', () {
      expect(AuthService.passwordStrength(''), 0);
      expect(AuthService.passwordStrength('abc'), 0);
      expect(AuthService.passwordStrength('abcdefgh'), 1);
      expect(AuthService.passwordStrength('Abcdefgh'), 2);
      expect(AuthService.passwordStrength('Abcdefg1'), 3);
      expect(AuthService.passwordStrength('Abcdefg1!'), 4);
    });
  });

  group('Registration validators', () {
    test('validates email and strong password rules', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('user@vaulta.app'), isNull);

      expect(Validators.password('short1A'), isNotNull);
      expect(Validators.password('alllowercase1'), isNotNull);
      expect(Validators.password('NoNumbersHere'), isNotNull);
      expect(Validators.password('SecurePass1'), isNull);

      expect(Validators.confirmPassword('Other123', 'SecurePass1'), isNotNull);
      expect(Validators.confirmPassword('SecurePass1', 'SecurePass1'), isNull);
    });
  });
}
