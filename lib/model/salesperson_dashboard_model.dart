class SalespersonDashboard {
  final double commissionPercentage;
  final DashboardStats stats;
  final List<RecentCollection> recentCollections;
  final List<RecentReferral> recentReferrals;
  final List<MonthlyData> monthlyData;
  final PaymentTypeData paymentTypeData;

  SalespersonDashboard({
    required this.commissionPercentage,
    required this.stats,
    required this.recentCollections,
    required this.recentReferrals,
    required this.monthlyData,
    required this.paymentTypeData,
  });

  factory SalespersonDashboard.fromJson(Map<String, dynamic> json) {
    return SalespersonDashboard(
      commissionPercentage: _toDouble(json['commissionPercentage']),
      stats: DashboardStats.fromJson(
        Map<String, dynamic>.from(json['stats'] ?? {}),
      ),
      recentCollections: (json['recentCollections'] as List? ?? [])
          .map(
            (e) => RecentCollection.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      recentReferrals: (json['recentReferrals'] as List? ?? [])
          .map(
            (e) => RecentReferral.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      monthlyData: (json['monthlyData'] as List? ?? [])
          .map(
            (e) => MonthlyData.fromJson(
              Map<String, dynamic>.from(e as Map),
            ),
          )
          .toList(),
      paymentTypeData: PaymentTypeData.fromJson(
        Map<String, dynamic>.from(json['paymentTypeData'] ?? {}),
      ),
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '0') ?? 0;
  }
}

class DashboardStats {
  final int totalReferrals;
  final int totalCollections;
  final double currentMonthCollections;
  final double totalCollection;
  final double currentMonthCollection;
  final double totalCommission;
  final double currentMonthCommission;

  DashboardStats({
    required this.totalReferrals,
    required this.totalCollections,
    required this.currentMonthCollections,
    required this.totalCollection,
    required this.currentMonthCollection,
    required this.totalCommission,
    required this.currentMonthCommission,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalReferrals: _toInt(json['totalReferrals']),
      totalCollections: _toInt(json['totalCollections']),
      currentMonthCollections: _toDouble(json['currentMonthCollections']),
      totalCollection: _toDouble(
        json['totalCollection'] ?? json['totalCollections'],
      ),
      currentMonthCollection: _toDouble(
        json['currentMonthCollection'] ?? json['currentMonthCollections'],
      ),
      totalCommission: _toDouble(json['totalCommission']),
      currentMonthCommission: _toDouble(json['currentMonthCommission']),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '0') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '0') ?? 0;
  }
}

class MonthlyData {
  final String month;
  final double collection;
  final double commission;
  final int count;

  MonthlyData({
    required this.month,
    required this.collection,
    required this.commission,
    required this.count,
  });

  factory MonthlyData.fromJson(Map<String, dynamic> json) {
    return MonthlyData(
      month: json['month']?.toString() ?? '',
      collection: _toDouble(json['collection']),
      commission: _toDouble(json['commission']),
      count: _toInt(json['count']),
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '0') ?? 0;
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '0') ?? 0;
  }
}

class PaymentTypeData {
  final double cash;
  final double online;

  PaymentTypeData({
    required this.cash,
    required this.online,
  });

  factory PaymentTypeData.fromJson(Map<String, dynamic> json) {
    return PaymentTypeData(
      cash: _toDouble(json['cash']),
      online: _toDouble(json['online']),
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '0') ?? 0;
  }
}

class RecentCollection {
  final String id;
  final ReferralUser referral;
  final double amount;
  final String paymentType;
  final String paymentDetails;
  final String proofImage;
  final String notes;
  final DateTime collectedAt;
  final String salesperson;

  RecentCollection({
    required this.id,
    required this.referral,
    required this.amount,
    required this.paymentType,
    required this.paymentDetails,
    required this.proofImage,
    required this.notes,
    required this.collectedAt,
    required this.salesperson,
  });

  factory RecentCollection.fromJson(Map<String, dynamic> json) {
    DateTime parseDate(dynamic dateVal) {
      if (dateVal == null) return DateTime.now();
      try {
        return DateTime.parse(dateVal.toString());
      } catch (_) {
        return DateTime.now();
      }
    }

    return RecentCollection(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      referral: ReferralUser.fromJson(
        Map<String, dynamic>.from(json['referral'] is Map ? json['referral'] : {}),
      ),
      amount: _toDouble(json['amount']),
      paymentType: json['paymentType']?.toString() ?? '',
      paymentDetails: json['paymentDetails']?.toString() ?? '',
      proofImage: json['proofImage']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
      collectedAt: parseDate(json['collectedAt'] ?? json['createdAt']),
      salesperson: json['salesperson']?.toString() ?? '',
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '0') ?? 0;
  }
}

class ReferralUser {
  final String id;
  final String name;
  final String email;

  ReferralUser({
    required this.id,
    required this.name,
    required this.email,
  });

  factory ReferralUser.fromJson(Map<String, dynamic> json) {
    return ReferralUser(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
    );
  }
}

class RecentReferral {
  final String id;
  final String name;
  final String email;
  final String role;
  final String referralCode;
  final bool isActive;
  final DateTime? createdAt;

  RecentReferral({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.referralCode,
    required this.isActive,
    required this.createdAt,
  });

  factory RecentReferral.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic dateVal) {
      if (dateVal == null) return null;
      try {
        return DateTime.parse(dateVal.toString());
      } catch (_) {
        return null;
      }
    }

    return RecentReferral(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'owner',
      referralCode: json['referralCode']?.toString() ?? '',
      isActive: json['isActive'] == true ||
          json['isActive'] == 'true' ||
          json['isActive'] == 1 ||
          json['status']?.toString().toLowerCase() == 'active',
      createdAt: parseDate(json['createdAt']),
    );
  }
}
