import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/voice_profile.dart';
import '../services/storage_service.dart';

final voiceRepositoryProvider = Provider<VoiceRepository>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return VoiceRepository(storage);
});

class VoiceRepository {
  const VoiceRepository(this._storage);

  final StorageService _storage;

  static const _key = 'voice_profile';

  Future<VoiceProfile?> loadProfile() async {
    final raw = _storage.box(StorageService.voiceBoxName).get(_key);
    if (raw is String && raw.isNotEmpty) {
      return VoiceProfile.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    }

    return null;
  }

  Future<void> saveProfile(VoiceProfile profile) async {
    await _storage
        .box(StorageService.voiceBoxName)
        .put(_key, jsonEncode(profile.toJson()));
  }
}
