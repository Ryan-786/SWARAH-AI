import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/location_snapshot.dart';
import '../models/risk_zone.dart';

final riskZoneServiceProvider = Provider<RiskZoneService>((ref) {
  return const RiskZoneService();
});

class RiskZoneService {
  const RiskZoneService();

  static const List<RiskZone> zones = [
    RiskZone(
      id: 'ahmedabad-bopal-south-corridor',
      name: 'Bopal South alert corridor',
      latitude: 22.94,
      longitude: 72.7343,
      radiusMeters: 1600,
      level: RiskLevel.red,
      reason:
          'Local safety watchlist area based on configured late-evening incident risk.',
      advice:
          'Stay alert, avoid isolated lanes, keep the app listening, and move toward a public well-lit route.',
    ),
    RiskZone(
      id: 'ahmedabad-station-night-belt',
      name: 'Station night movement belt',
      latitude: 23.0244,
      longitude: 72.6019,
      radiusMeters: 1200,
      level: RiskLevel.high,
      reason:
          'Busy transit area where crowding and late-night movement can increase personal-safety risk.',
      advice:
          'Keep trusted contacts informed, avoid empty side roads, and use main exits or verified transport.',
    ),
    RiskZone(
      id: 'ahmedabad-riverfront-low-crowd-patch',
      name: 'Low-crowd riverfront patch',
      latitude: 23.0281,
      longitude: 72.5714,
      radiusMeters: 900,
      level: RiskLevel.guarded,
      reason:
          'Configured caution zone for low-crowd hours and limited immediate assistance points.',
      advice:
          'Prefer busier paths, keep location sharing ready, and stay near visible public areas.',
    ),
  ];

  RiskZone? analyze(LocationSnapshot? location) {
    if (location == null) {
      return null;
    }

    RiskZone? nearestMatch;
    var nearestDistance = double.infinity;

    for (final zone in zones) {
      final distance = distanceMeters(
        location.latitude,
        location.longitude,
        zone.latitude,
        zone.longitude,
      );
      if (distance <= zone.radiusMeters && distance < nearestDistance) {
        nearestMatch = zone;
        nearestDistance = distance;
      }
    }

    return nearestMatch;
  }

  double distanceMeters(
    double startLatitude,
    double startLongitude,
    double endLatitude,
    double endLongitude,
  ) {
    const earthRadiusMeters = 6371000;
    final dLat = _degreesToRadians(endLatitude - startLatitude);
    final dLon = _degreesToRadians(endLongitude - startLongitude);
    final lat1 = _degreesToRadians(startLatitude);
    final lat2 = _degreesToRadians(endLatitude);

    final a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(lat1) * cos(lat2) * sin(dLon / 2) * sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return earthRadiusMeters * c;
  }

  double _degreesToRadians(double degrees) => degrees * pi / 180;
}
