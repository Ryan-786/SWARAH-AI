import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import 'animated_gradient_background.dart';

class AppPageScaffold extends StatelessWidget {
  const AppPageScaffold({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.actions = const [],
    this.scrollable = true,
  });

  final Widget child;
  final String? title;
  final String? subtitle;
  final List<Widget> actions;
  final bool scrollable;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final subtleTextColor = isDark
        ? AppColors.softWhite.withValues(alpha: 0.72)
        : AppColors.mutedText;
    final content = scrollable
        ? SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
            child: child,
          )
        : Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            child: child,
          );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AnimatedGradientBackground(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Align(
                  alignment: Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxWidth: 1200,
                      minHeight: constraints.maxHeight,
                      maxHeight: constraints.maxHeight,
                    ),
                    child: Column(
                      children: [
                        if (title != null)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title!,
                                        style: Theme.of(context)
                                            .textTheme
                                            .headlineMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.w800,
                                            ),
                                      ),
                                      if (subtitle != null) ...[
                                        const SizedBox(height: 6),
                                        Text(
                                          subtitle!,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyLarge
                                              ?.copyWith(
                                                color: subtleTextColor,
                                              ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                if (actions.isNotEmpty) ...actions,
                              ],
                            ),
                          ),
                        Expanded(child: content),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
