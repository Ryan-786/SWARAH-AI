import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/voice/voice_controller.dart';
import '../widgets/app_page_scaffold.dart';
import '../widgets/app_primary_button.dart';
import '../widgets/app_secondary_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/glass_panel.dart';

class VoiceTrainingScreen extends ConsumerStatefulWidget {
  const VoiceTrainingScreen({super.key});

  static const routePath = '/voice-training';

  @override
  ConsumerState<VoiceTrainingScreen> createState() =>
      _VoiceTrainingScreenState();
}

class _VoiceTrainingScreenState extends ConsumerState<VoiceTrainingScreen> {
  final TextEditingController _verifyController = TextEditingController(
    text: 'Red Rose, keep me safe.',
  );

  @override
  void dispose() {
    _verifyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(voiceControllerProvider).valueOrNull;

    return AppPageScaffold(
      title: 'Voice Training',
      subtitle:
          'Verify the saved fingerprint once before you unlock the live monitoring dashboard.',
      child: GlassPanel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Threshold: ${((profile?.threshold ?? 0.82) * 100).toStringAsFixed(0)}%',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Repeat your phrase',
              controller: _verifyController,
              maxLines: 2,
              prefixIcon: Icons.mic_rounded,
            ),
            const SizedBox(height: 18),
            AppPrimaryButton(
              label: 'Verify Voice',
              icon: Icons.verified_user_rounded,
              onPressed: () async {
                final score = await ref
                    .read(voiceControllerProvider.notifier)
                    .verifyVoiceSample(_verifyController.text.trim());
                if (!context.mounted) {
                  return;
                }
                final matched = score >= (profile?.threshold ?? 0.82);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      matched
                          ? 'Voice verified at ${(score * 100).toStringAsFixed(0)}%.'
                          : 'Voice mismatch at ${(score * 100).toStringAsFixed(0)}%. Try again.',
                    ),
                  ),
                );
                if (matched) {
                  context.go('/home');
                }
              },
            ),
            const SizedBox(height: 12),
            AppSecondaryButton(
              label: 'Open Dashboard Anyway',
              icon: Icons.dashboard_rounded,
              onPressed: () => context.go('/home'),
            ),
          ],
        ),
      ),
    );
  }
}
