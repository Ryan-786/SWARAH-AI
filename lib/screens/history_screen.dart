import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/history/history_controller.dart';
import '../widgets/app_page_scaffold.dart';
import '../widgets/glass_panel.dart';
import '../widgets/history_card.dart';
import '../widgets/section_title.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  static const routePath = '/history';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(historyControllerProvider).valueOrNull ?? const [];

    return AppPageScaffold(
      title: 'Emergency History',
      subtitle:
          'Every dispatch plan, timer expiry, and escalation remains easy to audit.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: 'Recent activity',
            subtitle:
                'Each entry keeps its location label, recipients, and trigger source.',
          ),
          const SizedBox(height: 18),
          if (events.isEmpty)
            const GlassPanel(
              child: Text('No emergency events have been recorded yet.'),
            )
          else
            ...events.map(
              (event) => Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: HistoryCard(event: event),
              ),
            ),
        ],
      ),
    );
  }
}
