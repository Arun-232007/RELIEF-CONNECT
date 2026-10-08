import 'location_point.dart';

/// Lightweight mirror of backend/app/models/hospital.py, scoped to what the
/// map layer needs. Member 2/3's canonical model should supersede this.
class Hospital {
  final String id;
  final String name;
  final LocationPoint location;
  final String? contactPhone;
  final bool hasEmergencyServices;
  final int? availableBeds;

  const Hospital({
    required this.id,
    required this.name,
    required this.location,
    this.contactPhone,
    this.hasEmergencyServices = true,
    this.availableBeds,
  });

  factory Hospital.fromJson(Map<String, dynamic> json) => Hospital(
        id: json['id'] as String,
        name: json['name'] as String,
        location: LocationPoint.fromJson(json['location'] as Map<String, dynamic>),
        contactPhone: json['contact_phone'] as String?,
        hasEmergencyServices: json['has_emergency_services'] as bool? ?? true,
        availableBeds: json['available_beds'] as int?,
      );
}
