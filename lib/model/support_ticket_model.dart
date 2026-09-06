class SupportTicketResponse {
  final bool success;
  final String message;
  final List<SupportTicket> data;
  final SupportPagination? pagination;

  SupportTicketResponse({
    required this.success,
    required this.message,
    required this.data,
    this.pagination,
  });

  factory SupportTicketResponse.fromJson(dynamic json) {
    List<SupportTicket> parsedTickets = [];

    if (json is List) {
      parsedTickets = json
          .map((e) => SupportTicket.fromJson(e is Map<String, dynamic> ? e : Map<String, dynamic>.from(e as Map)))
          .toList();
      return SupportTicketResponse(
        success: true,
        message: 'Support tickets fetched successfully',
        data: parsedTickets,
      );
    } else if (json is Map) {
      final map = Map<String, dynamic>.from(json);
      if (map['data'] is List) {
        parsedTickets = (map['data'] as List)
            .map((e) => SupportTicket.fromJson(e is Map<String, dynamic> ? e : Map<String, dynamic>.from(e as Map)))
            .toList();
      } else if (map['tickets'] is List) {
        parsedTickets = (map['tickets'] as List)
            .map((e) => SupportTicket.fromJson(e is Map<String, dynamic> ? e : Map<String, dynamic>.from(e as Map)))
            .toList();
      }

      SupportPagination? pageObj;
      if (map['pagination'] is Map) {
        pageObj = SupportPagination.fromJson(Map<String, dynamic>.from(map['pagination'] as Map));
      }

      return SupportTicketResponse(
        success: map['success'] == true || map['success'] == 'true',
        message: map['message']?.toString() ?? '',
        data: parsedTickets,
        pagination: pageObj,
      );
    }

    return SupportTicketResponse(
      success: false,
      message: '',
      data: [],
    );
  }
}

class SupportTicket {
  final String id;
  final String subject;
  final String description;
  final String category;
  final String priority;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final SupportUser user;
  final List<TicketResponse> responses;

  SupportTicket({
    required this.id,
    required this.subject,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    required this.user,
    this.responses = const [],
  });

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    List<TicketResponse> parsedResponses = [];
    if (json['responses'] is List) {
      parsedResponses = (json['responses'] as List)
          .map((e) => TicketResponse.fromJson(e is Map<String, dynamic> ? e : Map<String, dynamic>.from(e as Map)))
          .toList();
    }

    return SupportTicket(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      subject: json['subject']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? 'general',
      priority: json['priority']?.toString().toLowerCase() ?? 'medium',
      status: json['status']?.toString().toLowerCase() ?? 'open',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? DateTime.now(),
      user: SupportUser.fromJson(
        json['user'] is Map ? Map<String, dynamic>.from(json['user'] as Map) : {},
      ),
      responses: parsedResponses,
    );
  }
}

class SupportUser {
  final String id;
  final String name;
  final String email;
  final String role;

  SupportUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory SupportUser.fromJson(Map<String, dynamic> json) {
    return SupportUser(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['businessName']?.toString() ?? 'Unknown User',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'owner',
    );
  }
}

class TicketResponse {
  final String id;
  final String message;
  final SupportUser? sender;
  final String senderRole;
  final DateTime? timestamp;

  TicketResponse({
    this.id = '',
    required this.message,
    this.sender,
    required this.senderRole,
    this.timestamp,
  });

  factory TicketResponse.fromJson(Map<String, dynamic> json) {
    return TicketResponse(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      sender: json['sender'] != null
          ? SupportUser.fromJson(
              json['sender'] is Map
                  ? Map<String, dynamic>.from(json['sender'] as Map)
                  : {'_id': json['sender'].toString(), 'name': 'User'},
            )
          : null,
      senderRole: json['senderRole']?.toString() ?? json['role']?.toString() ?? 'admin',
      timestamp: json['timestamp'] != null
          ? DateTime.tryParse(json['timestamp'].toString())
          : (json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null),
    );
  }
}

class SupportPagination {
  final int page;
  final int limit;
  final int total;
  final int totalPages;

  SupportPagination({
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
  });

  factory SupportPagination.fromJson(Map<String, dynamic> json) {
    return SupportPagination(
      page: json['page'] is num ? (json['page'] as num).toInt() : (json['currentPage'] is num ? (json['currentPage'] as num).toInt() : 1),
      limit: json['limit'] is num ? (json['limit'] as num).toInt() : 20,
      total: json['total'] is num ? (json['total'] as num).toInt() : (json['totalItems'] is num ? (json['totalItems'] as num).toInt() : 0),
      totalPages: json['totalPages'] is num ? (json['totalPages'] as num).toInt() : 1,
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
    this.category = 'account',
    this.priority = 'medium',
  });

  Map<String, dynamic> toJson() {
    return {
      'subject': subject,
      'description': description,
      'category': category.isEmpty ? 'account' : category,
      'priority': priority.isEmpty ? 'medium' : priority,
    };
  }
}
