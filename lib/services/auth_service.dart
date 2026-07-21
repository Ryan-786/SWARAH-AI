import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/auth_session.dart';

class AuthService {
  static const _sessionKey = 'auth_session';

  Future<AuthSession> signIn({
    required String displayName,
    required String email,
    required String provider,
  }) async {
    final session = AuthSession(
      userId: 'local-${DateTime.now().millisecondsSinceEpoch}',
      displayName: displayName.trim().isEmpty
          ? 'Swarah User'
          : displayName.trim(),
      email: email.trim().isEmpty ? 'user@swarah.app' : email.trim(),
      provider: provider,
      isAuthenticated: true,
      lastSeenAt: DateTime.now(),
      syncStatus: 'synced',
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, jsonEncode(session.toJson()));
    return session;
  }

  Future<AuthSession?> loadCurrentSession() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_sessionKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }

    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return AuthSession.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
  }
}
