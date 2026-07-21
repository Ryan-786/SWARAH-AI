import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/assistant/assistant_controller.dart';
import '../widgets/app_page_scaffold.dart';
import '../widgets/app_primary_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/assistant_bubble.dart';
import '../widgets/glass_panel.dart';

class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});

  static const routePath = '/assistant';

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final messages =
        ref.watch(assistantControllerProvider).valueOrNull ?? const [];

    return AppPageScaffold(
      title: 'AI Assistant',
      subtitle:
          'Ask for quick safety guidance, trip prep tips, or nearby-help suggestions.',
      child: Column(
        children: [
          GlassPanel(
            child: Column(
              children: [
                for (final message in messages) ...[
                  AssistantBubble(message: message),
                  const SizedBox(height: 12),
                ],
              ],
            ),
          ),
          const SizedBox(height: 18),
          GlassPanel(
            child: Column(
              children: [
                AppTextField(
                  label: 'Ask Swarah AI',
                  controller: _controller,
                  maxLines: 3,
                  prefixIcon: Icons.chat_bubble_rounded,
                ),
                const SizedBox(height: 12),
                AppPrimaryButton(
                  label: 'Send',
                  icon: Icons.send_rounded,
                  onPressed: () async {
                    await ref
                        .read(assistantControllerProvider.notifier)
                        .sendMessage(_controller.text);
                    _controller.clear();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
