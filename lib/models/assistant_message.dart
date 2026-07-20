enum AssistantRole { user, assistant, system }

class AssistantMessage {
  const AssistantMessage({
    required this.id,
    required this.role,
    required this.text,
    required this.createdAt,
  });

  final String id;
  final AssistantRole role;
  final String text;
  final DateTime createdAt;
}
