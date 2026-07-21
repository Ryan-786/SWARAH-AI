enum EmergencySeverity {
  contacts,
  aiCall,
  police,
  ambulance,
  manual,
  timer,
  shake,
}

class EmergencyEvent {
  const EmergencyEvent({
    required this.id,
    required this.severity,
    required this.triggerSource,
    required this.actionLabel,
    required this.occurredAt,
    required this.status,
    required this.shareMessage,
    required this.locationLabel,
    required this.mapUrl,
    required this.notifiedPeople,
    this.audioReference,
  });

  final String id;
  final EmergencySeverity severity;
  final String triggerSource;
  final String actionLabel;
  final DateTime occurredAt;
  final String status;
  final String shareMessage;
  final String locationLabel;
  final String mapUrl;
  final List<String> notifiedPeople;
  final String? audioReference;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'severity': severity.name,
      'triggerSource': triggerSource,
      'actionLabel': actionLabel,
      'occurredAt': occurredAt.toIso8601String(),
      'status': status,
      'shareMessage': shareMessage,
      'locationLabel': locationLabel,
      'mapUrl': mapUrl,
      'notifiedPeople': notifiedPeople,
      'audioReference': audioReference,
    };
  }

  factory EmergencyEvent.fromJson(Map<String, dynamic> json) {
    return EmergencyEvent(
      id: json['id'] as String? ?? '',
      severity: EmergencySeverity.values.firstWhere(
        (value) => value.name == json['severity'],
        orElse: () => EmergencySeverity.manual,
      ),
      triggerSource: json['triggerSource'] as String? ?? '',
      actionLabel: json['actionLabel'] as String? ?? '',
      occurredAt:
          DateTime.tryParse(json['occurredAt'] as String? ?? '') ??
          DateTime.now(),
      status: json['status'] as String? ?? '',
      shareMessage: json['shareMessage'] as String? ?? '',
      locationLabel: json['locationLabel'] as String? ?? '',
      mapUrl: json['mapUrl'] as String? ?? '',
      notifiedPeople:
          (json['notifiedPeople'] as List<dynamic>?)
              ?.map((entry) => entry.toString())
              .toList() ??
          const [],
      audioReference: json['audioReference'] as String?,
    );
  }
}
