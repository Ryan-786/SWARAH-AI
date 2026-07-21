import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/location_service.dart';
import '../services/map_service.dart';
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
          'Generate a Google Maps link and confirm the latest browser location snapshot before sharing it.',
      child: FutureBuilder(
        future: ref.read(locationServiceProvider).getCurrentLocation(),
        builder: (context, snapshot) {
          final location = snapshot.data;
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
            ],
          );
        },
      ),
    );
  }
}
