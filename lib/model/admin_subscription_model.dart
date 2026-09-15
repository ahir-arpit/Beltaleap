class UserSubscription {
  final String userId;
  final String name;
  final String email;
  final String phone;
  final String subscriptionStatus;
  final SubscriptionInfo? subscription;

  UserSubscription({
    required this.userId,
    required this.name,
    required this.email,
    this.phone = '',
    this.subscriptionStatus = '',
    this.subscription,
  });

  factory UserSubscription.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? subData;
    if (json['subscription'] is Map<String, dynamic>) {
      subData = Map<String, dynamic>.from(json['subscription']);
    } else if (json['subscriptionDetails'] is Map<String, dynamic>) {
      subData = Map<String, dynamic>.from(json['subscriptionDetails']);
    } else if (json['sub'] is Map<String, dynamic>) {
      subData = Map<String, dynamic>.from(json['sub']);
    }

    final String rootStatus = json['subscriptionStatus']?.toString().toLowerCase().trim() ??
        json['status']?.toString().toLowerCase().trim() ??
        '';

    String resolvedStatus = rootStatus;

    if (subData != null) {
      final subStatus = subData['status']?.toString().toLowerCase().trim() ??
          subData['subscriptionStatus']?.toString().toLowerCase().trim() ??
          '';
      if (subStatus.isNotEmpty) {
        resolvedStatus = subStatus;
      } else if (resolvedStatus.isNotEmpty) {
        subData['status'] = resolvedStatus;
      }
    }

    final subObj = subData != null ? SubscriptionInfo.fromJson(subData, parentStatus: resolvedStatus) : null;

    return UserSubscription(
      userId: json['_id']?.toString() ?? json['id']?.toString() ?? json['userId']?.toString() ?? '',
      name: json['name']?.toString() ?? json['userName']?.toString() ?? 'User',
      email: json['email']?.toString() ?? json['userEmail']?.toString() ?? '',
      phone: json['phone']?.toString() ?? json['mobile']?.toString() ?? '',
      subscriptionStatus: resolvedStatus.isNotEmpty ? resolvedStatus : (subObj?.status ?? ''),
      subscription: subObj,
    );
  }

  String get effectiveStatus {
    final status = (subscription?.status.isNotEmpty == true
            ? subscription!.status
            : subscriptionStatus)
        .toLowerCase()
        .trim();

    if (status.isNotEmpty &&
        status != 'none' &&
        status != 'null' &&
        status != 'no_sub' &&
        status != 'no sub') {
      return status;
    }
    if (subscription != null) return 'active';
    return 'no_sub';
  }

  bool get hasSubscription {
    final st = effectiveStatus;
    return st != 'no_sub' &&
        st != 'none' &&
        st != 'null' &&
        st != 'no sub' &&
        st.isNotEmpty &&
        subscription != null;
  }

  int get daysLeft {
    if (subscription?.endDate == null) return 0;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(
      subscription!.endDate!.year,
      subscription!.endDate!.month,
      subscription!.endDate!.day,
    );
    return end.difference(today).inDays;
  }
}

class SubscriptionInfo {
  final String id;
  final String plan;
  final String status;
  final double amount;
  final DateTime? startDate;
  final DateTime? endDate;

  SubscriptionInfo({
    required this.id,
    required this.plan,
    required this.status,
    required this.amount,
    this.startDate,
    this.endDate,
  });

  factory SubscriptionInfo.fromJson(Map<String, dynamic> json, {String? parentStatus}) {
    final rawStatus = json['status']?.toString().toLowerCase().trim() ??
        json['subscriptionStatus']?.toString().toLowerCase().trim() ??
        parentStatus?.toLowerCase().trim() ??
        '';

    return SubscriptionInfo(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      plan: json['plan']?.toString() ?? json['planName']?.toString() ?? json['name']?.toString() ?? 'Standard Plan',
      status: rawStatus,
      amount: _toDouble(json['amount'] ?? json['price'] ?? json['cost']),
      startDate: _parseDate(json['startDate'] ?? json['createdAt'] ?? json['start']),
      endDate: _parseDate(json['endDate'] ?? json['expiryDate'] ?? json['end']),
    );
  }

  static DateTime? _parseDate(dynamic val) {
    if (val == null) return null;
    if (val is DateTime) return val;
    return DateTime.tryParse(val.toString());
  }

  static double _toDouble(dynamic val) {
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    if (val is String) {
      final cleaned = val.replaceAll(RegExp(r'[^\d.]'), '');
      return double.tryParse(cleaned) ?? 0.0;
    }
    return 0.0;
  }
}

class UserSubscriptionResponse {
  final List<UserSubscription> users;

  UserSubscriptionResponse({required this.users});

  factory UserSubscriptionResponse.fromJson(Map<String, dynamic> json) {
    dynamic rawList = json['users'] ??
        json['data'] ??
        json['subscriptions'] ??
        json['docs'] ??
        json['result'] ??
        json;

    if (rawList is Map<String, dynamic>) {
      rawList = rawList['users'] ??
          rawList['subscriptions'] ??
          rawList['docs'] ??
          rawList['data'] ??
          rawList['result'];
    }

    final List<UserSubscription> list = [];
    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          list.add(UserSubscription.fromJson(item));
        }
      }
    }
    return UserSubscriptionResponse(users: list);
  }
}

class SubscriptionHistory {
  final String ownerId;
  final String name;
  final double totalRevenue;
  final double totalDiscount;
  final double totalProfit;
  final List<SubscriptionHistoryItem> subscriptions;

  SubscriptionHistory({
    required this.ownerId,
    required this.name,
    required this.totalRevenue,
    required this.totalDiscount,
    required this.totalProfit,
    required this.subscriptions,
  });

  factory SubscriptionHistory.fromJson(Map<String, dynamic> json) {
    final rawSubList = json['subscriptions'] ?? json['history'] ?? json['data'] ?? [];
    final List<SubscriptionHistoryItem> subList = [];
    if (rawSubList is List) {
      for (final item in rawSubList) {
        if (item is Map<String, dynamic>) {
          subList.add(SubscriptionHistoryItem.fromJson(item));
        }
      }
    }

    final rev = SubscriptionInfo._toDouble(json['totalRevenue'] ?? json['revenue']);
    final disc = SubscriptionInfo._toDouble(json['totalDiscount'] ?? json['discount']);

    return SubscriptionHistory(
      ownerId: json['ownerId']?.toString() ?? json['_id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['ownerName']?.toString() ?? 'User',
      totalRevenue: rev,
      totalDiscount: disc,
      totalProfit: json['totalProfit'] != null ? SubscriptionInfo._toDouble(json['totalProfit']) : (rev - disc),
      subscriptions: subList,
    );
  }
}

class SubscriptionHistoryItem {
  final String id;
  final String plan;
  final String status;
  final double amount;
  final double discount;
  final String coupon;
  final DateTime? startDate;
  final DateTime? endDate;

  SubscriptionHistoryItem({
    required this.id,
    required this.plan,
    required this.status,
    required this.amount,
    required this.discount,
    required this.coupon,
    this.startDate,
    this.endDate,
  });

  factory SubscriptionHistoryItem.fromJson(Map<String, dynamic> json) {
    return SubscriptionHistoryItem(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      plan: json['plan']?.toString() ?? json['planName']?.toString() ?? 'Plan 1 (1-Year)',
      status: json['status']?.toString() ?? 'active',
      amount: SubscriptionInfo._toDouble(json['amount'] ?? json['price']),
      discount: SubscriptionInfo._toDouble(json['discount']),
      coupon: json['coupon']?.toString() ?? '-',
      startDate: SubscriptionInfo._parseDate(json['startDate'] ?? json['createdAt']),
      endDate: SubscriptionInfo._parseDate(json['endDate'] ?? json['expiryDate']),
    );
  }
}

class SubscriptionAuditLog {
  final String id;
  final String date;
  final String adminName;
  final String adminEmail;
  final String action;
  final String targetUser;
  final String targetEmail;
  final String details;
  final String status;

  SubscriptionAuditLog({
    required this.id,
    required this.date,
    required this.adminName,
    required this.adminEmail,
    required this.action,
    required this.targetUser,
    required this.targetEmail,
    required this.details,
    required this.status,
  });

  factory SubscriptionAuditLog.fromJson(Map<String, dynamic> json) {
    return SubscriptionAuditLog(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      date: json['date']?.toString() ?? json['createdAt']?.toString() ?? '20 Aug 2026, 15:20',
      adminName: json['adminName']?.toString() ?? json['admin']?.toString() ?? 'Admin',
      adminEmail: json['adminEmail']?.toString() ?? 'ad@gmail.com',
      action: json['action']?.toString() ?? 'Add Extra Days',
      targetUser: json['targetUser']?.toString() ?? json['user']?.toString() ?? 'User',
      targetEmail: json['targetEmail']?.toString() ?? '',
      details: json['details']?.toString() ?? 'Days: 30\nReason: Extension',
      status: json['status']?.toString() ?? 'SUCCESS',
    );
  }
}
