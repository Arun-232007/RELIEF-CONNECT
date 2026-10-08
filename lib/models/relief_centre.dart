class ReliefCentre {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final int? capacity;
  final String? contactNumber;

  const ReliefCentre({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.capacity,
    this.contactNumber,
  });

  factory ReliefCentre.fromJson(Map<String, dynamic> json) {
    return ReliefCentre(
      id: json['id'] as String,
      name: json['name'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      capacity: json['capacity'] as int?,
      contactNumber: json['contact_number'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'capacity': capacity,
      'contact_number': contactNumber,
    };
  }
}