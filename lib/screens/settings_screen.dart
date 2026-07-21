import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/app_controller.dart';
import '../widgets/app_page_scaffold.dart';
import '../widgets/app_primary_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/glass_panel.dart';
import '../widgets/section_title.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  static const routePath = '/settings';

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final TextEditingController _keywordController = TextEditingController();
  final TextEditingController _policeController = TextEditingController();
  final TextEditingController _ambulanceController = TextEditingController();
  bool _seeded = false;

  @override
  void dispose() {
    _keywordController.dispose();
    _policeController.dispose();
    _ambulanceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = ref.watch(appControllerProvider).valueOrNull;
    if (appState != null && !_seeded) {
      _seeded = true;
      _keywordController.text = appState.emergencyKeyword;
      _policeController.text = appState.policeHotline;
      _ambulanceController.text = appState.ambulanceHotline;
    }

    return AppPageScaffold(
      title: 'Settings',
      subtitle:
          'Tune keyword sensitivity, theme, hotlines, and the parts of the experience that matter most to you.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle(
                  title: 'Detection preferences',
                  subtitle:
                      'Keyword choice and sensitivity shape how quickly the dashboard reacts.',
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Emergency keyword',
                  controller: _keywordController,
                  prefixIcon: Icons.record_voice_over_rounded,
                ),
                const SizedBox(height: 16),
                Text(
                  'Voice sensitivity ${(appState?.voiceSensitivity ?? 0.72).toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Slider(
                  value: appState?.voiceSensitivity ?? 0.72,
                  min: 0.3,
                  max: 1.0,
                  onChanged: (value) {
                    ref
                        .read(appControllerProvider.notifier)
                        .updateSensitivity(value);
                  },
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Dark mode'),
                  subtitle: const Text(
                    'Keep the premium night-safe look enabled by default.',
                  ),
                  value: appState?.darkModeEnabled ?? true,
                  onChanged: (value) {
                    ref.read(appControllerProvider.notifier).updateTheme(value);
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Browser notifications'),
                  subtitle: const Text(
                    'Receive web-safe safety alerts when the app prepares an emergency response.',
                  ),
                  value: appState?.notificationsEnabled ?? true,
                  onChanged: (value) {
                    ref
                        .read(appControllerProvider.notifier)
                        .updateNotifications(value);
                  },
                ),
                DropdownButtonFormField<String>(
                  value: appState?.selectedLanguage ?? 'English',
                  items: const [
                    DropdownMenuItem(value: 'English', child: Text('English')),
                    DropdownMenuItem(value: 'Hindi', child: Text('Hindi')),
                    DropdownMenuItem(value: 'Spanish', child: Text('Spanish')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      ref
                          .read(appControllerProvider.notifier)
                          .updateLanguage(value);
                    }
                  },
                  decoration: const InputDecoration(labelText: 'Language'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle(
                  title: 'Hotlines and dispatch',
                  subtitle:
                      'Keep the default police and ambulance numbers aligned with your region.',
                ),
                const SizedBox(height: 16),
                AppTextField(
                  label: 'Police hotline',
                  controller: _policeController,
                  prefixIcon: Icons.local_police_rounded,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                AppTextField(
                  label: 'Ambulance hotline',
                  controller: _ambulanceController,
                  prefixIcon: Icons.emergency_rounded,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                AppPrimaryButton(
                  label: 'Save Preferences',
                  onPressed: () async {
                    await ref
                        .read(appControllerProvider.notifier)
                        .updateKeyword(_keywordController.text);
                    await ref
                        .read(appControllerProvider.notifier)
                        .updateHotlines(
                          policeHotline: _policeController.text.trim(),
                          ambulanceHotline: _ambulanceController.text.trim(),
                        );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Preferences saved.')),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SectionTitle(
                  title: 'More tools',
                  subtitle:
                      'Voice retraining, profile details, and legal information stay close at hand.',
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: () => context.push('/voice-training'),
                      icon: const Icon(Icons.graphic_eq_rounded),
                      label: const Text('Voice Retraining'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => context.push('/profile'),
                      icon: const Icon(Icons.person_rounded),
                      label: const Text('Profile'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => context.push('/about'),
                      icon: const Icon(Icons.info_outline_rounded),
                      label: const Text('About'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: () => context.push('/privacy'),
                      icon: const Icon(Icons.privacy_tip_rounded),
                      label: const Text('Privacy'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
