class AuthSession {
  const AuthSession({
    required this.userId,
    required this.displayName,
    required this.email,
    required this.provider,
    required this.isAuthenticated,
    required this.lastSeenAt,
    required this.syncStatus,
  });

  final String userId;
  final String displayName;
  final String email;
  final String provider;
  final bool isAuthenticated;
  final DateTime lastSeenAt;
  final String syncStatus;

  AuthSession copyWith({
    String? userId,
    String? displayName,
    String? email,
    String? provider,
    bool? isAuthenticated,
    DateTime? lastSeenAt,
    String? syncStatus,
  }) {
    return AuthSession(
      userId: userId ?? this.userId,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      provider: provider ?? this.provider,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      lastSeenAt: lastSeenAt ?? this.lastSeenAt,
      syncStatus: syncStatus ?? this.syncStatus,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'displayName': displayName,
      'email': email,
      'provider': provider,
      'isAuthenticated': isAuthenticated,
      'lastSeenAt': lastSeenAt.toIso8601String(),
      'syncStatus': syncStatus,
    };
  }

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      userId: json['userId'] as String? ?? 'local-user',
      displayName: json['displayName'] as String? ?? 'Swarah User',
      email: json['email'] as String? ?? 'user@swarah.app',
      provider: json['provider'] as String? ?? 'local',
      isAuthenticated: json['isAuthenticated'] as bool? ?? false,
      lastSeenAt:
          DateTime.tryParse(json['lastSeenAt'] as String? ?? '') ??
          DateTime.now(),
      syncStatus: json['syncStatus'] as String? ?? 'pending',
    );
  }

  factory AuthSession.anonymous() {
    return AuthSession(
      userId: 'local-user',
      displayName: 'Swarah User',
      email: 'user@swarah.app',
      provider: 'local',
      isAuthenticated: false,
      lastSeenAt: DateTime.now(),
      syncStatus: 'pending',
    );
  }
}
