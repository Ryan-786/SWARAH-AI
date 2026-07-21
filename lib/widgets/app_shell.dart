import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_colors.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child, required this.currentPath});

  final Widget child;
  final String currentPath;

  int _indexForPath() {
    if (currentPath.startsWith('/contacts')) {
      return 1;
    }
    if (currentPath.startsWith('/history')) {
      return 2;
    }
    if (currentPath.startsWith('/assistant')) {
      return 3;
    }
    if (currentPath.startsWith('/settings')) {
      return 4;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final index = _indexForPath();
    final isWide = MediaQuery.sizeOf(context).width >= 980;
    final destinations = const [
      ('Home', Icons.home_rounded, '/home'),
      ('Contacts', Icons.contact_phone_rounded, '/contacts'),
      ('History', Icons.history_rounded, '/history'),
      ('Assistant', Icons.chat_bubble_rounded, '/assistant'),
      ('Settings', Icons.tune_rounded, '/settings'),
    ];

    void goToIndex(int selectedIndex) {
      context.go(destinations[selectedIndex].$3);
    }

    if (isWide) {
      return Scaffold(
        backgroundColor: Colors.transparent,
        body: Row(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 0, 18),
              child: NavigationRail(
                backgroundColor: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.midnight.withValues(alpha: 0.72)
                    : AppColors.cream.withValues(alpha: 0.78),
                extended: true,
                minExtendedWidth: 210,
                selectedIndex: index,
                onDestinationSelected: goToIndex,
                destinations: destinations
                    .map(
                      (item) => NavigationRailDestination(
                        icon: Icon(item.$2),
                        label: Text(item.$1),
                      ),
                    )
                    .toList(),
              ),
            ),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: goToIndex,
        destinations: destinations
            .map(
              (item) =>
                  NavigationDestination(icon: Icon(item.$2), label: item.$1),
            )
            .toList(),
      ),
    );
  }
}
