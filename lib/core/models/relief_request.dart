// TEMP STUB — owned by Member 3 (mobile/lib/models/relief_request.dart) and
// backed by Member 2's backend/app/models/relief_request.py. Replace once
// the team's shared model is finalized on Day 1.

import '../enums/priority.dart';
import '../enums/request_status.dart';
import 'location_point.dart';

class ReliefRequest {
  final String id;
  final String title;
  final String description;
  final String requesterName;
  final String? requesterPhone;
  final LocationPoint location;
  final RequestStatus status;
  final Priority priority;
  final DateTime createdAt;
  final List<String> photoUrls;

  const ReliefRequest({
    required this.id,
    required this.title,
    required this.description,
    required this.requesterName,
    this.requesterPhone,
    required this.location,
    required this.status,
    required this.priority,
    required this.createdAt,
    this.photoUrls = const [],
  });

  factory ReliefRequest.fromJson(Map<String, dynamic> json) {
    return ReliefRequest(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      requesterName: json['requester_name'] as String? ?? 'Unknown',
      requesterPhone: json['requester_phone'] as String?,
      location: LocationPoint.fromJson(json['location'] as Map<String, dynamic>),
      status: RequestStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => RequestStatus.pending,
      ),
      priority: Priority.values.firstWhere(
        (p) => p.name == json['priority'],
        orElse: () => Priority.medium,
      ),
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
      photoUrls: (json['photo_urls'] as List?)?.cast<String>() ?? const [],
    );
  }
}
