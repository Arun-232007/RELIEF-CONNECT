class Assignment {
  final String id;
  final String requestId;
  final String volunteerId;
  final String status;
  final DateTime acceptedAt;
  final DateTime? completedAt;

  const Assignment({
    required this.id,
    required this.requestId,
    required this.volunteerId,
    required this.status,
    required this.acceptedAt,
    this.completedAt,
  });

  factory Assignment.fromJson(Map<String, dynamic> json) {
    return Assignment(
      id: json['id'] as String,
      requestId: json['request_id'] as String,
      volunteerId: json['volunteer_id'] as String,
      status: json['status'] as String,
      acceptedAt: DateTime.parse(json['accepted_at'] as String),
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'request_id': requestId,
      'volunteer_id': volunteerId,
      'status': status,
      'accepted_at': acceptedAt.toIso8601String(),
      'completed_at': completedAt?.toIso8601String(),
    };
  }
}