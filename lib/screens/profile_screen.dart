import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/app_controller.dart';
import '../widgets/app_page_scaffold.dart';
import '../widgets/glass_panel.dart';
import '../widgets/metric_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const routePath = '/profile';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(appControllerProvider).valueOrNull;

    return AppPageScaffold(
      title: 'Profile',
      subtitle:
          'A quick view of who is signed in, how voice verification is behaving, and whether the account is fully protected.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GlassPanel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  appState?.displayName ?? 'Zyora User',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(appState?.email ?? 'user@zyora.ai'),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 14,
            runSpacing: 14,
            children: [
              SizedBox(
                width: 220,
                child: MetricCard(
                  label: 'Biometric Login',
                  value: appState?.isBiometricLoginEnabled == true
                      ? 'Enabled'
                      : 'Disabled',
                  icon: Icons.fingerprint_rounded,
                ),
              ),
              SizedBox(
                width: 220,
                child: MetricCard(
                  label: 'Voice Registered',
                  value: appState?.voiceProfileRegistered == true
                      ? 'Yes'
                      : 'No',
                  icon: Icons.graphic_eq_rounded,
                ),
              ),
              SizedBox(
                width: 220,
                child: MetricCard(
                  label: 'Owner Verified',
                  value: appState?.isOwnerVerified == true
                      ? 'Verified'
                      : 'Pending',
                  icon: Icons.verified_user_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
