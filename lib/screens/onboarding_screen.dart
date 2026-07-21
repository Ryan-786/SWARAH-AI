import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lottie/lottie.dart';

import '../core/constants/app_assets.dart';
import '../core/constants/app_colors.dart';
import '../features/app_controller.dart';
import '../widgets/app_page_scaffold.dart';
import '../widgets/app_primary_button.dart';
import '../widgets/app_secondary_button.dart';
import '../widgets/glass_panel.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  static const routePath = '/onboarding';

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<({String title, String body})> _pages = const [
    (
      title: 'Voice-first protection',
      body:
          'Train an owner voice fingerprint, pick a custom safety keyword, and keep your SOS workflow one phrase away.',
    ),
    (
      title: 'Live location under pressure',
      body:
          'Prepare Google Maps links, contact actions, safety timers, and emergency history from one premium command center.',
    ),
    (
      title: 'Web-safe fallback design',
      body:
          'When browsers cannot place calls silently, Swarah AI prepares every urgent action instantly so you lose less time.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(appControllerProvider.notifier).completeOnboarding();
    if (mounted) {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark
        ? AppColors.softWhite.withValues(alpha: 0.76)
        : AppColors.mutedText;
    final quietAccent = isDark
        ? AppColors.sage.withValues(alpha: 0.26)
        : AppColors.olive.withValues(alpha: 0.18);
    final activeDot = isDark ? AppColors.sage : AppColors.olive;

    return AppPageScaffold(
      scrollable: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 900;
              return Flex(
                direction: isWide ? Axis.horizontal : Axis.vertical,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: GlassPanel(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 220,
                            height: 220,
                            child: Lottie.asset(
                              AppAssets.pulseOrb,
                              repeat: true,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'Calm, premium safety design',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineSmall
                                ?.copyWith(fontWeight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 20, height: 20),
                  Expanded(
                    child: GlassPanel(
                      child: Column(
                        children: [
                          Expanded(
                            child: PageView.builder(
                              controller: _pageController,
                              itemCount: _pages.length,
                              onPageChanged: (value) =>
                                  setState(() => _currentPage = value),
                              itemBuilder: (context, index) {
                                final page = _pages[index];
                                return Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '0${index + 1}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .displaySmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w900,
                                            color: quietAccent,
                                          ),
                                    ),
                                    const SizedBox(height: 18),
                                    Text(
                                      page.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineSmall
                                          ?.copyWith(
                                            fontWeight: FontWeight.w900,
                                          ),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      page.body,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.copyWith(
                                            height: 1.6,
                                            color: mutedColor,
                                          ),
                                    ),
                                  ],
                                );
                              },
                            ),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: List.generate(
                              _pages.length,
                              (index) => AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                width: _currentPage == index ? 28 : 10,
                                height: 10,
                                margin: const EdgeInsets.only(right: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(999),
                                  color: _currentPage == index
                                      ? activeDot
                                      : quietAccent,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          if (_currentPage < _pages.length - 1)
                            Row(
                              children: [
                                Expanded(
                                  child: AppSecondaryButton(
                                    label: 'Skip',
                                    onPressed: _finish,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: AppPrimaryButton(
                                    label: 'Next',
                                    onPressed: () {
                                      _pageController.nextPage(
                                        duration: const Duration(
                                          milliseconds: 350,
                                        ),
                                        curve: Curves.easeOutCubic,
                                      );
                                    },
                                  ),
                                ),
                              ],
                            )
                          else
                            AppPrimaryButton(
                              label: 'Start Setup',
                              onPressed: _finish,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
