import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/emergency_event.dart';
import '../services/storage_service.dart';

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return HistoryRepository(storage);
});

class HistoryRepository {
  const HistoryRepository(this._storage);

  final StorageService _storage;

  static const _key = 'events';

  Future<List<EmergencyEvent>> loadEvents() async {
    final raw = _storage.box(StorageService.historyBoxName).get(_key);
    if (raw is String && raw.isNotEmpty) {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map(
            (entry) => EmergencyEvent.fromJson(
              Map<String, dynamic>.from(entry as Map),
            ),
          )
          .toList();
    }

    return const [];
  }

  Future<void> saveEvents(List<EmergencyEvent> events) async {
    final payload = events.map((event) => event.toJson()).toList();
    await _storage
        .box(StorageService.historyBoxName)
        .put(_key, jsonEncode(payload));
  }
}
