import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/app_controller.dart';
import '../features/voice/voice_controller.dart';
import '../widgets/app_page_scaffold.dart';
import '../widgets/app_primary_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/glass_panel.dart';
import '../widgets/section_title.dart';

class VoiceRegistrationScreen extends ConsumerStatefulWidget {
  const VoiceRegistrationScreen({super.key});

  static const routePath = '/voice-registration';

  @override
  ConsumerState<VoiceRegistrationScreen> createState() =>
      _VoiceRegistrationScreenState();
}

class _VoiceRegistrationScreenState
    extends ConsumerState<VoiceRegistrationScreen> {
  final TextEditingController _sampleController = TextEditingController(
    text: 'Red Rose, keep me safe.',
  );

  @override
  void dispose() {
    _sampleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appControllerProvider).valueOrNull;
    final threshold = appState?.voiceMatchThreshold ?? 0.82;

    return AppPageScaffold(
      title: 'Owner Voice Registration',
      subtitle:
          'This web build stores an encrypted placeholder embedding. Swap it with a production speaker model when you add the real TFLite pipeline.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: 'Create your voice fingerprint',
            subtitle:
                'Use a phrase you can repeat consistently when you verify ownership later.',
          ),
          const SizedBox(height: 18),
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Verification threshold: ${(threshold * 100).toStringAsFixed(0)}%',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Sample phrase',
                  controller: _sampleController,
                  maxLines: 2,
                  prefixIcon: Icons.graphic_eq_rounded,
                ),
                const SizedBox(height: 18),
                AppPrimaryButton(
                  label: 'Generate Voice Fingerprint',
                  icon: Icons.security_rounded,
                  onPressed: () async {
                    await ref
                        .read(voiceControllerProvider.notifier)
                        .registerVoiceSample(
                          samplePhrase: _sampleController.text.trim(),
                          threshold: threshold,
                        );
                    if (context.mounted) {
                      context.go('/voice-training');
                    }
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
