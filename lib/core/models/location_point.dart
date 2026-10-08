// TEMP STUB — a slim location value type used across Member 4's map layers.
// Member 3 owns mobile/lib/models/location.dart (the full offline-DB model).
// Once that lands, either replace this file with an adapter around it, or
// have LocationPoint.fromModel(...) convert between the two.

class LocationPoint {
  final double latitude;
  final double longitude;
  final DateTime? timestamp;

  const LocationPoint({
    required this.latitude,
    required this.longitude,
    this.timestamp,
  });

  factory LocationPoint.fromJson(Map<String, dynamic> json) {
    return LocationPoint(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'latitude': latitude,
        'longitude': longitude,
        if (timestamp != null) 'timestamp': timestamp!.toIso8601String(),
      };

  @override
  String toString() => 'LocationPoint($latitude, $longitude)';
}
