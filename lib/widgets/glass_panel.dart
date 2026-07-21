import 'dart:ui';

import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

class GlassPanel extends StatelessWidget {
  const GlassPanel({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius = 28,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(
              color:
                  (theme.brightness == Brightness.dark
                          ? AppColors.sage
                          : AppColors.cocoa)
                      .withValues(
                        alpha: theme.brightness == Brightness.dark
                            ? 0.16
                            : 0.18,
                      ),
            ),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                (theme.brightness == Brightness.dark
                        ? AppColors.surfaceDark
                        : AppColors.cream)
                    .withValues(
                      alpha: theme.brightness == Brightness.dark ? 0.78 : 0.84,
                    ),
                (theme.brightness == Brightness.dark
                        ? AppColors.midnight
                        : AppColors.background)
                    .withValues(
                      alpha: theme.brightness == Brightness.dark ? 0.52 : 0.64,
                    ),
              ],
            ),
            boxShadow: [
              BoxShadow(
                blurRadius: 30,
                offset: const Offset(0, 16),
                color: AppColors.cocoa.withValues(
                  alpha: theme.brightness == Brightness.dark ? 0.24 : 0.10,
                ),
              ),
            ],
          ),
          child: Padding(
            padding: padding ?? const EdgeInsets.all(20),
            child: child,
          ),
        ),
      ),
    );
  }
}
