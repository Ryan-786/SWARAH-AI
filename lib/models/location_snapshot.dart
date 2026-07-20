class LocationSnapshot {
  const LocationSnapshot({
    required this.latitude,
    required this.longitude,
    required this.addressLabel,
    required this.accuracy,
    required this.acquiredAt,
  });

  final double latitude;
  final double longitude;
  final double accuracy;
  final String addressLabel;
  final DateTime acquiredAt;

  String get mapUrl => 'https://maps.google.com/?q=$latitude,$longitude';

  String get coordinateLabel =>
      'Lat ${latitude.toStringAsFixed(5)}, Lng ${longitude.toStringAsFixed(5)}';
}
