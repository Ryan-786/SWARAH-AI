import 'package:flutter/material.dart';

import '../widgets/app_page_scaffold.dart';
import '../widgets/glass_panel.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  static const routePath = '/privacy';

  @override
  Widget build(BuildContext context) {
    return const AppPageScaffold(
      title: 'Privacy Policy',
      subtitle:
          'Clear handling notes for contacts, settings, and voice placeholders.',
      child: GlassPanel(
        child: Text(
          'Swarah AI stores local preferences, emergency contacts, history, and a placeholder voice embedding in browser-backed local storage through Hive. No raw passwords are stored. The web build does not upload recordings or personal data unless you connect it to your own backend services.',
        ),
      ),
    );
  }
}
