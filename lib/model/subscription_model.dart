class SubscriptionPlan {
  final String id;
  final String name;
  final double price;
  final double? originalPrice;
  final int duration;
  final List<String> features;
  final bool isActive;
  final DateTime? createdAt;

  SubscriptionPlan({
    required this.id,
    required this.name,
    required this.price,
    this.originalPrice,
    required this.duration,
    required this.features,
    required this.isActive,
    this.createdAt,
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlan(
      id: json['_id'] ?? json['id'] ?? '',
      name: json['name'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      originalPrice: json['originalPrice'] != null
          ? (json['originalPrice'] as num).toDouble()
          : null,
      duration: json['duration'] ?? 0,
      features: List<String>.from(json['features'] ?? []),
      isActive: json['isActive'] ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}

class CurrentSubscription {
  final String id;
  final String owner;
  final SubscriptionPlan plan;
  final String status;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime? createdAt;

  CurrentSubscription({
    required this.id,
    required this.owner,
    required this.plan,
    required this.status,
    required this.startDate,
    required this.endDate,
    this.createdAt,
  });

  factory CurrentSubscription.fromJson(Map<String, dynamic> json) {
    return CurrentSubscription(
      id: json['_id'] ?? json['id'] ?? '',
      owner: json['owner'] is Map
          ? (json['owner']['_id'] ?? '')
          : (json['owner']?.toString() ?? ''),
      plan: SubscriptionPlan.fromJson(
          json['plan'] is Map<String, dynamic> ? json['plan'] : {}),
      status: json['status'] ?? 'active',
      startDate:
          DateTime.tryParse(json['startDate']?.toString() ?? '') ?? DateTime.now(),
      endDate:
          DateTime.tryParse(json['endDate']?.toString() ?? '') ?? DateTime.now(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  int get daysLeft {
    final difference = endDate.difference(DateTime.now()).inDays;
    return difference < 0 ? 0 : difference;
  }
}

class CouponValidationResponse {
  final bool valid;
  final Coupon? coupon;
  final double? discountedPrice;
  final String? message;

  CouponValidationResponse({
    required this.valid,
    this.coupon,
    this.discountedPrice,
    this.message,
  });

  factory CouponValidationResponse.fromJson(Map<String, dynamic> json) {
    return CouponValidationResponse(
      valid: json['valid'] ?? false,
      coupon: json['coupon'] != null && json['coupon'] is Map<String, dynamic>
          ? Coupon.fromJson(json['coupon'])
          : null,
      discountedPrice: json['discountedPrice'] != null
          ? (json['discountedPrice'] as num).toDouble()
          : null,
      message: json['message'],
    );
  }
}

class Coupon {
  final String id;
  final String code;
  final String discountType;
  final double discountValue;
  final int maxUses;
  final int usedCount;
  final List<String> applicablePlans;

  Coupon({
    required this.id,
    required this.code,
    required this.discountType,
    required this.discountValue,
    required this.maxUses,
    required this.usedCount,
    required this.applicablePlans,
  });

  factory Coupon.fromJson(Map<String, dynamic> json) {
    return Coupon(
      id: json['_id'] ?? json['id'] ?? '',
      code: json['code'] ?? '',
      discountType: json['discountType'] ?? '',
      discountValue: (json['discountValue'] ?? 0).toDouble(),
      maxUses: json['maxUses'] ?? 0,
      usedCount: json['usedCount'] ?? 0,
      applicablePlans: List<String>.from(json['applicablePlans'] ?? []),
    );
  }
}
