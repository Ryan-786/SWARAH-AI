import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../models/assistant_message.dart';

class AssistantBubble extends StatelessWidget {
  const AssistantBubble({super.key, required this.message});

  final AssistantMessage message;

  @override
  Widget build(BuildContext context) {
    final isUser = message.role == AssistantRole.user;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 640),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: isUser
              ? const LinearGradient(colors: [AppColors.olive, AppColors.cocoa])
              : LinearGradient(
                  colors: [
                    (isDark ? AppColors.surfaceDark : AppColors.cream)
                        .withValues(alpha: isDark ? 0.76 : 0.90),
                    (isDark ? AppColors.midnight : AppColors.background)
                        .withValues(alpha: isDark ? 0.52 : 0.72),
                  ],
                ),
          border: Border.all(
            color: (isDark ? AppColors.sage : AppColors.cocoa).withValues(
              alpha: isDark ? 0.18 : 0.14,
            ),
          ),
        ),
        child: Text(
          message.text,
          style: TextStyle(
            color: isUser
                ? AppColors.softWhite
                : isDark
                ? AppColors.softWhite
                : AppColors.textDark,
          ),
        ),
      ),
    );
  }
}
