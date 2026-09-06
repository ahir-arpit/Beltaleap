class SubscriptionAuditLog {
  final String id;
  final DateTime? date;
  final AuditAdmin admin;
  final String actionType;
  final AuditTargetUser targetUser;
  final AuditDetails details;
  final String status;

  SubscriptionAuditLog({
    required this.id,
    this.date,
    required this.admin,
    required this.actionType,
    required this.targetUser,
    required this.details,
    required this.status,
  });

  factory SubscriptionAuditLog.fromJson(Map<String, dynamic> json) {
    DateTime? parsedDate;
    final rawDate = json['date'] ??
        json['createdAt'] ??
        json['timestamp'] ??
        json['time'];
    if (rawDate != null) {
      try {
        parsedDate = DateTime.parse(rawDate.toString());
      } catch (_) {}
    }

    final adminMap = json['admin'] is Map
        ? Map<String, dynamic>.from(json['admin'])
        : <String, dynamic>{};

    final targetUserMap = json['targetUser'] is Map
        ? Map<String, dynamic>.from(json['targetUser'])
        : (json['user'] is Map
            ? Map<String, dynamic>.from(json['user'])
            : <String, dynamic>{});

    final detailsMap = json['details'] is Map
        ? Map<String, dynamic>.from(json['details'])
        : <String, dynamic>{};

    return SubscriptionAuditLog(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      date: parsedDate,
      admin: AuditAdmin.fromJson(adminMap),
      actionType: json['actionType']?.toString() ??
          json['action']?.toString() ??
          '',
      targetUser: AuditTargetUser.fromJson(targetUserMap),
      details: AuditDetails.fromJson(detailsMap),
      status: json['status']?.toString() ?? 'SUCCESS',
    );
  }
}

class AuditAdmin {
  final String id;
  final String name;
  final String email;

  AuditAdmin({
    required this.id,
    required this.name,
    required this.email,
  });

  factory AuditAdmin.fromJson(Map<String, dynamic> json) {
    return AuditAdmin(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ??
          json['adminName']?.toString() ??
          'Admin',
      email: json['email']?.toString() ?? json['adminEmail']?.toString() ?? '',
    );
  }
}

class AuditTargetUser {
  final String id;
  final String name;
  final String email;

  AuditTargetUser({
    required this.id,
    required this.name,
    required this.email,
  });

  factory AuditTargetUser.fromJson(Map<String, dynamic> json) {
    return AuditTargetUser(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['userName']?.toString() ?? '',
      email: json['email']?.toString() ?? json['userEmail']?.toString() ?? '',
    );
  }
}

class AuditDetails {
  final String planName;
  final int daysAdded;
  final String reason;
  final String total;
  final String success;

  AuditDetails({
    required this.planName,
    required this.daysAdded,
    required this.reason,
    this.total = '',
    this.success = '',
  });

  factory AuditDetails.fromJson(Map<String, dynamic> json) {
    return AuditDetails(
      planName: json['planName']?.toString() ??
          json['plan']?.toString() ??
          json['subInfo']?.toString() ??
          '',
      daysAdded: int.tryParse(json['daysAdded']?.toString() ??
              json['days']?.toString() ??
              '0') ??
          0,
      reason: json['reason']?.toString() ?? '',
      total: json['total']?.toString() ?? json['totalDays']?.toString() ?? '',
      success: json['success']?.toString() ?? '',
    );
  }
}

class SubscriptionAuditResponse {
  final List<SubscriptionAuditLog> logs;

  SubscriptionAuditResponse({
    required this.logs,
  });

  factory SubscriptionAuditResponse.fromJson(Map<String, dynamic> json) {
    final rawList = json['logs'] ?? json['data'] ?? json['auditLogs'] ?? [];
    return SubscriptionAuditResponse(
      logs: (rawList as List? ?? [])
          .whereType<Map<String, dynamic>>()
          .map((e) => SubscriptionAuditLog.fromJson(e))
          .toList(),
    );
  }
}
