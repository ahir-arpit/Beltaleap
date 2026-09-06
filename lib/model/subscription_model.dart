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
    List<String> parsedFeatures = [];
    if (json['features'] is List) {
      parsedFeatures = (json['features'] as List).map((e) => e.toString()).toList();
    } else if (json['features'] != null) {
      parsedFeatures = [json['features'].toString()];
    }

    double parsedPrice = 0.0;
    if (json['price'] is num) {
      parsedPrice = (json['price'] as num).toDouble();
    } else if (json['price'] != null) {
      parsedPrice = double.tryParse(json['price'].toString()) ?? 0.0;
    }

    double? parsedOriginal;
    if (json['originalPrice'] is num) {
      parsedOriginal = (json['originalPrice'] as num).toDouble();
    } else if (json['originalPrice'] != null) {
      parsedOriginal = double.tryParse(json['originalPrice'].toString());
    }

    int parsedDuration = 0;
    if (json['duration'] is num) {
      parsedDuration = (json['duration'] as num).toInt();
    } else if (json['duration'] != null) {
      parsedDuration = int.tryParse(json['duration'].toString()) ?? 0;
    }

    return SubscriptionPlan(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      price: parsedPrice,
      originalPrice: parsedOriginal,
      duration: parsedDuration,
      features: parsedFeatures,
      isActive: json['isActive'] == true,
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
