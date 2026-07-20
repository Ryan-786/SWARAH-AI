import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_state.dart';
import '../services/storage_service.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return SettingsRepository(storage);
});

class SettingsRepository {
  const SettingsRepository(this._storage);

  final StorageService _storage;

  static const _key = 'app_state';

  Future<AppState> loadAppState() async {
    final raw = _storage.box(StorageService.settingsBoxName).get(_key);
    if (raw is String && raw.isNotEmpty) {
      return AppState.fromJson(
        Map<String, dynamic>.from(jsonDecode(raw) as Map),
      );
    }

    return AppState.initial();
  }

  Future<void> saveAppState(AppState appState) async {
    await _storage
        .box(StorageService.settingsBoxName)
        .put(_key, jsonEncode(appState.toJson()));
  }
}
