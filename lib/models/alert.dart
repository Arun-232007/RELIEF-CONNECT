class Alert {
  final String id;
  final String title;
  final String message;
  final String severity;
  final String? zone;
  final String publishedBy;
  final DateTime createdAt;

  const Alert({
    required this.id,
    required this.title,
    required this.message,
    required this.severity,
    this.zone,
    required this.publishedBy,
    required this.createdAt,
  });

  factory Alert.fromJson(Map<String, dynamic> json) {
    return Alert(
      id: json['id'] as String,
      title: json['title'] as String,
      message: json['message'] as String,
      severity: json['severity'] as String,
      zone: json['zone'] as String?,
      publishedBy: json['published_by'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'severity': severity,
      'zone': zone,
      'published_by': publishedBy,
      'created_at': createdAt.toIso8601String(),
    };
  }
}