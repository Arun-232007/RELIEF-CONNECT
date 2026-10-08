class Notification {
  final String? id;
  final String title;
  final String body;
  final bool isRead;
  final DateTime? createdAt;

  const Notification({
    this.id,
    required this.title,
    required this.body,
    required this.isRead,
    this.createdAt,
  });

  factory Notification.fromJson(Map<String, dynamic> json) {
    return Notification(
      id: json['id'] as String?,
      title: json['title'] as String,
      body: json['body'] as String,
      isRead: json['is_read'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'title': title,
      'body': body,
      'is_read': isRead,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }
}