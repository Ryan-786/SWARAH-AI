import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/constants/app_colors.dart';
import '../models/risk_zone.dart';
import '../services/location_service.dart';
import '../services/map_service.dart';
import '../services/risk_zone_service.dart';
import '../widgets/app_page_scaffold.dart';
import '../widgets/app_primary_button.dart';
import '../widgets/glass_panel.dart';
import '../widgets/section_title.dart';

class MapsScreen extends ConsumerWidget {
  const MapsScreen({super.key});

  static const routePath = '/maps';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppPageScaffold(
      title: 'Live Location',
      subtitle:
          'Check your location, nearby configured red areas, and safety-zone warnings.',
      child: FutureBuilder(
        future: ref.read(locationServiceProvider).getCurrentLocation(),
        builder: (context, snapshot) {
          final location = snapshot.data;
          final riskService = ref.read(riskZoneServiceProvider);
          final currentZone = riskService.analyze(location);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionTitle(
                title: 'Current map state',
                subtitle:
                    'If the browser denies location access, Swarah AI falls back to a generic Google Maps handoff.',
              ),
              const SizedBox(height: 18),
              GlassPanel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      location?.coordinateLabel ?? 'Location unavailable',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      location?.addressLabel ??
                          'Grant location access to fetch a live map snapshot.',
                    ),
                    const SizedBox(height: 18),
                    AppPrimaryButton(
                      label: 'Open Google Maps',
                      icon: Icons.map_rounded,
                      onPressed: () => ref
                          .read(mapServiceProvider)
                          .openUrl(
                            location?.mapUrl ??
                                ref
                                    .read(locationServiceProvider)
                                    .fallbackMapUrl(),
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              SectionTitle(
                title: currentZone == null
                    ? 'Risk area analysis'
                    : '${currentZone.level.label}: ${currentZone.name}',
                subtitle: currentZone == null
                    ? 'No configured red-zone warning was detected for the latest location.'
                    : currentZone.advice,
              ),
              if (currentZone != null) ...[
                const SizedBox(height: 18),
                GlassPanel(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        color: _colorForRisk(currentZone.level),
                        size: 32,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              currentZone.reason,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 8),
                            Text(currentZone.advice),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 22),
              const SectionTitle(
                title: 'Configured red-area regions',
                subtitle:
                    'Local warning geofences only. Replace with official police/open-data crime rates when available.',
              ),
              const SizedBox(height: 14),
              ...RiskZoneService.zones.map(
                (zone) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GlassPanel(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.location_on_rounded,
                          color: _colorForRisk(zone.level),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${zone.name} - ${zone.level.label}',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 6),
                              Text(zone.reason),
                              const SizedBox(height: 6),
                              Text(
                                'Radius: ${zone.radiusMeters.toStringAsFixed(0)}m',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Color _colorForRisk(RiskLevel level) {
    switch (level) {
      case RiskLevel.guarded:
        return AppColors.warning;
      case RiskLevel.high:
        return AppColors.clay;
      case RiskLevel.red:
        return AppColors.danger;
    }
  }
}
