import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_permission.dart';
import '../models/app_state.dart';
import '../models/emergency_event.dart';
import '../repository/settings_repository.dart';
import '../services/permission_service.dart';

final appControllerProvider = AsyncNotifierProvider<AppController, AppState>(
  AppController.new,
);

class AppController extends AsyncNotifier<AppState> {
  late final SettingsRepository _repository;
  late final PermissionService _permissionService;

  @override
  Future<AppState> build() async {
    _repository = ref.read(settingsRepositoryProvider);
    _permissionService = ref.read(permissionServiceProvider);

    final saved = await _repository.loadAppState();
    final hydratedPermissions = await _permissionService.bootstrapPermissions(
      cachedPermissions: saved.permissions,
    );
    final hydrated = saved.copyWith(permissions: hydratedPermissions);
    await _repository.saveAppState(hydrated);
    return hydrated;
  }

  Future<void> completeOnboarding() async {
    await _persist((current) => current.copyWith(onboardingCompleted: true));
  }

  Future<void> signInWithGoogle() async {
    await _persist(
      (current) => current.copyWith(
        isAuthenticated: true,
        displayName: 'Ava Sharma',
        email: 'ava@zyora.app',
        lastKnownStatus: 'Signed in with Google',
      ),
    );
  }

  Future<void> signInWithEmail({
    required String displayName,
    required String email,
  }) async {
    await _persist(
      (current) => current.copyWith(
        isAuthenticated: true,
        displayName: displayName,
        email: email,
        lastKnownStatus: 'Signed in with email',
      ),
    );
  }

  Future<void> enableBiometricLogin(bool enabled) async {
    await _persist(
      (current) => current.copyWith(isBiometricLoginEnabled: enabled),
    );
  }

  Future<void> setVoiceRegistered({
    required bool isRegistered,
    double? lastScore,
  }) async {
    await _persist(
      (current) => current.copyWith(
        voiceProfileRegistered: isRegistered,
        isOwnerVerified: isRegistered,
        lastVoiceMatchScore: lastScore ?? current.lastVoiceMatchScore,
        lastKnownStatus: isRegistered
            ? 'Owner voice fingerprint secured'
            : current.lastKnownStatus,
      ),
    );
  }

  Future<void> setOwnerVerified({
    required bool isVerified,
    required double score,
  }) async {
    await _persist(
      (current) => current.copyWith(
        isOwnerVerified: isVerified,
        lastVoiceMatchScore: score,
        lastKnownStatus: isVerified
            ? 'Owner voice verified'
            : 'Voice verification mismatch detected',
      ),
    );
  }

  Future<void> requestPermission(PermissionCategory category) async {
    final current = state.value ?? AppState.initial();
    final granted = await _permissionService.requestPermission(category);
    final updatedPermissions = current.permissions.map((permission) {
      if (permission.category == category) {
        return permission.copyWith(isGranted: granted);
      }
      return permission;
    }).toList();

    await _persist(
      (_) => current.copyWith(
        permissions: updatedPermissions,
        permissionsCompleted: updatedPermissions.every(
          (permission) => !permission.isRequired || permission.isGranted,
        ),
      ),
    );
  }

  Future<void> completePermissionsSetup() async {
    await _persist(
      (current) => current.copyWith(
        permissionsCompleted: current.allRequiredPermissionsGranted,
      ),
    );
  }

  Future<void> updateKeyword(String keyword) async {
    await _persist(
      (current) => current.copyWith(
        emergencyKeyword: keyword.trim().isEmpty
            ? current.emergencyKeyword
            : keyword.trim(),
      ),
    );
  }

  Future<void> updateTheme(bool darkModeEnabled) async {
    await _persist(
      (current) => current.copyWith(darkModeEnabled: darkModeEnabled),
    );
  }

  Future<void> updateLanguage(String language) async {
    await _persist((current) => current.copyWith(selectedLanguage: language));
  }

  Future<void> updateSensitivity(double sensitivity) async {
    await _persist(
      (current) => current.copyWith(voiceSensitivity: sensitivity),
    );
  }

  Future<void> updateHotlines({
    required String policeHotline,
    required String ambulanceHotline,
  }) async {
    await _persist(
      (current) => current.copyWith(
        policeHotline: policeHotline,
        ambulanceHotline: ambulanceHotline,
      ),
    );
  }

  Future<void> registerEmergency(EmergencyEvent event) async {
    await _persist(
      (current) => current.copyWith(
        totalSosTriggered: current.totalSosTriggered + 1,
        lastKnownStatus: event.actionLabel,
        lastEmergencyAt: event.occurredAt,
      ),
    );
  }

  Future<void> _persist(AppState Function(AppState current) transform) async {
    final current = state.value ?? AppState.initial();
    final updated = transform(current);
    state = AsyncData(updated);
    await _repository.saveAppState(updated);
  }
}
