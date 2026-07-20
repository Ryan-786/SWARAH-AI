import 'package:flutter/material.dart';

import '../models/assistant_message.dart';

class AssistantBubble extends StatelessWidget {
  const AssistantBubble({super.key, required this.message});

  final AssistantMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == AssistantRole.user;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 640),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: isUser
              ? const LinearGradient(
                  colors: [Color(0xFF7B2FF7), Color(0xFFF107A3)],
                )
              : LinearGradient(
                  colors: [
                    Colors.white.withValues(alpha: 0.12),
                    Colors.white.withValues(alpha: 0.06),
                  ],
                ),
          border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
        ),
        child: Text(message.text),
      ),
    );
  }
}
