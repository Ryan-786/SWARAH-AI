import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

import '../core/constants/app_assets.dart';
import '../core/constants/app_copy.dart';
import '../features/app_controller.dart';
import '../widgets/app_page_scaffold.dart';
import '../widgets/glass_panel.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  static const routePath = '/splash';

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 1300), _navigate);
  }

  Future<void> _navigate() async {
    if (_navigated || !mounted) {
      return;
    }

    final appState = ref.read(appControllerProvider).valueOrNull;
    if (appState == null) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      return _navigate();
    }

    _navigated = true;
    if (!appState.onboardingCompleted) {
      context.go('/onboarding');
      return;
    }
    if (!appState.isAuthenticated) {
      context.go('/login');
      return;
    }
    if (!appState.permissionsCompleted) {
      context.go('/permissions');
      return;
    }
    if (!appState.voiceProfileRegistered) {
      context.go('/voice-registration');
      return;
    }
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    return AppPageScaffold(
      scrollable: false,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 520),
          child: GlassPanel(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(width: 180, height: 180, child: LottieAssetBox()),
                  SizedBox(height: 18),
                  Text(
                    AppCopy.appName,
                    style: TextStyle(fontSize: 34, fontWeight: FontWeight.w900),
                  ),
                  SizedBox(height: 8),
                  Text(AppCopy.appTagline, textAlign: TextAlign.center),
                  SizedBox(height: 24),
                  CircularProgressIndicator(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LottieAssetBox extends StatelessWidget {
  const LottieAssetBox({super.key});

  @override
  Widget build(BuildContext context) {
    return Lottie.asset(AppAssets.pulseOrb, repeat: true);
  }
}
