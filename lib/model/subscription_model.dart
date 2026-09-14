class SubscriptionPlan {
  final String id;
  final String name;
  final String slug;
  final int duration;
  final String durationUnit;
  final double originalPrice;
  final double price;
  final String currency;
  final String description;
  final List<String> features;
  final int freeDays;
  final int freeMonths;
  final String? badge;
  final bool isActive;
  final int sortOrder;
  final DateTime? createdAt;

  SubscriptionPlan({
    required this.id,
    required this.name,
    this.slug = '',
    required this.duration,
    this.durationUnit = 'year',
    this.originalPrice = 0.0,
    required this.price,
    this.currency = 'INR',
    this.description = '',
    required this.features,
    this.freeDays = 0,
    this.freeMonths = 0,
    this.badge,
    required this.isActive,
    this.sortOrder = 0,
    this.createdAt,
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) {
    List<String> parsedFeatures = [];
    if (json['features'] is List) {
      parsedFeatures = (json['features'] as List).map((e) => e.toString()).toList();
    } else if (json['features'] != null && json['features'].toString().isNotEmpty) {
      parsedFeatures = [json['features'].toString()];
    }

    double parseNumToDouble(dynamic val, [double defaultVal = 0.0]) {
      if (val is num) return val.toDouble();
      if (val != null) return double.tryParse(val.toString()) ?? defaultVal;
      return defaultVal;
    }

    int parseNumToInt(dynamic val, [int defaultVal = 0]) {
      if (val is num) return val.toInt();
      if (val != null) return int.tryParse(val.toString()) ?? defaultVal;
      return defaultVal;
    }

    double mainPrice = parseNumToDouble(
      json['price'] ?? json['amount'] ?? json['discountPrice'] ?? json['finalAmount'],
    );
    double origPrice = parseNumToDouble(
      json['originalPrice'] ?? json['mrp'] ?? json['originalAmount'],
    );

    return SubscriptionPlan(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      slug: json['slug']?.toString() ?? '',
      duration: parseNumToInt(json['duration']),
      durationUnit: json['durationUnit']?.toString() ?? 'year',
      originalPrice: origPrice,
      price: mainPrice,
      currency: json['currency']?.toString() ?? 'INR',
      description: json['description']?.toString() ?? '',
      features: parsedFeatures,
      freeDays: parseNumToInt(json['freeDays'] ?? json['bonusDays'] ?? json['trialDays']),
      freeMonths: parseNumToInt(json['freeMonths'] ?? json['bonusMonths']),
      badge: json['badge']?.toString(),
      isActive: json['isActive'] == true,
      sortOrder: parseNumToInt(json['sortOrder']),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}

class CurrentSubscription {
  final String id;
  final String owner;
  final String planId;
  final SubscriptionPlan? plan;
  final String status;
  final DateTime startDate;
  final DateTime endDate;
  final DateTime? createdAt;

  CurrentSubscription({
    required this.id,
    required this.owner,
    required this.planId,
    this.plan,
    required this.status,
    required this.startDate,
    required this.endDate,
    this.createdAt,
  });

  factory CurrentSubscription.fromJson(Map<String, dynamic> json) {
    String pId = '';
    SubscriptionPlan? pObj;

    if (json['planId'] != null) {
      pId = json['planId'].toString();
    }

    if (json['plan'] is Map<String, dynamic>) {
      pObj = SubscriptionPlan.fromJson(json['plan']);
      if (pId.isEmpty) pId = pObj.id;
    } else if (json['plan'] is String) {
      if (pId.isEmpty) pId = json['plan'].toString();
    }

    return CurrentSubscription(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      owner: json['owner'] is Map
          ? (json['owner']['_id']?.toString() ?? '')
          : (json['owner']?.toString() ?? ''),
      planId: pId,
      plan: pObj,
      status: json['status']?.toString().toLowerCase() ?? 'active',
      startDate: DateTime.tryParse(json['startDate']?.toString() ?? '') ?? DateTime.now(),
      endDate: DateTime.tryParse(json['endDate']?.toString() ?? '') ?? DateTime.now(),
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
  final double? originalAmount;
  final double? discountAmount;
  final double? finalAmount;
  final double? discountedPrice;
  final String? message;

  CouponValidationResponse({
    required this.valid,
    this.coupon,
    this.originalAmount,
    this.discountAmount,
    this.finalAmount,
    this.discountedPrice,
    this.message,
  });

  factory CouponValidationResponse.fromJson(Map<String, dynamic> json) {
    double parseNum(dynamic val) {
      if (val is num) return val.toDouble();
      if (val != null) return double.tryParse(val.toString()) ?? 0.0;
      return 0.0;
    }

    final orig = parseNum(json['originalAmount']);
    final disc = parseNum(json['discountAmount']);
    final fin = parseNum(json['finalAmount'] ?? json['discountedPrice']);

    return CouponValidationResponse(
      valid: json['valid'] == true || json['success'] == true,
      coupon: json['coupon'] != null && json['coupon'] is Map<String, dynamic>
          ? Coupon.fromJson(json['coupon'])
          : null,
      originalAmount: orig,
      discountAmount: disc,
      finalAmount: fin,
      discountedPrice: fin,
      message: json['message']?.toString(),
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
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      discountType: json['discountType']?.toString() ?? '',
      discountValue: (json['discountValue'] is num)
          ? (json['discountValue'] as num).toDouble()
          : (double.tryParse(json['discountValue']?.toString() ?? '0') ?? 0.0),
      maxUses: (json['maxUses'] is num) ? (json['maxUses'] as num).toInt() : 0,
      usedCount: (json['usedCount'] is num) ? (json['usedCount'] as num).toInt() : 0,
      applicablePlans: json['applicablePlans'] is List
          ? List<String>.from(json['applicablePlans'].map((e) => e.toString()))
          : [],
    );
  }
}
