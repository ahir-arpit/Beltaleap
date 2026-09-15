class TicketUser {
  final String id;
  final String name;
  final String email;
  final String role;

  TicketUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory TicketUser.fromJson(Map<String, dynamic> json) {
    return TicketUser(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['businessName']?.toString() ?? 'User',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'email': email,
      'role': role,
    };
  }
}

typedef SupportUser = TicketUser;

class TicketBusiness {
  final String id;
  final String businessName;

  TicketBusiness({
    required this.id,
    required this.businessName,
  });

  factory TicketBusiness.fromJson(Map<String, dynamic> json) {
    return TicketBusiness(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      businessName: json['businessName']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'businessName': businessName,
    };
  }
}

class TicketResponse {
  final String id;
  final String message;
  final String senderRole;
  final dynamic sender;
  final DateTime? createdAt;

  TicketResponse({
    required this.id,
    required this.message,
    required this.senderRole,
    required this.sender,
    DateTime? createdAt,
    DateTime? timestamp,
  }) : createdAt = createdAt ?? timestamp;

  DateTime? get timestamp => createdAt;

  factory TicketResponse.fromJson(Map<String, dynamic> json) {
    dynamic senderVal = json['sender'];
    if (senderVal is Map) {
      senderVal = TicketUser.fromJson(Map<String, dynamic>.from(senderVal));
    }

    return TicketResponse(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      senderRole: json['senderRole']?.toString() ?? json['role']?.toString() ?? '',
      sender: senderVal,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : (json['timestamp'] != null ? DateTime.tryParse(json['timestamp'].toString()) : null),
    );
  }
}

class SupportTicket {
  final String id;
  final String ticketId;
  final String subject;
  final String description;
  final String category;
  final String priority;
  final String status;

  final TicketUser user;
  final TicketBusiness? business;
  final TicketUser? assignedTo;

  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? resolvedAt;
  final DateTime? lockedAt;
  final List<TicketResponse> responses;

  SupportTicket({
    required this.id,
    this.ticketId = '',
    required this.subject,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    required this.user,
    this.business,
    this.assignedTo,
    this.createdAt,
    this.updatedAt,
    this.resolvedAt,
    this.lockedAt,
    required this.responses,
  });

  String get displayTicketId => ticketId.isNotEmpty ? ticketId : id;

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    return SupportTicket(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      ticketId: json['ticketId']?.toString() ?? '',
      subject: json['subject']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      priority: json['priority']?.toString() ?? '',
      status: json['status']?.toString() ?? '',

      user: json['user'] is Map
          ? TicketUser.fromJson(
              json['user'] is Map<String, dynamic>
                  ? json['user'] as Map<String, dynamic>
                  : Map<String, dynamic>.from(json['user'] as Map),
            )
          : TicketUser(
              id: json['user']?.toString() ?? '',
              name: 'User',
              email: '',
              role: '',
            ),

      business: json['business'] is Map
          ? TicketBusiness.fromJson(
              json['business'] is Map<String, dynamic>
                  ? json['business'] as Map<String, dynamic>
                  : Map<String, dynamic>.from(json['business'] as Map),
            )
          : (json['business'] != null && json['business'].toString().isNotEmpty
              ? TicketBusiness(
                  id: json['business'].toString(),
                  businessName: '',
                )
              : null),

      assignedTo: json['assignedTo'] is Map
          ? TicketUser.fromJson(
              json['assignedTo'] is Map<String, dynamic>
                  ? json['assignedTo'] as Map<String, dynamic>
                  : Map<String, dynamic>.from(json['assignedTo'] as Map),
            )
          : (json['assignedTo'] != null && json['assignedTo'].toString().isNotEmpty
              ? TicketUser(
                  id: json['assignedTo'].toString(),
                  name: 'Support Agent',
                  email: '',
                  role: 'support',
                )
              : null),

      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,

      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'].toString())
          : null,

      resolvedAt: json['resolvedAt'] != null
          ? DateTime.tryParse(json['resolvedAt'].toString())
          : null,

      lockedAt: json['lockedAt'] != null
          ? DateTime.tryParse(json['lockedAt'].toString())
          : null,

      responses: (json['responses'] is List)
          ? (json['responses'] as List)
              .map(
                (e) => TicketResponse.fromJson(
                  e is Map<String, dynamic>
                      ? e
                      : (e is Map ? Map<String, dynamic>.from(e) : <String, dynamic>{}),
                ),
              )
              .toList()
          : [],
    );
  }
}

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
      final rawList = map['tickets'] ?? map['data'];
      if (rawList is List) {
        parsedTickets = rawList
            .map((e) => SupportTicket.fromJson(e is Map<String, dynamic> ? e : Map<String, dynamic>.from(e as Map)))
            .toList();
      }

      SupportPagination? pageObj;
      if (map['pagination'] is Map) {
        pageObj = SupportPagination.fromJson(Map<String, dynamic>.from(map['pagination'] as Map));
      }

      return SupportTicketResponse(
        success: map['success'] == true || map['success'] == 'true' || parsedTickets.isNotEmpty,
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
    this.category = 'technical',
    this.priority = 'medium',
  });

  Map<String, dynamic> toJson() {
    return {
      'subject': subject,
      'title': subject,
      'description': description,
      'message': description,
      'category': category.isEmpty ? 'technical' : category,
      'priority': priority.isEmpty ? 'medium' : priority,
    };
  }
}
