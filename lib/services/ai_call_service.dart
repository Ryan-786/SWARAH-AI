import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;

import '../models/emergency_contact.dart';
import '../models/emergency_dispatch_plan.dart';

final aiCallServiceProvider = Provider<AiCallService>((ref) {
  return const AiCallService();
});

class AiCallService {
  const AiCallService();

  static const String _apiBaseUrl = String.fromEnvironment(
    'SWARAH_API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8787',
  );

  Future<AiCallResult> placeEmergencyCalls({
    required EmergencyDispatchPlan plan,
    required List<EmergencyContact> contacts,
  }) async {
    if (contacts.isEmpty) {
      return const AiCallResult(
        sent: false,
        message: 'No emergency contacts available for AI call.',
      );
    }

    try {
      final response = await http
          .post(
            Uri.parse('$_apiBaseUrl/api/ai-call'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'eventId': plan.event.id,
              'script': plan.shareMessage,
              'mapUrl': plan.event.mapUrl,
              'locationLabel': plan.event.locationLabel,
              'contacts': contacts
                  .map(
                    (contact) => {
                      'name': contact.name,
                      'phone': contact.phone,
                      'relationship': contact.relationship,
                      'isPrimary': contact.isPrimary,
                    },
                  )
                  .toList(),
            }),
          )
          .timeout(const Duration(seconds: 12));

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final ok = decoded['ok'] == true;
      if (!ok) {
        return AiCallResult(
          sent: false,
          message: decoded['error']?.toString() ?? 'AI call request failed.',
        );
      }

      final calls = decoded['calls'] as List<dynamic>? ?? const [];
      final dryRun = decoded['dryRun'] == true;
      return AiCallResult(
        sent: true,
        message: dryRun
            ? 'AI call dry run prepared for ${calls.length} contact(s).'
            : 'AI call sent to ${calls.length} contact(s).',
      );
    } catch (error) {
      return AiCallResult(
        sent: false,
        message: 'AI call backend unavailable: $error',
      );
    }
  }
}

class AiCallResult {
  const AiCallResult({required this.sent, required this.message});

  final bool sent;
  final String message;
}
