import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/assistant_message.dart';
import '../models/location_snapshot.dart';

final assistantRepositoryProvider = Provider<AssistantRepository>((ref) {
  return const AssistantRepository();
});

class AssistantRepository {
  const AssistantRepository();

  static const _uuid = Uuid();

  List<AssistantMessage> initialConversation() {
    return [
      AssistantMessage(
        id: _uuid.v4(),
        role: AssistantRole.assistant,
        text:
            'I can help with safety plans, emergency guidance, and how to use Swarah AI when you are traveling alone.',
        createdAt: DateTime.now(),
      ),
      AssistantMessage(
        id: _uuid.v4(),
        role: AssistantRole.assistant,
        text:
            'Ask for quick grounding tips, safe ride checks, or nearby police-station search guidance.',
        createdAt: DateTime.now(),
      ),
    ];
  }

  AssistantMessage generateReply({
    required String prompt,
    LocationSnapshot? location,
  }) {
    final lowerPrompt = prompt.toLowerCase();

    String text;
    if (lowerPrompt.contains('police')) {
      text =
          'Open the map card and search for the nearest police station. If you are in active danger, trigger the SOS workflow first so your contacts receive your live location link.';
    } else if (lowerPrompt.contains('travel') || lowerPrompt.contains('cab')) {
      text =
          'Share your trip details with one trusted contact, keep the live location card ready, and set a short safety timer before you start moving.';
    } else if (lowerPrompt.contains('keyword') ||
        lowerPrompt.contains('voice')) {
      text =
          'Use a natural phrase that would not be spoken in everyday conversation. Two or three words usually give the best balance between detection accuracy and safety.';
    } else if (lowerPrompt.contains('emergency') ||
        lowerPrompt.contains('help')) {
      text =
          'If you feel unsafe, press the SOS button, review the dispatch plan, and use the quick call or message actions immediately. Your prepared message already contains your latest map link.';
    } else {
      text =
          'Stay in well-lit public areas, keep one emergency contact marked as primary, and rehearse the SOS flow once so it feels automatic under stress.';
    }

    if (location != null) {
      text =
          '$text\n\nLatest location snapshot: ${location.coordinateLabel}\nMap: ${location.mapUrl}';
    }

    return AssistantMessage(
      id: _uuid.v4(),
      role: AssistantRole.assistant,
      text: text,
      createdAt: DateTime.now(),
    );
  }
}
