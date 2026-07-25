import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../screens/about_screen.dart';
import '../../screens/assistant_screen.dart';
import '../../screens/emergency_contacts_screen.dart';
import '../../screens/history_screen.dart';
import '../../screens/home_screen.dart';
import '../../screens/login_screen.dart';
import '../../screens/maps_screen.dart';
import '../../screens/onboarding_screen.dart';
import '../../screens/permissions_screen.dart';
import '../../screens/privacy_policy_screen.dart';
import '../../screens/profile_screen.dart';
import '../../screens/settings_screen.dart';
import '../../screens/splash_screen.dart';
import '../../screens/voice_registration_screen.dart';
import '../../screens/voice_training_screen.dart';
import '../../widgets/app_shell.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: SplashScreen.routePath,
    routes: [
      GoRoute(
        path: SplashScreen.routePath,
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: OnboardingScreen.routePath,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: LoginScreen.routePath,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: PermissionsScreen.routePath,
        builder: (context, state) => const PermissionsScreen(),
      ),
      GoRoute(
        path: VoiceRegistrationScreen.routePath,
        builder: (context, state) => const VoiceRegistrationScreen(),
      ),
      GoRoute(
        path: VoiceTrainingScreen.routePath,
        builder: (context, state) => const VoiceTrainingScreen(),
      ),
      GoRoute(
        path: ProfileScreen.routePath,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: AboutScreen.routePath,
        builder: (context, state) => const AboutScreen(),
      ),
      GoRoute(
        path: PrivacyPolicyScreen.routePath,
        builder: (context, state) => const PrivacyPolicyScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) {
          return AppShell(currentPath: state.uri.path, child: child);
        },
        routes: [
          GoRoute(
            path: HomeScreen.routePath,
            builder: (context, state) => const HomeScreen(),
          ),
          GoRoute(
            path: MapsScreen.routePath,
            builder: (context, state) => const MapsScreen(),
          ),
          GoRoute(
            path: EmergencyContactsScreen.routePath,
            builder: (context, state) => const EmergencyContactsScreen(),
          ),
          GoRoute(
            path: HistoryScreen.routePath,
            builder: (context, state) => const HistoryScreen(),
          ),
          GoRoute(
            path: AssistantScreen.routePath,
            builder: (context, state) => const AssistantScreen(),
          ),
          GoRoute(
            path: SettingsScreen.routePath,
            builder: (context, state) => const SettingsScreen(),
          ),
        ],
      ),
    ],
  );
});
