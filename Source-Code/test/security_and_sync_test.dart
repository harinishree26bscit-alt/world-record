import 'package:flutter_test/flutter_test.dart';
import 'package:vaulta/models/document_category.dart';
import 'package:vaulta/models/sync_snapshot.dart';
import 'package:vaulta/providers/vault_controller.dart';
import 'package:vaulta/services/cloud_sync_service.dart';

void main() {
  group('CloudSyncService encryption & integrity', () {
    test('encrypts, verifies HMAC, and decrypts payload cleanly', () {
      final payload = {
        'documents': [
          {'id': 'd1', 'title': 'Passport', 'status': 'ready'},
        ],
        'notes': ['Keep renewal reminder'],
      };

      final envelope = CloudSyncService.encryptSnapshot(
        payload: payload,
        passphrase: 'StrongSyncPassword!1',
        providerLabel: CloudProviderOption.encryptedBundle.label,
        itemCount: 1,
        noteCount: 1,
      );

      expect(envelope.ciphertext, isNot(contains('Passport')));
      expect(
        CloudSyncService.verifyEnvelopeIntegrity(envelope, 'StrongSyncPassword!1'),
        isTrue,
      );
      expect(
        CloudSyncService.verifyEnvelopeIntegrity(envelope, 'WrongPassword!1'),
        isFalse,
      );

      final decrypted = CloudSyncService.decryptSnapshot(
        envelope,
        'StrongSyncPassword!1',
      );
      expect(decrypted['notes'], ['Keep renewal reminder']);
      final docs = decrypted['documents'] as List<dynamic>;
      expect((docs.first as Map<String, dynamic>)['title'], 'Passport');
    });

    test('rejects tampered ciphertext via HMAC-SHA256 verification', () {
      final envelope = CloudSyncService.encryptSnapshot(
        payload: {'secret': 'vault-data'},
        passphrase: 'Passphrase123!',
        providerLabel: 'Test Provider',
        itemCount: 1,
        noteCount: 0,
      );

      final tampered = SyncEnvelope(
        version: envelope.version,
        provider: envelope.provider,
        salt: envelope.salt,
        nonce: envelope.nonce,
        ciphertext: '${envelope.ciphertext.substring(0, envelope.ciphertext.length - 2)}AA',
        hmac: envelope.hmac,
        checksum: envelope.checksum,
        itemCount: envelope.itemCount,
        noteCount: envelope.noteCount,
        syncedAt: envelope.syncedAt,
      );

      expect(
        CloudSyncService.verifyEnvelopeIntegrity(tampered, 'Passphrase123!'),
        isFalse,
      );
      expect(
        () => CloudSyncService.decryptSnapshot(tampered, 'Passphrase123!'),
        throwsFormatException,
      );
    });
  });

  group('VaultController profile, sync, and protected access', () {
    late VaultController controller;

    setUp(() async {
      controller = VaultController();
      await controller.initialize();
    });

    tearDown(() => controller.dispose());

    test('updates profile details, password, and personal preferences', () async {
      await controller.registerAccount(
        fullName: 'Harini Shree',
        email: 'harini@vaulta.app',
        password: 'OldPassword1',
      );
      expect(controller.userProfile!.initials, 'HS');

      await controller.updateProfileDetails(
        fullName: 'Harini S. Kumar',
        email: 'harini.k@vaulta.app',
        phone: '+91 98765 43210',
        bio: 'Organizing academic & travel records',
      );
      expect(controller.userProfile!.fullName, 'Harini S. Kumar');
      expect(controller.userProfile!.phone, '+91 98765 43210');

      expect(
        await controller.changePassword(
          currentPassword: 'WrongPassword1',
          newPassword: 'NewPassword2',
        ),
        isFalse,
      );
      expect(
        await controller.changePassword(
          currentPassword: 'OldPassword1',
          newPassword: 'NewPassword2',
        ),
        isTrue,
      );
      expect(
        await controller.login(
          email: 'harini.k@vaulta.app',
          password: 'NewPassword2',
        ),
        isTrue,
      );

      await controller.setDefaultFolder('KYC Pack');
      await controller.setDefaultCategory(DocumentCategory.government);
      await controller.setExpiryWarningDays(30);
      expect(controller.defaultFolder, 'KYC Pack');
      expect(controller.defaultCategory, DocumentCategory.government);
      expect(controller.expiryWarningDays, 30);
    });

    test('locks and unlocks protected documents using salted PIN', () async {
      final doc = controller.documents.first;
      await controller.setVaultPin('2468');
      expect(controller.hasVaultPin, isTrue);
      expect(controller.verifyVaultPin('2468'), isTrue);
      expect(controller.verifyVaultPin('0000'), isFalse);

      await controller.toggleDocumentProtection(doc.id);
      final protectedDoc = controller.findDocumentById(doc.id)!;
      expect(protectedDoc.isProtected, isTrue);
      expect(controller.isDocumentLocked(protectedDoc), isFalse);

      controller.lockAllProtectedDocuments();
      expect(controller.isDocumentLocked(protectedDoc), isTrue);

      controller.unlockDocument(doc.id);
      expect(controller.isDocumentLocked(protectedDoc), isFalse);
    });

    test('creates and restores encrypted sync snapshot cleanly', () async {
      final initialCount = controller.documents.length;
      final env = await controller.createEncryptedSyncSnapshot(
        passphrase: 'VaultSyncKey!9',
      );
      expect(controller.lastSyncEnvelope, isNotNull);
      expect(env.itemCount, initialCount);

      await controller.deleteDocument(controller.documents.first.id);
      expect(controller.documents.length, initialCount - 1);

      final restored = await controller.restoreFromEncryptedSnapshot(
        passphrase: 'VaultSyncKey!9',
      );
      expect(restored, isTrue);
      expect(controller.documents.length, initialCount);
    });
  });
}
