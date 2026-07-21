import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zyora_ai/services/auth_service.dart';
import 'package:zyora_ai/services/voice_biometric_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AuthService', () {
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
    });

    test('sign-in stores a persisted session and sync marker', () async {
      final service = AuthService();

      final session = await service.signIn(
        displayName: 'Ava',
        email: 'ava@example.com',
        provider: 'email',
      );

      expect(session.isAuthenticated, isTrue);
      expect(session.displayName, 'Ava');
      expect(session.syncStatus, 'synced');

      final reloaded = await service.loadCurrentSession();
      expect(reloaded, isNotNull);
      expect(reloaded!.email, 'ava@example.com');
      expect(reloaded.syncStatus, 'synced');
    });
  });

  group('VoiceBiometricService', () {
    test('matching phrases score higher than unrelated phrases', () {
      final service = VoiceBiometricService();
      final profile = service.registerSample(
        samplePhrase: 'help me now',
        threshold: 0.78,
      );

      final samePhraseScore = service.compare(
        profile: profile,
        samplePhrase: 'help me now',
      );
      final differentPhraseScore = service.compare(
        profile: profile,
        samplePhrase: 'weather is nice today',
      );

      expect(samePhraseScore, greaterThan(differentPhraseScore));
      expect(samePhraseScore, greaterThanOrEqualTo(0.7));
    });
  });
}
