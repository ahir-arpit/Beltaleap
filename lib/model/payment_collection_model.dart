class PaymentCollectionResponse {
  final List<PaymentCollection> payments;
  final Pagination pagination;

  PaymentCollectionResponse({
    required this.payments,
    required this.pagination,
  });

  factory PaymentCollectionResponse.fromJson(Map<String, dynamic> json) {
    List<PaymentCollection> parsedPayments = [];
    if (json['payments'] is List) {
      parsedPayments = (json['payments'] as List)
          .map((e) => PaymentCollection.fromJson(e is Map<String, dynamic> ? e : Map<String, dynamic>.from(e as Map)))
          .toList();
    } else if (json['data'] is List) {
      parsedPayments = (json['data'] as List)
          .map((e) => PaymentCollection.fromJson(e is Map<String, dynamic> ? e : Map<String, dynamic>.from(e as Map)))
          .toList();
    }

    Map<String, dynamic> paginationMap = {};
    if (json['pagination'] is Map) {
      paginationMap = Map<String, dynamic>.from(json['pagination'] as Map);
    }

    return PaymentCollectionResponse(
      payments: parsedPayments,
      pagination: Pagination.fromJson(paginationMap),
    );
  }
}

class PaymentCollection {
  final String id;
  final Salesperson? salesperson;
  final Referral? referral;
  final double amount;
  final String paymentType;
  final String paymentDetails;
  final String notes;
  final String proofImage;
  final DateTime? collectedAt;
  final String? subscriptionId;

  PaymentCollection({
    required this.id,
    this.salesperson,
    this.referral,
    required this.amount,
    required this.paymentType,
    required this.paymentDetails,
    required this.notes,
    required this.proofImage,
    this.collectedAt,
    this.subscriptionId,
  });

  bool get isSubscribed => subscriptionId != null && subscriptionId!.isNotEmpty;

  factory PaymentCollection.fromJson(Map<String, dynamic> json) {
    double parsedAmount = 0.0;
    if (json['amount'] is num) {
      parsedAmount = (json['amount'] as num).toDouble();
    } else if (json['amount'] != null) {
      parsedAmount = double.tryParse(json['amount'].toString()) ?? 0.0;
    }

    DateTime? parsedDate;
    if (json['collectedAt'] != null) {
      parsedDate = DateTime.tryParse(json['collectedAt'].toString());
    } else if (json['createdAt'] != null) {
      parsedDate = DateTime.tryParse(json['createdAt'].toString());
    }

    return PaymentCollection(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      salesperson: json['salesperson'] is Map
          ? Salesperson.fromJson(Map<String, dynamic>.from(json['salesperson'] as Map))
          : null,
      referral: json['referral'] is Map
          ? Referral.fromJson(Map<String, dynamic>.from(json['referral'] as Map))
          : null,
      amount: parsedAmount,
      paymentType: json['paymentType']?.toString() ?? 'cash',
      paymentDetails: json['paymentDetails']?.toString() ?? '',
      notes: json['notes']?.toString() ?? '',
      proofImage: json['proofImage']?.toString() ?? '',
      collectedAt: parsedDate,
      subscriptionId: json['subscriptionId']?.toString(),
    );
  }
}

class Salesperson {
  final String id;
  final String name;
  final String email;
  final String role;

  Salesperson({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
  });

  factory Salesperson.fromJson(Map<String, dynamic> json) {
    return Salesperson(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Unknown',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? 'salesperson',
    );
  }
}

class Referral {
  final String id;
  final String name;
  final String email;
  final String referralCode;
  final String salonName;
  final String ownerName;

  Referral({
    required this.id,
    required this.name,
    required this.email,
    required this.referralCode,
    required this.salonName,
    required this.ownerName,
  });

  factory Referral.fromJson(Map<String, dynamic> json) {
    return Referral(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['ownerName']?.toString() ?? json['salonName']?.toString() ?? 'Client',
      email: json['email']?.toString() ?? '',
      referralCode: json['referralCode']?.toString() ?? json['code']?.toString() ?? '',
      salonName: json['salonName']?.toString() ?? '',
      ownerName: json['ownerName']?.toString() ?? '',
    );
  }
}

class Pagination {
  final int currentPage;
  final int totalPages;
  final int totalItems;
  final bool hasNextPage;
  final bool hasPreviousPage;

  Pagination({
    required this.currentPage,
    required this.totalPages,
    required this.totalItems,
    required this.hasNextPage,
    required this.hasPreviousPage,
  });

  factory Pagination.fromJson(Map<String, dynamic> json) {
    return Pagination(
      currentPage: json['currentPage'] is num ? (json['currentPage'] as num).toInt() : (json['page'] is num ? (json['page'] as num).toInt() : 1),
      totalPages: json['totalPages'] is num ? (json['totalPages'] as num).toInt() : (json['pages'] is num ? (json['pages'] as num).toInt() : 1),
      totalItems: json['totalItems'] is num ? (json['totalItems'] as num).toInt() : (json['total'] is num ? (json['total'] as num).toInt() : 0),
      hasNextPage: json['hasNextPage'] ?? false,
      hasPreviousPage: json['hasPreviousPage'] ?? false,
    );
  }
}
