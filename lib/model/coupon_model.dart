class Coupon {
  final String id;
  final String code;
  final String description;
  final String discountType;
  final double discountValue;
  final double maxDiscountAmount;
  final double minOrderAmount;
  final int maxUses;
  final int usedCount;
  final int maxUsesPerUser;
  final String startDate;
  final String endDate;
  final bool isActive;
  final bool isFreeTrial;
  final bool isExtraDays;
  final int freeTrialDays;
  final int extraDays;

  Coupon({
    required this.id,
    required this.code,
    required this.description,
    required this.discountType,
    required this.discountValue,
    required this.maxDiscountAmount,
    required this.minOrderAmount,
    required this.maxUses,
    this.usedCount = 0,
    required this.maxUsesPerUser,
    required this.startDate,
    required this.endDate,
    required this.isActive,
    required this.isFreeTrial,
    required this.isExtraDays,
    this.freeTrialDays = 0,
    this.extraDays = 0,
  });

  factory Coupon.fromJson(Map<String, dynamic> json) {
    return Coupon(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      code: json['code']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      discountType: json['discountType']?.toString() ?? 'percentage',
      discountValue:
          double.tryParse(json['discountValue']?.toString() ?? '0') ?? 0,
      maxDiscountAmount:
          double.tryParse(json['maxDiscountAmount']?.toString() ?? '0') ?? 0,
      minOrderAmount:
          double.tryParse(json['minOrderAmount']?.toString() ?? '0') ?? 0,
      maxUses: int.tryParse(json['maxUses']?.toString() ?? '0') ?? 0,
      usedCount: int.tryParse(json['usedCount']?.toString() ??
              json['currentUses']?.toString() ??
              json['used']?.toString() ??
              json['timesUsed']?.toString() ??
              '0') ??
          0,
      maxUsesPerUser:
          int.tryParse(json['maxUsesPerUser']?.toString() ?? '0') ?? 0,
      startDate: json['startDate']?.toString() ?? '',
      endDate: json['endDate']?.toString() ?? '',
      isActive: json['isActive'] == true,
      isFreeTrial: json['isFreeTrial'] == true,
      isExtraDays: json['isExtraDays'] == true,
      freeTrialDays:
          int.tryParse(json['freeTrialDays']?.toString() ?? '0') ?? 0,
      extraDays: int.tryParse(json['extraDays']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'code': code,
      'description': description,
      'discountType': discountType,
      'discountValue': discountValue,
      'maxDiscountAmount': maxDiscountAmount,
      'minOrderAmount': minOrderAmount,
      'maxUses': maxUses,
      'maxUsesPerUser': maxUsesPerUser,
      'startDate': startDate,
      'endDate': endDate,
      'isActive': isActive,
      'isFreeTrial': isFreeTrial,
      'isExtraDays': isExtraDays,
      if (freeTrialDays > 0) 'freeTrialDays': freeTrialDays,
      if (extraDays > 0) 'extraDays': extraDays,
    };
  }
}

class CouponUsageLog {
  final String id;
  final String couponCode;
  final String type;
  final double value;
  final String description;
  final String userId;
  final String userName;
  final String userEmail;
  final String planName;
  final String planStatus;
  final String usedAt;

  CouponUsageLog({
    required this.id,
    required this.couponCode,
    required this.type,
    required this.value,
    required this.description,
    required this.userId,
    required this.userName,
    required this.userEmail,
    this.planName = '',
    this.planStatus = 'active',
    required this.usedAt,
  });

  factory CouponUsageLog.fromJson(Map<String, dynamic> json) {
    final user = json['user'] is Map
        ? Map<String, dynamic>.from(json['user'])
        : <String, dynamic>{};
    final coupon = json['coupon'] is Map
        ? Map<String, dynamic>.from(json['coupon'])
        : <String, dynamic>{};
    final plan = json['plan'] is Map
        ? Map<String, dynamic>.from(json['plan'])
        : <String, dynamic>{};
    final subscription = json['subscription'] is Map
        ? Map<String, dynamic>.from(json['subscription'])
        : <String, dynamic>{};

    String rawType = json['type']?.toString() ??
        json['couponType']?.toString() ??
        json['discountType']?.toString() ??
        coupon['type']?.toString() ??
        coupon['discountType']?.toString() ??
        '';

    if (rawType.isEmpty) {
      if (json['isFreeTrial'] == true || coupon['isFreeTrial'] == true) {
        rawType = 'free_trial';
      } else if (json['isExtraDays'] == true || coupon['isExtraDays'] == true) {
        rawType = 'extra_days';
      } else {
        rawType = 'discount';
      }
    }

    String parsedPlanName = json['planName']?.toString() ??
        plan['name']?.toString() ??
        subscription['planName']?.toString() ??
        (subscription['plan'] is Map
            ? subscription['plan']['name']?.toString()
            : subscription['plan']?.toString()) ??
        '';

    String parsedPlanStatus = json['planStatus']?.toString() ??
        subscription['status']?.toString() ??
        'active';

    return CouponUsageLog(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      couponCode: json['couponCode']?.toString() ??
          coupon['code']?.toString() ??
          json['code']?.toString() ??
          '',
      type: rawType,
      value: double.tryParse(json['value']?.toString() ??
              json['discountValue']?.toString() ??
              coupon['discountValue']?.toString() ??
              '0') ??
          0,
      description: json['description']?.toString() ??
          coupon['description']?.toString() ??
          '',
      userId: user['_id']?.toString() ?? user['id']?.toString() ?? '',
      userName: user['name']?.toString() ?? '',
      userEmail: user['email']?.toString() ?? '',
      planName: parsedPlanName,
      planStatus: parsedPlanStatus,
      usedAt:
          json['usedAt']?.toString() ?? json['createdAt']?.toString() ?? '',
    );
  }
}
