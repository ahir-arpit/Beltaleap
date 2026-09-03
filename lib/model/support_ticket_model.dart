class SupportTicket {
  final String id;
  final String subject;
  final String description;
  final String category;
  final String priority;
  final String status;
  final dynamic user;
  final dynamic business;
  final String role;
  final List<TicketResponse> responses;
  final DateTime? createdAt;

  SupportTicket({
    required this.id,
    required this.subject,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    this.user,
    this.business,
    required this.role,
    required this.responses,
    this.createdAt,
  });

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    return SupportTicket(
      id: json['_id'] ?? json['id'] ?? '',
      subject: json['subject'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? 'general',
      priority: json['priority'] ?? 'medium',
      status: json['status'] ?? 'open',
      user: json['user'],
      business: json['business'],
      role: json['role'] ?? 'owner',
      responses: (json['responses'] as List? ?? [])
          .map((e) => TicketResponse.fromJson(e is Map<String, dynamic> ? e : {}))
          .toList(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}

class TicketResponse {
  final String message;
  final TicketSender? sender;
  final String senderRole;
  final DateTime? timestamp;

  TicketResponse({
    required this.message,
    this.sender,
    required this.senderRole,
    this.timestamp,
  });

  factory TicketResponse.fromJson(Map<String, dynamic> json) {
    return TicketResponse(
      message: json['message'] ?? '',
      sender: json['sender'] != null
          ? TicketSender.fromJson(json['sender'] is Map<String, dynamic>
              ? json['sender']
              : {'_id': json['sender'].toString(), 'name': 'User'})
          : null,
      senderRole: json['senderRole'] ?? 'user',
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'].toString())
          : null,
    );
  }
}

class TicketSender {
  final String id;
  final String name;

  TicketSender({
    required this.id,
    required this.name,
  });

  factory TicketSender.fromJson(Map<String, dynamic> json) {
    return TicketSender(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? json['businessName'] ?? 'User',
    );
  }
}

class CreateTicketRequest {
  final String subject;
  final String description;
  final String category;
  final String priority;

  CreateTicketRequest({
    required this.subject,
    required this.description,
    this.category = 'general',
    this.priority = 'medium',
  });

  Map<String, dynamic> toJson() {
    return {
      'subject': subject,
      'description': description,
      'category': category.isEmpty ? 'general' : category,
      'priority': priority.isEmpty ? 'medium' : priority,
    };
  }
}
