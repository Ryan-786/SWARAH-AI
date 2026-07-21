import 'package:flutter/material.dart';

import '../widgets/app_page_scaffold.dart';
import '../widgets/glass_panel.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const routePath = '/about';

  @override
  Widget build(BuildContext context) {
    return const AppPageScaffold(
      title: 'About Swarah AI',
      subtitle:
          'A premium women safety workspace designed for clarity under pressure.',
      child: GlassPanel(
        child: Text(
          'Swarah AI combines voice setup, SOS preparation, live location sharing, safety timers, history, and guidance into a polished Flutter Web experience. This build prioritizes clean architecture and web-safe fallbacks where browsers cannot match native emergency behaviors.',
        ),
      ),
    );
  }
}
