class SubscriptionStatsModel {
  final int totalSubscriptions;
  final int activeSubscriptions;
  final int expiredSubscriptions;
  final double subscriptionRevenue;
  final Map<String, int> planDistribution;

  SubscriptionStatsModel({
    required this.totalSubscriptions,
    required this.activeSubscriptions,
    required this.expiredSubscriptions,
    required this.subscriptionRevenue,
    required this.planDistribution,
  });

  factory SubscriptionStatsModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return SubscriptionStatsModel(
        totalSubscriptions: 0,
        activeSubscriptions: 0,
        expiredSubscriptions: 0,
        subscriptionRevenue: 0.0,
        planDistribution: {},
      );
    }

    final rawDistribution = json['planDistribution'] as Map<String, dynamic>? ?? {};
    final distribution = rawDistribution.map((key, value) {
      final intVal = (value is num) ? value.toInt() : (int.tryParse(value.toString()) ?? 0);
      return MapEntry(key, intVal);
    });

    return SubscriptionStatsModel(
      totalSubscriptions: (json['totalSubscriptions'] as num?)?.toInt() ?? 0,
      activeSubscriptions: (json['activeSubscriptions'] as num?)?.toInt() ?? 0,
      expiredSubscriptions: (json['expiredSubscriptions'] as num?)?.toInt() ?? 0,
      subscriptionRevenue: (json['subscriptionRevenue'] as num?)?.toDouble() ?? 0.0,
      planDistribution: distribution,
    );
  }
}

class MonthlyRevenueModel {
  final String month;
  final double revenue;
  final int count;

  MonthlyRevenueModel({
    required this.month,
    required this.revenue,
    this.count = 0,
  });

  factory MonthlyRevenueModel.fromJson(Map<String, dynamic> json) {
    return MonthlyRevenueModel(
      month: json['month']?.toString() ?? '',
      revenue: (json['revenue'] as num?)?.toDouble() ?? 0.0,
      count: (json['count'] as num?)?.toInt() ?? 0,
    );
  }
}

class CouponStatsModel {
  final int totalCoupons;
  final int activeCoupons;

  CouponStatsModel({
    required this.totalCoupons,
    required this.activeCoupons,
  });

  factory CouponStatsModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return CouponStatsModel(totalCoupons: 0, activeCoupons: 0);
    }
    return CouponStatsModel(
      totalCoupons: (json['totalCoupons'] as num?)?.toInt() ?? 0,
      activeCoupons: (json['activeCoupons'] as num?)?.toInt() ?? 0,
    );
  }
}

class AdminStatsModel {
  final int totalUsers;
  final int totalOwners;
  final int totalManagers;
  final int totalStaff;
  final int totalBookings;
  final double totalRevenue;
  final SubscriptionStatsModel subscriptionStats;
  final List<MonthlyRevenueModel> monthlyRevenue;
  final CouponStatsModel couponStats;

  AdminStatsModel({
    required this.totalUsers,
    required this.totalOwners,
    required this.totalManagers,
    required this.totalStaff,
    required this.totalBookings,
    required this.totalRevenue,
    required this.subscriptionStats,
    required this.monthlyRevenue,
    required this.couponStats,
  });

  // Conveniences getters to keep codebase consistent
  double get bookingRevenue => totalRevenue;
  double get subscriptionRevenue => subscriptionStats.subscriptionRevenue;
  int get activeSubscriptions => subscriptionStats.activeSubscriptions;
  int get pendingPayments => 0;

  factory AdminStatsModel.fromJson(Map<String, dynamic> json) {
    final rawMonthly = json['monthlyRevenue'] as List? ?? [];
    final monthlyList = rawMonthly
        .map((e) => MonthlyRevenueModel.fromJson(e as Map<String, dynamic>))
        .toList();

    final stats = AdminStatsModel(
      totalUsers: (json['totalUsers'] as num?)?.toInt() ?? 0,
      totalOwners: (json['totalOwners'] as num?)?.toInt() ?? 0,
      totalManagers: (json['totalManagers'] as num?)?.toInt() ?? 0,
      totalStaff: (json['totalStaff'] as num?)?.toInt() ?? 0,
      totalBookings: (json['totalBookings'] as num?)?.toInt() ?? 0,
      totalRevenue: (json['totalRevenue'] as num?)?.toDouble() ?? 0.0,
      subscriptionStats: SubscriptionStatsModel.fromJson(
        json['subscriptionStats'] as Map<String, dynamic>?,
      ),
      monthlyRevenue: monthlyList,
      couponStats: CouponStatsModel.fromJson(
        json['couponStats'] as Map<String, dynamic>?,
      ),
    );

    print('========== ADMIN STATS PARSED ==========');
    print('TOTAL USERS: ${stats.totalUsers}');
    print('BOOKING REVENUE: ${stats.totalRevenue}');
    print('SUBSCRIPTION REVENUE: ${stats.subscriptionStats.subscriptionRevenue}');
    print('ACTIVE SUBSCRIPTIONS: ${stats.subscriptionStats.activeSubscriptions}');
    print('========================================');

    return stats;
  }
}
