import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_colors.dart';
import '../features/app_controller.dart';
import '../widgets/app_page_scaffold.dart';
import '../widgets/app_primary_button.dart';
import '../widgets/app_secondary_button.dart';
import '../widgets/app_text_field.dart';
import '../widgets/glass_panel.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  static const routePath = '/login';

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final TextEditingController _nameController = TextEditingController(
    text: 'Ava Sharma',
  );
  final TextEditingController _emailController = TextEditingController(
    text: 'ava@swarah.app',
  );

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _goNext() async {
    if (mounted) {
      context.go('/permissions');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark
        ? AppColors.softWhite.withValues(alpha: 0.74)
        : AppColors.mutedText;

    return AppPageScaffold(
      scrollable: false,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 920;
              return Flex(
                direction: isWide ? Axis.horizontal : Axis.vertical,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: GlassPanel(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Sign in and finish setup',
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'The web version uses streamlined local sign-in flows so you can move quickly into permissions, voice training, and the live safety dashboard.',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(height: 1.6, color: mutedColor),
                          ),
                          const SizedBox(height: 24),
                          Wrap(
                            spacing: 12,
                            runSpacing: 12,
                            children: const [
                              _MiniBadge(label: 'Google'),
                              _MiniBadge(label: 'Email'),
                              _MiniBadge(label: 'Biometric Ready'),
                            ],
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
                          AppTextField(
                            label: 'Full name',
                            controller: _nameController,
                            prefixIcon: Icons.person_rounded,
                          ),
                          const SizedBox(height: 14),
                          AppTextField(
                            label: 'Email',
                            controller: _emailController,
                            prefixIcon: Icons.mail_rounded,
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 18),
                          AppPrimaryButton(
                            label: 'Continue with Email',
                            icon: Icons.arrow_forward_rounded,
                            onPressed: () async {
                              await ref
                                  .read(appControllerProvider.notifier)
                                  .signInWithEmail(
                                    displayName: _nameController.text.trim(),
                                    email: _emailController.text.trim(),
                                  );
                              await _goNext();
                            },
                          ),
                          const SizedBox(height: 12),
                          AppSecondaryButton(
                            label: 'Continue with Google',
                            icon: Icons.account_circle_rounded,
                            onPressed: () async {
                              await ref
                                  .read(appControllerProvider.notifier)
                                  .signInWithGoogle();
                              await _goNext();
                            },
                          ),
                          const SizedBox(height: 12),
                          AppSecondaryButton(
                            label: 'Enable Biometric Login',
                            icon: Icons.fingerprint_rounded,
                            onPressed: () async {
                              await ref
                                  .read(appControllerProvider.notifier)
                                  .enableBiometricLogin(true);
                              await ref
                                  .read(appControllerProvider.notifier)
                                  .signInWithGoogle();
                              await _goNext();
                            },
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

class _MiniBadge extends StatelessWidget {
  const _MiniBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: (isDark ? AppColors.sage : AppColors.olive).withValues(
          alpha: isDark ? 0.10 : 0.12,
        ),
      ),
      child: Text(label),
    );
  }
}
