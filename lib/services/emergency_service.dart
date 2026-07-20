import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../core/constants/app_copy.dart';
import '../models/app_state.dart';
import '../models/emergency_contact.dart';
import '../models/emergency_dispatch_plan.dart';
import '../models/emergency_event.dart';
import '../services/location_service.dart';
import '../services/tts_service.dart';

final emergencyServiceProvider = Provider<EmergencyService>((ref) {
  final locationService = ref.watch(locationServiceProvider);
  final ttsService = ref.watch(ttsServiceProvider);
  return EmergencyService(
    locationService: locationService,
    ttsService: ttsService,
  );
});

class EmergencyService {
  EmergencyService({
    required LocationService locationService,
    required TtsService ttsService,
  }) : _locationService = locationService,
       _ttsService = ttsService;

  final LocationService _locationService;
  final TtsService _ttsService;
  final Uuid _uuid = const Uuid();

  Future<EmergencyDispatchPlan> createPlan({
    required EmergencySeverity severity,
    required String triggerSource,
    required AppState appState,
    required List<EmergencyContact> contacts,
  }) async {
    final snapshot = await _locationService.getCurrentLocation();
    final mapUrl = snapshot?.mapUrl ?? _locationService.fallbackMapUrl();
    final locationLabel = snapshot?.addressLabel ?? 'Location unavailable';
    final actionLabel = _actionLabelFor(severity);
    final notifiedPeople = _notifiedPeopleFor(severity, contacts, appState);
    final shareMessage = AppCopy.emergencyTemplate.replaceAll(
      '{mapUrl}',
      mapUrl,
    );

    final actions = <DispatchAction>[
      ..._contactActionsFor(severity, contacts, appState, shareMessage),
      DispatchAction(
        label: 'Open Live Map',
        url: mapUrl,
        description: 'Open the prepared Google Maps link in a new tab.',
      ),
    ];

    await _ttsService.speak(
      '$actionLabel prepared. Review the dispatch actions now.',
    );

    final event = EmergencyEvent(
      id: _uuid.v4(),
      severity: severity,
      triggerSource: triggerSource,
      actionLabel: actionLabel,
      occurredAt: DateTime.now(),
      status: 'Dispatch plan ready',
      shareMessage: shareMessage,
      locationLabel: locationLabel,
      mapUrl: mapUrl,
      notifiedPeople: notifiedPeople,
      audioReference:
          'web-recording-${DateTime.now().millisecondsSinceEpoch}.m4a',
    );

    return EmergencyDispatchPlan(
      event: event,
      actions: actions,
      shareMessage: shareMessage,
    );
  }

  String _actionLabelFor(EmergencySeverity severity) {
    switch (severity) {
      case EmergencySeverity.contacts:
        return 'Emergency contacts alert';
      case EmergencySeverity.police:
        return 'Police dispatch escalation';
      case EmergencySeverity.ambulance:
        return 'Ambulance dispatch escalation';
      case EmergencySeverity.manual:
        return 'Manual SOS dispatch';
      case EmergencySeverity.timer:
        return 'Safety timer expiry dispatch';
      case EmergencySeverity.shake:
        return 'Shake trigger dispatch';
    }
  }

  List<String> _notifiedPeopleFor(
    EmergencySeverity severity,
    List<EmergencyContact> contacts,
    AppState appState,
  ) {
    switch (severity) {
      case EmergencySeverity.contacts:
      case EmergencySeverity.manual:
      case EmergencySeverity.timer:
      case EmergencySeverity.shake:
        return contacts.map((contact) => contact.name).toList();
      case EmergencySeverity.police:
        return [
          'Police Hotline ${appState.policeHotline}',
          ...contacts.map((contact) => contact.name),
        ];
      case EmergencySeverity.ambulance:
        return [
          'Ambulance Hotline ${appState.ambulanceHotline}',
          ...contacts.map((contact) => contact.name),
        ];
    }
  }

  List<DispatchAction> _contactActionsFor(
    EmergencySeverity severity,
    List<EmergencyContact> contacts,
    AppState appState,
    String shareMessage,
  ) {
    final actions = <DispatchAction>[];

    if (severity == EmergencySeverity.police) {
      actions.add(
        DispatchAction(
          label: 'Call Police',
          url: 'tel:${appState.policeHotline}',
          description: 'Open the default phone app with the police hotline.',
        ),
      );
    }

    if (severity == EmergencySeverity.ambulance) {
      actions.add(
        DispatchAction(
          label: 'Call Ambulance',
          url: 'tel:${appState.ambulanceHotline}',
          description: 'Open the default phone app with the ambulance hotline.',
        ),
      );
    }

    for (final contact in contacts) {
      actions.add(
        DispatchAction(
          label: 'Call ${contact.name}',
          url: 'tel:${contact.phone}',
          description:
              'Start a direct call to ${contact.relationship.toLowerCase()}.',
        ),
      );
      actions.add(
        DispatchAction(
          label: 'Message ${contact.name}',
          url: 'sms:${contact.phone}?body=${Uri.encodeComponent(shareMessage)}',
          description:
              'Open a prefilled emergency message for ${contact.name}.',
        ),
      );
    }

    return actions;
  }
}
