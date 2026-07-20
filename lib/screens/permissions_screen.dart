import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/app_controller.dart';
import '../widgets/app_page_scaffold.dart';
import '../widgets/app_primary_button.dart';
import '../widgets/permission_tile.dart';
import '../widgets/section_title.dart';

class PermissionsScreen extends ConsumerWidget {
  const PermissionsScreen({super.key});

  static const routePath = '/permissions';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final appState = ref.watch(appControllerProvider).valueOrNull;
    final permissions = appState?.permissions ?? const [];

    return AppPageScaffold(
      title: 'Permission Setup',
      subtitle:
          'Grant the essentials first. The browser version explains where background monitoring differs from a mobile build.',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(
            title: 'Safety access',
            subtitle:
                'Location and microphone are the most important permissions for this build.',
          ),
          const SizedBox(height: 20),
          ...permissions.map(
            (permission) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: PermissionTile(
                permission: permission,
                onRequest: () async {
                  await ref
                      .read(appControllerProvider.notifier)
                      .requestPermission(permission.category);
                },
              ),
            ),
          ),
          const SizedBox(height: 18),
          AppPrimaryButton(
            label: 'Continue to Voice Registration',
            onPressed:
                appState != null && appState.allRequiredPermissionsGranted
                ? () async {
                    await ref
                        .read(appControllerProvider.notifier)
                        .completePermissionsSetup();
                    if (context.mounted) {
                      context.go('/voice-registration');
                    }
                  }
                : null,
          ),
        ],
      ),
    );
  }
}
