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

  static const _wrongRyanNumbers = {
    '917985895744',
    '18887917125',
    '17307931949',
  };
  static const _verifiedRyanNumber = '+917985898744';

  static const String _apiBaseUrl = String.fromEnvironment(
    'SWARAH_API_BASE_URL',
    defaultValue: 'http://127.0.0.1:8787',
  );

  Future<AiCallResult> sendEmergencyMessages({
    required EmergencyDispatchPlan plan,
    required List<EmergencyContact> contacts,
  }) async {
    if (contacts.isEmpty) {
      return const AiCallResult(
        sent: false,
        message: 'No emergency contacts available for message alert.',
      );
    }

    try {
      final response = await http
          .post(
            Uri.parse('$_apiBaseUrl/api/emergency-alert'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'eventId': plan.event.id,
              'message': plan.shareMessage,
              'mapUrl': plan.event.mapUrl,
              'locationLabel': plan.event.locationLabel,
              'contacts': _contactsPayload(contacts),
            }),
          )
          .timeout(const Duration(seconds: 12));

      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final ok = decoded['ok'] == true;
      if (!ok) {
        return AiCallResult(
          sent: false,
          message: decoded['error']?.toString() ?? 'Message alert failed.',
        );
      }

      final messages = decoded['messages'] as List<dynamic>? ?? const [];
      final dryRun = decoded['dryRun'] == true;
      return AiCallResult(
        sent: true,
        message: dryRun
            ? 'Emergency message dry run prepared for ${messages.length} contact(s).'
            : 'Emergency message sent to ${messages.length} contact(s).',
      );
    } catch (error) {
      return AiCallResult(
        sent: false,
        message: 'Message backend unavailable: $error',
      );
    }
  }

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
              'script': _callScript(plan),
              'mapUrl': plan.event.mapUrl,
              'locationLabel': plan.event.locationLabel,
              'contacts': _contactsPayload(contacts),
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

  List<Map<String, Object>> _contactsPayload(List<EmergencyContact> contacts) {
    return contacts
        .map(
          (contact) => {
            'name': contact.name,
            'phone': _verifiedPhone(contact.phone),
            'relationship': contact.relationship,
            'isPrimary': contact.isPrimary,
          },
        )
        .toList();
  }

  String _verifiedPhone(String phone) {
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    return _wrongRyanNumbers.contains(digits) ? _verifiedRyanNumber : phone;
  }

  String _callScript(EmergencyDispatchPlan plan) {
    final location = plan.event.locationLabel.trim().isEmpty
        ? 'their shared live location'
        : plan.event.locationLabel.trim();

    return 'This is an automated emergency call from Swarah AI. '
        'The user may need urgent help. '
        'Their current location is $location. '
        'Open this live map link for directions: ${plan.event.mapUrl}. '
        'Please contact them immediately or send help to this location.';
  }
}

class AiCallResult {
  const AiCallResult({required this.sent, required this.message});

  final bool sent;
  final String message;
}
