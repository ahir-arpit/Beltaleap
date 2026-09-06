class SubscriptionPlan {
  final String id;
  final String name;
  final int duration;
  final double mrp;
  final double discountPrice;
  final String features;
  final String description;
  final bool isActive;
  final int bonusDays;
  final int bonusMonths;

  SubscriptionPlan({
    required this.id,
    required this.name,
    required this.duration,
    required this.mrp,
    required this.discountPrice,
    required this.features,
    required this.description,
    required this.isActive,
    required this.bonusDays,
    required this.bonusMonths,
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlan(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      duration: int.tryParse(json['duration']?.toString() ?? '0') ?? 1,
      mrp: _toDouble(json['mrp']),
      discountPrice: _toDouble(json['discountPrice'] ?? json['price']),
      features: json['features']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      isActive: json['isActive'] == true || json['status'] == 'active',
      bonusDays: int.tryParse(json['bonusDays']?.toString() ?? '0') ?? 0,
      bonusMonths: int.tryParse(json['bonusMonths']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'duration': duration,
      'mrp': mrp,
      'discountPrice': discountPrice,
      'features': features,
      'description': description,
      'isActive': isActive,
      'bonusDays': bonusDays,
      'bonusMonths': bonusMonths,
    };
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
