import '../core/enums/priority.dart';
import '../core/enums/request_status.dart';

class ReliefRequest {
  final String id;
  final String? reportedBy;
  final String category;
  final String? description;
  final double? latitude;
  final double? longitude;
  final String? pincode;
  final String? photoUrl;
  final RequestStatus status;
  final Priority urgency;
  final String source;
  final String? isDuplicateOf;
  final DateTime createdAt;
  final DateTime? syncedAt;

  const ReliefRequest({
    required this.id,
    this.reportedBy,
    required this.category,
    this.description,
    this.latitude,
    this.longitude,
    this.pincode,
    this.photoUrl,
    required this.status,
    required this.urgency,
    required this.source,
    this.isDuplicateOf,
    required this.createdAt,
    this.syncedAt,
  });

  factory ReliefRequest.fromJson(Map<String, dynamic> json) {
    return ReliefRequest(
      id: json['id'] as String,
      reportedBy: json['reported_by'] as String?,
      category: json['category'] as String,
      description: json['description'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
      pincode: json['pincode'] as String?,
      photoUrl: json['photo_url'] as String?,
      status: RequestStatus.values.firstWhere(
        (status) => status.value == json['status'],
      ),
      urgency: Priority.values.firstWhere(
        (priority) => priority.value == json['urgency'],
      ),
      source: json['source'] as String? ?? 'app',
      isDuplicateOf: json['is_duplicate_of'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      syncedAt: json['synced_at'] != null
          ? DateTime.parse(json['synced_at'] as String)
          : null,
    );
  }

  // Compatibility getters used by the shared UI modules.
  String get title => category.isEmpty ? 'Relief Request' : category[0].toUpperCase() + category.substring(1);
  String get type => title;
  String get requesterName => reportedBy ?? 'Unknown';
  Priority get priority => urgency;
  List<String> get photoUrls => photoUrl == null || photoUrl!.isEmpty ? const [] : [photoUrl!];

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reported_by': reportedBy,
      'category': category,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'pincode': pincode,
      'photo_url': photoUrl,
      'status': status.value,
      'urgency': urgency.value,
      'source': source,
      'is_duplicate_of': isDuplicateOf,
      'created_at': createdAt.toIso8601String(),
      'synced_at': syncedAt?.toIso8601String(),
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'category': category,
      'description': description,
      'latitude': latitude,
      'longitude': longitude,
      'pincode': pincode,
      'photo_url': photoUrl,
      'source': source,
    };
  }
}