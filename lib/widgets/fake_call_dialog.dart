import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import 'app_primary_button.dart';
import 'app_secondary_button.dart';
import 'glass_panel.dart';

class FakeCallDialog extends StatelessWidget {
  const FakeCallDialog({
    super.key,
    required this.callerName,
    required this.onDismiss,
  });

  final String callerName;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark
        ? AppColors.softWhite.withValues(alpha: 0.72)
        : AppColors.mutedText;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(24),
      child: GlassPanel(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              const Icon(Icons.call_rounded, size: 48),
              const SizedBox(height: 18),
              Text(
                callerName,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Incoming secure fake call',
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(color: mutedColor),
              ),
              const SizedBox(height: 28),
              AppPrimaryButton(
                label: 'Answer',
                icon: Icons.call,
                onPressed: () {
                  Navigator.of(context).pop();
                  onDismiss();
                },
              ),
              const SizedBox(height: 12),
              AppSecondaryButton(
                label: 'Decline',
                icon: Icons.call_end_rounded,
                onPressed: () {
                  Navigator.of(context).pop();
                  onDismiss();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
