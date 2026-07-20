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
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.midnight,
                AppColors.primary.withValues(alpha: 0.95),
                AppColors.secondary.withValues(alpha: 0.85),
                const Color(0xFF090514),
              ],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Positioned(
                top: -70,
                right: -10 + offset,
                child: _GlowBubble(
                  diameter: 280,
                  color: AppColors.secondary.withValues(alpha: 0.28),
                ),
              ),
              Positioned(
                left: -60 + offset,
                bottom: -40,
                child: _GlowBubble(
                  diameter: 340,
                  color: AppColors.primary.withValues(alpha: 0.24),
                ),
              ),
              Positioned(
                top: 200 - offset,
                left: 120,
                child: _GlowBubble(
                  diameter: 180,
                  color: AppColors.accent.withValues(alpha: 0.16),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GlowBubble extends StatelessWidget {
  const _GlowBubble({required this.diameter, required this.color});

  final double diameter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
          boxShadow: [
            BoxShadow(blurRadius: 90, spreadRadius: 28, color: color),
          ],
        ),
      ),
    );
  }
}
