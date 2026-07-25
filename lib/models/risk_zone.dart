class RiskZone {
  const RiskZone({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.radiusMeters,
    required this.level,
    required this.reason,
    required this.advice,
  });

  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final double radiusMeters;
  final RiskLevel level;
  final String reason;
  final String advice;

  bool get isHighRisk => level == RiskLevel.high || level == RiskLevel.red;
}

enum RiskLevel {
  guarded,
  high,
  red;

  String get label {
    switch (this) {
      case RiskLevel.guarded:
        return 'Guarded area';
      case RiskLevel.high:
        return 'High-risk area';
      case RiskLevel.red:
        return 'Red area';
    }
  }
}
