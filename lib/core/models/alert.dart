import 'location_point.dart';

/// Mirrors backend/app/models/alert.py + schemas/alert.py.
enum AlertSeverity { info, warning, severe, critical }

extension AlertSeverityX on AlertSeverity {
  String get label {
    switch (this) {
      case AlertSeverity.info:
        return 'Info';
      case AlertSeverity.warning:
        return 'Warning';
      case AlertSeverity.severe:
        return 'Severe';
      case AlertSeverity.critical:
        return 'Critical';
    }
  }
}

class DisasterAlert {
  final String id;
  final String title;
  final String message;
  final AlertSeverity severity;
  final LocationPoint? location;
  final DateTime createdAt;
  final DateTime? expiresAt;
  final bool isRead;

  const DisasterAlert({
    required this.id,
    required this.title,
    required this.message,
    required this.severity,
    this.location,
    required this.createdAt,
    this.expiresAt,
    this.isRead = false,
  });

  bool get isExpired =>
      expiresAt != null && expiresAt!.isBefore(DateTime.now());

  DisasterAlert copyWith({bool? isRead}) => DisasterAlert(
        id: id,
        title: title,
        message: message,
        severity: severity,
        location: location,
        createdAt: createdAt,
        expiresAt: expiresAt,
        isRead: isRead ?? this.isRead,
      );

  factory DisasterAlert.fromJson(Map<String, dynamic> json) => DisasterAlert(
        id: json['id'] as String,
        title: json['title'] as String,
        message: json['message'] as String? ?? '',
        severity: AlertSeverity.values.firstWhere(
          (s) => s.name == json['severity'],
          orElse: () => AlertSeverity.info,
        ),
        location: json['location'] != null
            ? LocationPoint.fromJson(json['location'] as Map<String, dynamic>)
            : null,
        createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
            DateTime.now(),
        expiresAt: json['expires_at'] != null
            ? DateTime.tryParse(json['expires_at'] as String)
            : null,
        isRead: json['is_read'] as bool? ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'message': message,
        'severity': severity.name,
        if (location != null) 'location': location!.toJson(),
        'created_at': createdAt.toIso8601String(),
        if (expiresAt != null) 'expires_at': expiresAt!.toIso8601String(),
        'is_read': isRead,
      };
}
