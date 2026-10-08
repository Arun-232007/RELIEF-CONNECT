import 'location_point.dart';

/// Lightweight mirror of backend/app/models/shelter.py, scoped to what the
/// map layer needs. Member 2/3's canonical model should supersede this.
class Shelter {
  final String id;
  final String name;
  final LocationPoint location;
  final int capacity;
  final int occupancy;
  final String? contactPhone;
  final bool isOperational;

  const Shelter({
    required this.id,
    required this.name,
    required this.location,
    this.capacity = 0,
    this.occupancy = 0,
    this.contactPhone,
    this.isOperational = true,
  });

  double get occupancyRatio => capacity == 0 ? 0 : occupancy / capacity;

  factory Shelter.fromJson(Map<String, dynamic> json) => Shelter(
        id: json['id'] as String,
        name: json['name'] as String,
        location: LocationPoint.fromJson(json['location'] as Map<String, dynamic>),
        capacity: json['capacity'] as int? ?? 0,
        occupancy: json['occupancy'] as int? ?? 0,
        contactPhone: json['contact_phone'] as String?,
        isOperational: json['is_operational'] as bool? ?? true,
      );
}
