import 'package:flutter/material.dart';

import 'app_permission.dart';

class AppState {
  const AppState({
    required this.onboardingCompleted,
    required this.isAuthenticated,
    required this.permissionsCompleted,
    required this.voiceProfileRegistered,
    required this.isBiometricLoginEnabled,
    required this.isOwnerVerified,
    required this.darkModeEnabled,
    required this.backgroundProtectionEnabled,
    required this.notificationsEnabled,
    required this.displayName,
    required this.email,
    required this.emergencyKeyword,
    required this.selectedLanguage,
    required this.voiceSensitivity,
    required this.voiceMatchThreshold,
    required this.totalSosTriggered,
    required this.lastKnownStatus,
    required this.permissions,
    required this.policeHotline,
    required this.ambulanceHotline,
    this.lastEmergencyAt,
    this.lastVoiceMatchScore = 0,
  });

  final bool onboardingCompleted;
  final bool isAuthenticated;
  final bool permissionsCompleted;
  final bool voiceProfileRegistered;
  final bool isBiometricLoginEnabled;
  final bool isOwnerVerified;
  final bool darkModeEnabled;
  final bool backgroundProtectionEnabled;
  final bool notificationsEnabled;
  final String displayName;
  final String email;
  final String emergencyKeyword;
  final String selectedLanguage;
  final double voiceSensitivity;
  final double voiceMatchThreshold;
  final int totalSosTriggered;
  final String lastKnownStatus;
  final DateTime? lastEmergencyAt;
  final List<AppPermission> permissions;
  final String policeHotline;
  final String ambulanceHotline;
  final double lastVoiceMatchScore;

  bool get isSetupComplete =>
      onboardingCompleted &&
      isAuthenticated &&
      permissionsCompleted &&
      voiceProfileRegistered;

  bool get allRequiredPermissionsGranted {
    return permissions.every(
      (permission) => !permission.isRequired || permission.isGranted,
    );
  }

  ThemeMode get themeMode => darkModeEnabled ? ThemeMode.dark : ThemeMode.light;

  AppState copyWith({
    bool? onboardingCompleted,
    bool? isAuthenticated,
    bool? permissionsCompleted,
    bool? voiceProfileRegistered,
    bool? isBiometricLoginEnabled,
    bool? isOwnerVerified,
    bool? darkModeEnabled,
    bool? backgroundProtectionEnabled,
    bool? notificationsEnabled,
    String? displayName,
    String? email,
    String? emergencyKeyword,
    String? selectedLanguage,
    double? voiceSensitivity,
    double? voiceMatchThreshold,
    int? totalSosTriggered,
    String? lastKnownStatus,
    DateTime? lastEmergencyAt,
    List<AppPermission>? permissions,
    String? policeHotline,
    String? ambulanceHotline,
    double? lastVoiceMatchScore,
  }) {
    return AppState(
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      permissionsCompleted: permissionsCompleted ?? this.permissionsCompleted,
      voiceProfileRegistered:
          voiceProfileRegistered ?? this.voiceProfileRegistered,
      isBiometricLoginEnabled:
          isBiometricLoginEnabled ?? this.isBiometricLoginEnabled,
      isOwnerVerified: isOwnerVerified ?? this.isOwnerVerified,
      darkModeEnabled: darkModeEnabled ?? this.darkModeEnabled,
      backgroundProtectionEnabled:
          backgroundProtectionEnabled ?? this.backgroundProtectionEnabled,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      emergencyKeyword: emergencyKeyword ?? this.emergencyKeyword,
      selectedLanguage: selectedLanguage ?? this.selectedLanguage,
      voiceSensitivity: voiceSensitivity ?? this.voiceSensitivity,
      voiceMatchThreshold: voiceMatchThreshold ?? this.voiceMatchThreshold,
      totalSosTriggered: totalSosTriggered ?? this.totalSosTriggered,
      lastKnownStatus: lastKnownStatus ?? this.lastKnownStatus,
      lastEmergencyAt: lastEmergencyAt ?? this.lastEmergencyAt,
      permissions: permissions ?? this.permissions,
      policeHotline: policeHotline ?? this.policeHotline,
      ambulanceHotline: ambulanceHotline ?? this.ambulanceHotline,
      lastVoiceMatchScore: lastVoiceMatchScore ?? this.lastVoiceMatchScore,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'onboardingCompleted': onboardingCompleted,
      'isAuthenticated': isAuthenticated,
      'permissionsCompleted': permissionsCompleted,
      'voiceProfileRegistered': voiceProfileRegistered,
      'isBiometricLoginEnabled': isBiometricLoginEnabled,
      'isOwnerVerified': isOwnerVerified,
      'darkModeEnabled': darkModeEnabled,
      'backgroundProtectionEnabled': backgroundProtectionEnabled,
      'notificationsEnabled': notificationsEnabled,
      'displayName': displayName,
      'email': email,
      'emergencyKeyword': emergencyKeyword,
      'selectedLanguage': selectedLanguage,
      'voiceSensitivity': voiceSensitivity,
      'voiceMatchThreshold': voiceMatchThreshold,
      'totalSosTriggered': totalSosTriggered,
      'lastKnownStatus': lastKnownStatus,
      'lastEmergencyAt': lastEmergencyAt?.toIso8601String(),
      'permissions': permissions
          .map((permission) => permission.toJson())
          .toList(),
      'policeHotline': policeHotline,
      'ambulanceHotline': ambulanceHotline,
      'lastVoiceMatchScore': lastVoiceMatchScore,
    };
  }

  factory AppState.fromJson(Map<String, dynamic> json) {
    return AppState(
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
      isAuthenticated: json['isAuthenticated'] as bool? ?? false,
      permissionsCompleted: json['permissionsCompleted'] as bool? ?? false,
      voiceProfileRegistered: json['voiceProfileRegistered'] as bool? ?? false,
      isBiometricLoginEnabled:
          json['isBiometricLoginEnabled'] as bool? ?? false,
      isOwnerVerified: json['isOwnerVerified'] as bool? ?? false,
      darkModeEnabled: json['darkModeEnabled'] as bool? ?? true,
      backgroundProtectionEnabled:
          json['backgroundProtectionEnabled'] as bool? ?? false,
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      displayName: json['displayName'] as String? ?? 'Swarah User',
      email: json['email'] as String? ?? 'user@swarah.ai',
      emergencyKeyword: json['emergencyKeyword'] as String? ?? 'Help Me',
      selectedLanguage: json['selectedLanguage'] as String? ?? 'English',
      voiceSensitivity: (json['voiceSensitivity'] as num?)?.toDouble() ?? 0.72,
      voiceMatchThreshold:
          (json['voiceMatchThreshold'] as num?)?.toDouble() ?? 0.82,
      totalSosTriggered: json['totalSosTriggered'] as int? ?? 0,
      lastKnownStatus:
          json['lastKnownStatus'] as String? ?? 'Safety mode standing by',
      lastEmergencyAt: json['lastEmergencyAt'] == null
          ? null
          : DateTime.tryParse(json['lastEmergencyAt'] as String),
      permissions:
          (json['permissions'] as List<dynamic>?)
              ?.map(
                (item) => AppPermission.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ),
              )
              .toList() ??
          AppPermission.defaults(),
      policeHotline: json['policeHotline'] as String? ?? '112',
      ambulanceHotline: json['ambulanceHotline'] as String? ?? '102',
      lastVoiceMatchScore:
          (json['lastVoiceMatchScore'] as num?)?.toDouble() ?? 0,
    );
  }

  factory AppState.initial() {
    return AppState(
      onboardingCompleted: false,
      isAuthenticated: false,
      permissionsCompleted: false,
      voiceProfileRegistered: false,
      isBiometricLoginEnabled: false,
      isOwnerVerified: false,
      darkModeEnabled: false,
      backgroundProtectionEnabled: false,
      notificationsEnabled: true,
      displayName: 'Ava Sharma',
      email: 'ava@swarah.app',
      emergencyKeyword: 'Red Rose',
      selectedLanguage: 'English',
      voiceSensitivity: 0.72,
      voiceMatchThreshold: 0.82,
      totalSosTriggered: 0,
      lastKnownStatus: 'Safety mode standing by',
      lastEmergencyAt: null,
      permissions: AppPermission.defaults(),
      policeHotline: '112',
      ambulanceHotline: '102',
      lastVoiceMatchScore: 0,
    );
  }
}
