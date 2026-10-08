import 'location_point.dart';

/// Mirrors backend/app/models/affected_zone.py. An affected zone is a
/// polygon (ordered list of boundary points) plus a severity rating.
enum ZoneSeverity { severe, moderate, mild }

extension ZoneSeverityX on ZoneSeverity {
  String get label {
    switch (this) {
      case ZoneSeverity.severe:
        return 'Severe';
      case ZoneSeverity.moderate:
        return 'Moderate';
      case ZoneSeverity.mild:
        return 'Mild';
    }
  }
}

class AffectedZone {
  final String id;
  final String name;
  final List<LocationPoint> boundary;
  final ZoneSeverity severity;
  final String? notes;

  const AffectedZone({
    required this.id,
    required this.name,
    required this.boundary,
    required this.severity,
    this.notes,
  });

  factory AffectedZone.fromJson(Map<String, dynamic> json) => AffectedZone(
        id: json['id'] as String,
        name: json['name'] as String,
        boundary: (json['boundary'] as List)
            .map((p) => LocationPoint.fromJson(p as Map<String, dynamic>))
            .toList(),
        severity: ZoneSeverity.values.firstWhere(
          (s) => s.name == json['severity'],
          orElse: () => ZoneSeverity.moderate,
        ),
        notes: json['notes'] as String?,
      );
}
