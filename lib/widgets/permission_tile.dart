import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../models/app_permission.dart';
import 'glass_panel.dart';

class PermissionTile extends StatelessWidget {
  const PermissionTile({
    super.key,
    required this.permission,
    required this.onRequest,
  });

  final AppPermission permission;
  final VoidCallback onRequest;

  IconData _iconFor(PermissionCategory category) {
    switch (category) {
      case PermissionCategory.location:
        return Icons.location_on_rounded;
      case PermissionCategory.microphone:
        return Icons.mic_rounded;
      case PermissionCategory.notifications:
        return Icons.notifications_active_rounded;
      case PermissionCategory.backgroundService:
        return Icons.shield_moon_rounded;
      case PermissionCategory.contacts:
        return Icons.contact_phone_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark
        ? AppColors.softWhite.withValues(alpha: 0.68)
        : AppColors.mutedText;
    final color = permission.isGranted ? AppColors.success : AppColors.warning;

    return GlassPanel(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(_iconFor(permission.category), color: color),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  permission.title,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(permission.description),
                const SizedBox(height: 8),
                Text(
                  permission.helperText,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: mutedColor),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          FilledButton.tonal(
            onPressed: onRequest,
            child: Text(
              permission.isGranted
                  ? 'Granted'
                  : permission.webSupported
                  ? 'Grant'
                  : 'Guide',
            ),
          ),
        ],
      ),
    );
  }
}
