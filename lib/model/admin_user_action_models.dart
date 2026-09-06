// 1. Subscription History Models
class SubscriptionHistoryResponse {
  final List<SubscriptionModel> subscriptions;
  final SubscriptionSummary summary;

  SubscriptionHistoryResponse({
    required this.subscriptions,
    required this.summary,
  });

  factory SubscriptionHistoryResponse.fromJson(Map<String, dynamic> json) {
    return SubscriptionHistoryResponse(
      subscriptions: (json['subscriptions'] as List? ?? [])
          .map((e) => SubscriptionModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      summary: SubscriptionSummary.fromJson(
        json['summary'] is Map<String, dynamic>
            ? json['summary'] as Map<String, dynamic>
            : {},
      ),
    );
  }
}

class SubscriptionModel {
  final String id;
  final String plan;
  final String status;
  final num amount;
  final num discount;
  final dynamic coupon;
  final String startDate;
  final String endDate;

  SubscriptionModel({
    required this.id,
    required this.plan,
    required this.status,
    required this.amount,
    required this.discount,
    required this.coupon,
    required this.startDate,
    required this.endDate,
  });

  factory SubscriptionModel.fromJson(Map<String, dynamic> json) {
    return SubscriptionModel(
      id: json['_id']?.toString() ?? '',
      plan: json['plan']?.toString() ?? 'N/A',
      status: json['status']?.toString() ?? 'inactive',
      amount: (json['amount'] as num?) ?? 0,
      discount: (json['discount'] as num?) ?? 0,
      coupon: json['coupon'],
      startDate: json['startDate']?.toString() ?? '',
      endDate: json['endDate']?.toString() ?? '',
    );
  }
}

class SubscriptionSummary {
  final num totalRevenue;
  final num totalDiscount;
  final num totalProfit;

  SubscriptionSummary({
    required this.totalRevenue,
    required this.totalDiscount,
    required this.totalProfit,
  });

  factory SubscriptionSummary.fromJson(Map<String, dynamic> json) {
    return SubscriptionSummary(
      totalRevenue: (json['totalRevenue'] as num?) ?? 0,
      totalDiscount: (json['totalDiscount'] as num?) ?? 0,
      totalProfit: (json['totalProfit'] as num?) ?? 0,
    );
  }
}

// 2. Payment History Models
class PaymentHistoryResponse {
  final List<PaymentModel> payments;
  final PaymentSummary summary;

  PaymentHistoryResponse({
    required this.payments,
    required this.summary,
  });

  factory PaymentHistoryResponse.fromJson(Map<String, dynamic> json) {
    return PaymentHistoryResponse(
      payments: (json['payments'] as List? ?? [])
          .map((e) => PaymentModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      summary: PaymentSummary.fromJson(
        json['summary'] is Map<String, dynamic>
            ? json['summary'] as Map<String, dynamic>
            : {},
      ),
    );
  }
}

class PaymentModel {
  final String id;
  final String plan;
  final num amount;
  final num discount;
  final dynamic coupon;
  final String status;
  final String paymentDate;

  PaymentModel({
    required this.id,
    required this.plan,
    required this.amount,
    required this.discount,
    required this.coupon,
    required this.status,
    required this.paymentDate,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['_id']?.toString() ?? '',
      plan: json['plan']?.toString() ?? 'N/A',
      amount: (json['amount'] as num?) ?? 0,
      discount: (json['discount'] as num?) ?? 0,
      coupon: json['coupon'],
      status: json['status']?.toString() ?? 'pending',
      paymentDate: json['paymentDate']?.toString() ?? '',
    );
  }
}

class PaymentSummary {
  final num totalRevenue;
  final num totalDiscount;
  final num totalProfit;

  PaymentSummary({
    required this.totalRevenue,
    required this.totalDiscount,
    required this.totalProfit,
  });

  factory PaymentSummary.fromJson(Map<String, dynamic> json) {
    return PaymentSummary(
      totalRevenue: (json['totalRevenue'] as num?) ?? 0,
      totalDiscount: (json['totalDiscount'] as num?) ?? 0,
      totalProfit: (json['totalProfit'] as num?) ?? 0,
    );
  }
}

// 3. Admin Controls Model
class AdminControlsModel {
  final bool aiMentor;
  final bool calendarAI;
  final bool staffManagement;
  final bool promotion;
  final bool canCreateInvoice;
  final bool canViewInvoice;

  AdminControlsModel({
    required this.aiMentor,
    required this.calendarAI,
    required this.staffManagement,
    required this.promotion,
    required this.canCreateInvoice,
    required this.canViewInvoice,
  });

  factory AdminControlsModel.fromJson(Map<String, dynamic> json) {
    return AdminControlsModel(
      aiMentor: json['aiMentor'] is bool ? json['aiMentor'] as bool : false,
      calendarAI: json['calendarAI'] is bool ? json['calendarAI'] as bool : false,
      staffManagement: json['staffManagement'] is bool ? json['staffManagement'] as bool : false,
      promotion: json['promotion'] is bool ? json['promotion'] as bool : false,
      canCreateInvoice: json['canCreateInvoice'] is bool ? json['canCreateInvoice'] as bool : false,
      canViewInvoice: json['canViewInvoice'] is bool ? json['canViewInvoice'] as bool : false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'aiMentor': aiMentor,
      'calendarAI': calendarAI,
      'staffManagement': staffManagement,
      'promotion': promotion,
      'canCreateInvoice': canCreateInvoice,
      'canViewInvoice': canViewInvoice,
    };
  }

  AdminControlsModel copyWith({
    bool? aiMentor,
    bool? calendarAI,
    bool? staffManagement,
    bool? promotion,
    bool? canCreateInvoice,
    bool? canViewInvoice,
  }) {
    return AdminControlsModel(
      aiMentor: aiMentor ?? this.aiMentor,
      calendarAI: calendarAI ?? this.calendarAI,
      staffManagement: staffManagement ?? this.staffManagement,
      promotion: promotion ?? this.promotion,
      canCreateInvoice: canCreateInvoice ?? this.canCreateInvoice,
      canViewInvoice: canViewInvoice ?? this.canViewInvoice,
    );
  }
}
