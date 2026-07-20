import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/emergency_event.dart';
import '../../repository/history_repository.dart';

final historyControllerProvider =
    AsyncNotifierProvider<HistoryController, List<EmergencyEvent>>(
      HistoryController.new,
    );

class HistoryController extends AsyncNotifier<List<EmergencyEvent>> {
  @override
  Future<List<EmergencyEvent>> build() async {
    return ref.read(historyRepositoryProvider).loadEvents();
  }

  Future<void> addEvent(EmergencyEvent event) async {
    final updated = [event, ...(state.value ?? const <EmergencyEvent>[])];
    state = AsyncData(updated);
    await ref.read(historyRepositoryProvider).saveEvents(updated);
  }
}
