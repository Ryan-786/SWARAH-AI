import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../../models/assistant_message.dart';
import '../../repository/assistant_repository.dart';
import '../../services/location_service.dart';

final assistantControllerProvider =
    AsyncNotifierProvider<AssistantController, List<AssistantMessage>>(
      AssistantController.new,
    );

class AssistantController extends AsyncNotifier<List<AssistantMessage>> {
  final Uuid _uuid = const Uuid();

  @override
  Future<List<AssistantMessage>> build() async {
    return ref.read(assistantRepositoryProvider).initialConversation();
  }

  Future<void> sendMessage(String prompt) async {
    final trimmed = prompt.trim();
    if (trimmed.isEmpty) {
      return;
    }

    final current = [...(state.value ?? const <AssistantMessage>[])];
    current.add(
      AssistantMessage(
        id: _uuid.v4(),
        role: AssistantRole.user,
        text: trimmed,
        createdAt: DateTime.now(),
      ),
    );
    state = AsyncData(current);

    final location = await ref
        .read(locationServiceProvider)
        .getCurrentLocation();
    final reply = ref
        .read(assistantRepositoryProvider)
        .generateReply(prompt: trimmed, location: location);
    state = AsyncData([...current, reply]);
  }
}
