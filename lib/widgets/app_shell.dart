import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_colors.dart';
import '../features/home/home_controller.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.child, required this.currentPath});

  final Widget child;
  final String currentPath;

  int _indexForPath() {
    if (currentPath.startsWith('/maps')) {
      return 1;
    }
    if (currentPath.startsWith('/contacts')) {
      return 2;
    }
    if (currentPath.startsWith('/history')) {
      return 3;
    }
    if (currentPath.startsWith('/assistant')) {
      return 4;
    }
    if (currentPath.startsWith('/settings')) {
      return 5;
    }
    return 0;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = _indexForPath();
    final isWide = MediaQuery.sizeOf(context).width >= 980;
    final monitor = ref.watch(homeControllerProvider);
    final isLocked = monitor.isLockdownActive;
    final destinations = const [
      ('Home', Icons.home_rounded, '/home'),
      ('Map', Icons.map_rounded, '/maps'),
      ('Contacts', Icons.contact_phone_rounded, '/contacts'),
      ('History', Icons.history_rounded, '/history'),
      ('Assistant', Icons.chat_bubble_rounded, '/assistant'),
      ('Settings', Icons.tune_rounded, '/settings'),
    ];

    void goToIndex(int selectedIndex) {
      if (isLocked) {
        return;
      }
      context.go(destinations[selectedIndex].$3);
    }

    Widget lockdownOverlay() {
      if (!isLocked) {
        return const SizedBox.shrink();
      }

      final isDark = Theme.of(context).brightness == Brightness.dark;
      final background = isDark
          ? AppColors.midnight.withValues(alpha: 0.92)
          : AppColors.olive.withValues(alpha: 0.92);

      return Positioned.fill(
        child: AbsorbPointer(
          absorbing: true,
          child: DecoratedBox(
            decoration: BoxDecoration(color: background),
            child: Center(
              child: Container(
                width: 360,
                margin: const EdgeInsets.all(24),
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: AppColors.cream.withValues(alpha: 0.96),
                  borderRadius: BorderRadius.circular(32),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.22),
                      blurRadius: 36,
                      offset: const Offset(0, 20),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.lock_clock_rounded,
                      size: 48,
                      color: AppColors.olive,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Emergency lockdown active',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: AppColors.textDark,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Swarah AI is sending help. The app controls are frozen so the emergency flow cannot be interrupted.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.mutedText,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      '${monitor.lockdownSeconds}s',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: AppColors.olive,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final page = isWide
        ? Row(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 0, 18),
                child: NavigationRail(
                  backgroundColor:
                      Theme.of(context).brightness == Brightness.dark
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
          )
        : child;

    return PopScope(
      canPop: !isLocked,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(children: [page, lockdownOverlay()]),
        bottomNavigationBar: isWide
            ? null
            : IgnorePointer(
                ignoring: isLocked,
                child: NavigationBar(
                  selectedIndex: index,
                  onDestinationSelected: goToIndex,
                  destinations: destinations
                      .map(
                        (item) => NavigationDestination(
                          icon: Icon(item.$2),
                          label: item.$1,
                        ),
                      )
                      .toList(),
                ),
              ),
      ),
    );
  }
}
