class AdminNotification {
  final String id;
  final String type; // "user" | "ticket" | ...
  final String title;
  final String message;
  final DateTime? time;
  final Map<String, dynamic>? data;

  AdminNotification({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    this.time,
    this.data,
  });

  factory AdminNotification.fromJson(Map<String, dynamic> json) {
    DateTime? parsedTime;
    if (json['time'] != null) {
      parsedTime = DateTime.tryParse(json['time'].toString());
    } else if (json['createdAt'] != null) {
      parsedTime = DateTime.tryParse(json['createdAt'].toString());
    }

    return AdminNotification(
      id: json['id']?.toString() ?? json['_id']?.toString() ?? '',
      type: json['type']?.toString().toLowerCase() ?? 'general',
      title: json['title']?.toString() ?? 'Notification',
      message: json['message']?.toString() ?? '',
      time: parsedTime,
      data: json['data'] is Map<String, dynamic> ? json['data'] : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type,
      'title': title,
      'message': message,
      'time': time?.toIso8601String(),
      'data': data,
    };
  }
}
