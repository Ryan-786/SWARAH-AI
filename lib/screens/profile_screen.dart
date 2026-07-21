import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_colors.dart';
import '../features/app_controller.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';
import '../widgets/app_page_scaffold.dart';
import '../widgets/glass_panel.dart';
import '../widgets/metric_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  static const routePath = '/profile';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark
        ? AppColors.softWhite.withValues(alpha: 0.72)
        : AppColors.mutedText;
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
                  appState?.displayName ?? 'Swarah User',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(appState?.email ?? 'user@swarah.ai'),
                const SizedBox(height: 12),
                Text(
                  'Location-ready | Notifications ${appState?.notificationsEnabled == true ? 'enabled' : 'disabled'}',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: mutedColor),
                ),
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
              const SizedBox(
                width: 220,
                child: MetricCard(
                  label: 'Location Ready',
                  value: 'On demand',
                  icon: Icons.location_on_rounded,
                ),
              ),
              SizedBox(
                width: 220,
                child: MetricCard(
                  label: 'Alerts',
                  value: appState?.notificationsEnabled == true
                      ? 'Enabled'
                      : 'Muted',
                  icon: Icons.notifications_active_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          FilledButton.tonalIcon(
            onPressed: () async {
              await ref
                  .read(notificationServiceProvider)
                  .showAlert(
                    title: 'Safety alert ready',
                    body:
                        'Your emergency dispatch plan is prepared and ready to share.',
                  );
              await ref.read(locationServiceProvider).getCurrentLocation();
            },
            icon: const Icon(Icons.security_rounded),
            label: const Text('Test safety handoff'),
          ),
        ],
      ),
    );
  }
}
