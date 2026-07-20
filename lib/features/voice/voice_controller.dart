import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/voice_profile.dart';
import '../../repository/voice_repository.dart';
import '../../services/voice_biometric_service.dart';
import '../app_controller.dart';

final voiceControllerProvider =
    AsyncNotifierProvider<VoiceController, VoiceProfile?>(VoiceController.new);

class VoiceController extends AsyncNotifier<VoiceProfile?> {
  @override
  Future<VoiceProfile?> build() async {
    return ref.read(voiceRepositoryProvider).loadProfile();
  }

  Future<void> registerVoiceSample({
    required String samplePhrase,
    required double threshold,
  }) async {
    final profile = ref
        .read(voiceBiometricServiceProvider)
        .registerSample(samplePhrase: samplePhrase, threshold: threshold);
    state = AsyncData(profile);
    await ref.read(voiceRepositoryProvider).saveProfile(profile);
    await ref
        .read(appControllerProvider.notifier)
        .setVoiceRegistered(isRegistered: true, lastScore: 1);
  }

  Future<double> verifyVoiceSample(String samplePhrase) async {
    final profile = state.value;
    if (profile == null) {
      return 0;
    }

    final score = ref
        .read(voiceBiometricServiceProvider)
        .compare(profile: profile, samplePhrase: samplePhrase);
    final updated = profile.copyWith(lastSimilarity: score);
    state = AsyncData(updated);
    await ref.read(voiceRepositoryProvider).saveProfile(updated);
    await ref
        .read(appControllerProvider.notifier)
        .setOwnerVerified(isVerified: score >= updated.threshold, score: score);
    return score;
  }
}
