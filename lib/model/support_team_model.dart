class SupportTeamStats {
  final int totalTickets;
  final int openTickets;
  final int inProgressTickets;
  final int resolvedTickets;
  final int closedTickets;
  final int myTickets;

  SupportTeamStats({
    required this.totalTickets,
    required this.openTickets,
    required this.inProgressTickets,
    required this.resolvedTickets,
    required this.closedTickets,
    required this.myTickets,
  });

  factory SupportTeamStats.fromJson(Map<String, dynamic> json) {
    return SupportTeamStats(
      totalTickets: _toInt(json['totalTickets']),
      openTickets: _toInt(json['openTickets']),
      inProgressTickets: _toInt(json['inProgressTickets']),
      resolvedTickets: _toInt(json['resolvedTickets']),
      closedTickets: _toInt(json['closedTickets']),
      myTickets: _toInt(json['myTickets']),
    );
  }

  static int _toInt(dynamic value) {
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(value?.toString() ?? '0') ?? 0;
  }
}

class TicketUser {
  final String id;
  final String name;
  final String email;

  TicketUser({
    required this.id,
    required this.name,
    required this.email,
  });

  factory TicketUser.fromJson(Map<String, dynamic> json) {
    return TicketUser(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
    );
  }
}

class AssignedUser {
  final String id;
  final String name;
  final String email;

  AssignedUser({
    required this.id,
    required this.name,
    required this.email,
  });

  factory AssignedUser.fromJson(Map<String, dynamic> json) {
    return AssignedUser(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
    );
  }
}

class TicketResponse {
  final String id;
  final String message;
  final String senderId;
  final String senderName;
  final String senderEmail;
  final String senderRole;
  final DateTime? createdAt;

  TicketResponse({
    required this.id,
    required this.message,
    required this.senderId,
    required this.senderName,
    required this.senderEmail,
    required this.senderRole,
    this.createdAt,
  });

  factory TicketResponse.fromJson(Map<String, dynamic> json) {
    final sender = json['sender'];
    return TicketResponse(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      message: json['message']?.toString() ?? json['text']?.toString() ?? '',
      senderId: sender is Map
          ? (sender['_id']?.toString() ?? sender['id']?.toString() ?? '')
          : sender?.toString() ?? '',
      senderName: sender is Map ? (sender['name']?.toString() ?? '') : '',
      senderEmail: sender is Map ? (sender['email']?.toString() ?? '') : '',
      senderRole:
          json['senderRole']?.toString() ?? json['role']?.toString() ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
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
  final TicketUser user;
  final AssignedUser? assignedTo;
  final bool isLocked;
  final String? lockedBy;
  final String? assignedToName;
  final DateTime? createdAt;
  final List<TicketResponse> responses;

  SupportTicket({
    required this.id,
    required this.subject,
    required this.description,
    required this.category,
    required this.priority,
    required this.status,
    required this.user,
    this.assignedTo,
    required this.isLocked,
    this.lockedBy,
    this.assignedToName,
    this.createdAt,
    this.responses = const [],
  });

  factory SupportTicket.fromJson(Map<String, dynamic> json) {
    TicketUser userObj;
    if (json['user'] is Map) {
      userObj = TicketUser.fromJson(Map<String, dynamic>.from(json['user']));
    } else if (json['userId'] is Map) {
      userObj = TicketUser.fromJson(Map<String, dynamic>.from(json['userId']));
    } else {
      userObj = TicketUser(
        id: json['userId']?.toString() ?? '',
        name: json['userName']?.toString() ?? json['name']?.toString() ?? 'User',
        email: json['userEmail']?.toString() ?? json['email']?.toString() ?? '',
      );
    }

    AssignedUser? assignedUserObj;
    if (json['assignedTo'] is Map) {
      assignedUserObj =
          AssignedUser.fromJson(Map<String, dynamic>.from(json['assignedTo']));
    } else if (json['lockedBy'] is Map) {
      assignedUserObj =
          AssignedUser.fromJson(Map<String, dynamic>.from(json['lockedBy']));
    }

    String? lockedByStr;
    if (json['lockedBy'] is Map) {
      lockedByStr =
          json['lockedBy']['_id']?.toString() ?? json['lockedBy']['id']?.toString();
    } else if (json['lockedBy'] != null) {
      lockedByStr = json['lockedBy'].toString();
    }

    String? assignedName = assignedUserObj?.name;
    if (assignedName == null || assignedName.isEmpty) {
      if (json['assignedToName'] != null) {
        assignedName = json['assignedToName'].toString();
      } else if (json['assignedTo'] is String) {
        assignedName = json['assignedTo'].toString();
      }
    }

    final isLocked = json['isLocked'] == true ||
        assignedUserObj != null ||
        (lockedByStr != null && lockedByStr.isNotEmpty);

    List<TicketResponse> parsedResponses = [];
    if (json['responses'] is List) {
      parsedResponses = (json['responses'] as List)
          .map((e) => TicketResponse.fromJson(
                e is Map<String, dynamic> ? e : Map<String, dynamic>.from(e as Map),
              ))
          .toList();
    }

    return SupportTicket(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      subject: json['subject']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? 'technical',
      priority: json['priority']?.toString() ?? 'normal',
      status: json['status']?.toString() ?? 'open',
      user: userObj,
      assignedTo: assignedUserObj,
      isLocked: isLocked,
      lockedBy: lockedByStr ?? assignedUserObj?.id,
      assignedToName: assignedName,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
      responses: parsedResponses,
    );
  }
}
