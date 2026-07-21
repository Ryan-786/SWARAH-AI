import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../core/utils/date_time_formatter.dart';
import '../models/emergency_event.dart';
import 'glass_panel.dart';

class HistoryCard extends StatelessWidget {
  const HistoryCard({super.key, required this.event});

  final EmergencyEvent event;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark
        ? AppColors.softWhite.withValues(alpha: 0.68)
        : AppColors.mutedText;

    return GlassPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  event.actionLabel,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                DateTimeFormatter.full(event.occurredAt),
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: mutedColor),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(event.status),
          const SizedBox(height: 10),
          Text(
            event.locationLabel,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(color: mutedColor),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: event.notifiedPeople
                .map(
                  (person) => Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      color: (isDark ? AppColors.sage : AppColors.olive)
                          .withValues(alpha: isDark ? 0.12 : 0.10),
                    ),
                    child: Text(person),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
