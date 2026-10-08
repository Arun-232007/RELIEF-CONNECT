import 'location_point.dart';

/// Lightweight mirror of backend/app/models/relief_centre.py, scoped to
/// what the map layer needs. Member 2/3's canonical model should supersede
/// this.
class ReliefCentre {
  final String id;
  final String name;
  final LocationPoint location;
  final List<String> resourcesAvailable;
  final String? contactPhone;

  const ReliefCentre({
    required this.id,
    required this.name,
    required this.location,
    this.resourcesAvailable = const [],
    this.contactPhone,
  });

  factory ReliefCentre.fromJson(Map<String, dynamic> json) => ReliefCentre(
        id: json['id'] as String,
        name: json['name'] as String,
        location: LocationPoint.fromJson(json['location'] as Map<String, dynamic>),
        resourcesAvailable:
            (json['resources_available'] as List?)?.cast<String>() ?? const [],
        contactPhone: json['contact_phone'] as String?,
      );
}
