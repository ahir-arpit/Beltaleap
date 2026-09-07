class CompanyAgentDashboardModel {
  final double commissionPercentage;
  final DashboardStats stats;
  final List<RecentCollection> recentCollections;
  final List<RecentReferral> recentReferrals;
  final List<MonthlyData> monthlyData;
  final PaymentTypeData paymentTypeData;

  CompanyAgentDashboardModel({
    required this.commissionPercentage,
    required this.stats,
    required this.recentCollections,
    required this.recentReferrals,
    required this.monthlyData,
    required this.paymentTypeData,
  });

  factory CompanyAgentDashboardModel.fromJson(Map<String, dynamic> json) {
    return CompanyAgentDashboardModel(
      commissionPercentage:
          (json['commissionPercentage'] as num?)?.toDouble() ?? 0.0,
      stats: DashboardStats.fromJson(
        json['stats'] is Map<String, dynamic>
            ? json['stats'] as Map<String, dynamic>
            : (json['stats'] is Map ? Map<String, dynamic>.from(json['stats']) : {}),
      ),
      recentCollections: (json['recentCollections'] as List? ?? [])
          .map((e) => RecentCollection.fromJson(
              e is Map<String, dynamic> ? e : Map<String, dynamic>.from(e)))
          .toList(),
      recentReferrals: (json['recentReferrals'] as List? ?? [])
          .map((e) => RecentReferral.fromJson(
              e is Map<String, dynamic> ? e : Map<String, dynamic>.from(e)))
          .toList(),
      monthlyData: (json['monthlyData'] as List? ?? [])
          .map((e) => MonthlyData.fromJson(
              e is Map<String, dynamic> ? e : Map<String, dynamic>.from(e)))
          .toList(),
      paymentTypeData: PaymentTypeData.fromJson(
        json['paymentTypeData'] is Map<String, dynamic>
            ? json['paymentTypeData'] as Map<String, dynamic>
            : (json['paymentTypeData'] is Map
                ? Map<String, dynamic>.from(json['paymentTypeData'])
                : {}),
      ),
    );
  }
}

class DashboardStats {
  final int totalReferrals;
  final double totalCollections;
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
      totalReferrals: (json['totalReferrals'] as num?)?.toInt() ?? 0,
      totalCollections:
          (json['totalCollections'] as num?)?.toDouble() ?? 0.0,
      currentMonthCollections:
          (json['currentMonthCollections'] as num?)?.toDouble() ?? 0.0,
      totalCollection:
          (json['totalCollection'] as num?)?.toDouble() ?? 0.0,
      currentMonthCollection:
          (json['currentMonthCollection'] as num?)?.toDouble() ?? 0.0,
      totalCommission:
          (json['totalCommission'] as num?)?.toDouble() ?? 0.0,
      currentMonthCommission:
          (json['currentMonthCommission'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class RecentCollection {
  final String id;
  final ReferralOwner referral;
  final double amount;
  final String paymentType;
  final String? paymentDetails;
  final String? proofImage;
  final String? notes;
  final DateTime collectedAt;
  final String salesperson;

  RecentCollection({
    required this.id,
    required this.referral,
    required this.amount,
    required this.paymentType,
    this.paymentDetails,
    this.proofImage,
    this.notes,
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
      id: json['_id']?.toString() ?? '',
      referral: ReferralOwner.fromJson(
        json['referral'] is Map<String, dynamic>
            ? json['referral'] as Map<String, dynamic>
            : (json['referral'] is Map
                ? Map<String, dynamic>.from(json['referral'])
                : {}),
      ),
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      paymentType: json['paymentType']?.toString() ?? '',
      paymentDetails: json['paymentDetails']?.toString(),
      proofImage: json['proofImage']?.toString(),
      notes: json['notes']?.toString(),
      collectedAt: parseDate(json['collectedAt']),
      salesperson: json['salesperson']?.toString() ?? '',
    );
  }
}

class ReferralOwner {
  final String id;
  final String name;
  final String email;

  ReferralOwner({
    required this.id,
    required this.name,
    required this.email,
  });

  factory ReferralOwner.fromJson(Map<String, dynamic> json) {
    return ReferralOwner(
      id: json['_id']?.toString() ?? '',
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
  final DateTime createdAt;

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
    DateTime parseDate(dynamic dateVal) {
      if (dateVal == null) return DateTime.now();
      try {
        return DateTime.parse(dateVal.toString());
      } catch (_) {
        return DateTime.now();
      }
    }

    return RecentReferral(
      id: json['_id']?.toString() ?? '',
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
      collection: (json['collection'] as num?)?.toDouble() ?? 0.0,
      commission: (json['commission'] as num?)?.toDouble() ?? 0.0,
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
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
      cash: (json['cash'] as num?)?.toDouble() ?? 0.0,
      online: (json['online'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
