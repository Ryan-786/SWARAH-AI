import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';

class AnimatedGradientBackground extends StatefulWidget {
  const AnimatedGradientBackground({super.key});

  @override
  State<AnimatedGradientBackground> createState() =>
      _AnimatedGradientBackgroundState();
}

class _AnimatedGradientBackgroundState extends State<AnimatedGradientBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final offset = _controller.value * 80;

        return DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.cream,
                AppColors.background,
                AppColors.sage,
                Color(0xFFE8D1B3),
              ],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                top: -120 + offset * 0.24,
                left: -40,
                right: -40,
                child: _AtmosphericBand(
                  height: 220,
                  colors: [
                    AppColors.olive.withValues(alpha: 0.18),
                    AppColors.sage.withValues(alpha: 0.08),
                  ],
                ),
              ),
              Positioned(
                left: -80,
                right: -80,
                bottom: -90 - offset * 0.2,
                child: _AtmosphericBand(
                  height: 260,
                  colors: [
                    AppColors.secondary.withValues(alpha: 0.20),
                    AppColors.clay.withValues(alpha: 0.10),
                  ],
                ),
              ),
              Positioned(
                top: 120 - offset * 0.12,
                right: -160,
                child: Transform.rotate(
                  angle: -0.18,
                  child: Container(
                    width: 520,
                    height: 760,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.cocoa.withValues(alpha: 0.08),
                          AppColors.clay.withValues(alpha: 0.12),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AtmosphericBand extends StatelessWidget {
  const _AtmosphericBand({required this.height, required this.colors});

  final double height;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors),
          borderRadius: BorderRadius.circular(48),
        ),
      ),
    );
  }
}
