class SubscriptionPayment {
  final String id;
  final String plan;
  final double amount;
  final double discount;
  final String? coupon;
  final String status;
  final DateTime paymentDate;
  final PaymentOwner owner;
  final bool fromCollection;
  final String? collectionId;

  SubscriptionPayment({
    required this.id,
    required this.plan,
    required this.amount,
    required this.discount,
    this.coupon,
    required this.status,
    required this.paymentDate,
    required this.owner,
    this.fromCollection = false,
    this.collectionId,
  });

  DateTime get createdAt => paymentDate;
  String get ownerId => owner.id;

  factory SubscriptionPayment.fromJson(Map<String, dynamic> json) {
    final rawOwner = json['owner'] ?? json['user'] ?? json['client'] ?? {};

    final isFromCollection = json['fromCollection'] is bool
        ? json['fromCollection'] as bool
        : (json['fromCollection']?.toString().toLowerCase() == 'true' ||
            json['collectionId'] != null);

    return SubscriptionPayment(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      plan: json['plan']?.toString() ?? '',
      amount: _toDouble(json['amount'] ?? json['price'] ?? json['total']),
      discount: _toDouble(json['discount'] ?? json['discountAmount']),
      coupon: json['coupon']?.toString() ?? json['couponCode']?.toString() ?? json['promoCode']?.toString(),
      status: json['status']?.toString() ?? '',
      paymentDate: DateTime.tryParse(
            json['paymentDate']?.toString() ?? json['createdAt']?.toString() ?? '',
          ) ??
          DateTime.now(),
      owner: PaymentOwner.fromJson(
        Map<String, dynamic>.from(
          rawOwner is Map ? rawOwner : {},
        ),
      ),
      fromCollection: isFromCollection,
      collectionId: json['collectionId']?.toString(),
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}

class PaymentOwner {
  final String id;
  final String name;
  final String email;

  PaymentOwner({
    required this.id,
    required this.name,
    required this.email,
  });

  factory PaymentOwner.fromJson(Map<String, dynamic> json) {
    return PaymentOwner(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['fullName']?.toString() ?? json['clientName']?.toString() ?? '',
      email: json['email']?.toString() ?? json['clientEmail']?.toString() ?? '',
    );
  }
}

class PaymentSummary {
  final double totalRevenue;
  final double totalDiscount;
  final double totalProfit;

  PaymentSummary({
    required this.totalRevenue,
    required this.totalDiscount,
    required this.totalProfit,
  });

  factory PaymentSummary.fromJson(Map<String, dynamic> json) {
    return PaymentSummary(
      totalRevenue: _toDouble(json['totalRevenue'] ?? json['revenue'] ?? json['total_revenue']),
      totalDiscount: _toDouble(json['totalDiscount'] ?? json['discount'] ?? json['total_discount']),
      totalProfit: _toDouble(json['totalProfit'] ?? json['profit'] ?? json['total_profit']),
    );
  }

  static double _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}

class SubscriptionPaymentsResponse {
  final List<SubscriptionPayment> payments;
  final PaymentSummary summary;

  SubscriptionPaymentsResponse({
    required this.payments,
    required this.summary,
  });

  factory SubscriptionPaymentsResponse.fromJson(Map<String, dynamic> json) {
    return SubscriptionPaymentsResponse.fromDynamic(json);
  }

  factory SubscriptionPaymentsResponse.fromDynamic(dynamic json) {
    List rawPayments = [];
    Map<String, dynamic> summaryMap = {};

    if (json is List) {
      rawPayments = json;
    } else if (json is Map) {
      final mapData = Map<String, dynamic>.from(json);
      if (mapData['payments'] is List) {
        rawPayments = mapData['payments'] as List;
      } else if (mapData['data'] is List) {
        rawPayments = mapData['data'] as List;
      } else if (mapData['items'] is List) {
        rawPayments = mapData['items'] as List;
      }

      if (mapData['summary'] is Map) {
        summaryMap = Map<String, dynamic>.from(mapData['summary']);
      } else {
        summaryMap = mapData;
      }
    }

    final parsedPayments = rawPayments
        .whereType<Map>()
        .map((e) => SubscriptionPayment.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    double rev = PaymentSummary._toDouble(summaryMap['totalRevenue'] ?? summaryMap['revenue']);
    double disc = PaymentSummary._toDouble(summaryMap['totalDiscount'] ?? summaryMap['discount']);
    double prof = PaymentSummary._toDouble(summaryMap['totalProfit'] ?? summaryMap['profit']);

    if (rev == 0 && parsedPayments.isNotEmpty) {
      rev = parsedPayments.fold(0.0, (sum, p) => sum + p.amount);
      disc = parsedPayments.fold(0.0, (sum, p) => sum + p.discount);
      prof = rev - disc;
    }

    return SubscriptionPaymentsResponse(
      payments: parsedPayments,
      summary: PaymentSummary(
        totalRevenue: rev,
        totalDiscount: disc,
        totalProfit: prof,
      ),
    );
  }
}

typedef SubscriptionPaymentResponse = SubscriptionPaymentsResponse;
