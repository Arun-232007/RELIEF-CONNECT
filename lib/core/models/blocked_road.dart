import 'location_point.dart';

/// Mirrors backend/app/models/blocked_road.py. A blocked road is a
/// polyline (ordered list of points) plus a reason and report time.
class BlockedRoad {
  final String id;
  final List<LocationPoint> points;
  final String reason;
  final DateTime reportedAt;
  final bool verified;

  const BlockedRoad({
    required this.id,
    required this.points,
    required this.reason,
    required this.reportedAt,
    this.verified = false,
  });

  factory BlockedRoad.fromJson(Map<String, dynamic> json) => BlockedRoad(
        id: json['id'] as String,
        points: (json['points'] as List)
            .map((p) => LocationPoint.fromJson(p as Map<String, dynamic>))
            .toList(),
        reason: json['reason'] as String? ?? 'Reported blocked',
        reportedAt: DateTime.tryParse(json['reported_at'] as String? ?? '') ??
            DateTime.now(),
        verified: json['verified'] as bool? ?? false,
      );
}
