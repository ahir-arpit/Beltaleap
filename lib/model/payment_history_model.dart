class PaymentCollection {
  final String id;
  final String? salesperson;
  final String? referral;
  final double amount;
  final String paymentType;
  final String? paymentDetails;
  final String? proofImage;
  final String? notes;
  final DateTime? collectedAt;
  final DateTime? createdAt;

  PaymentCollection({
    required this.id,
    this.salesperson,
    this.referral,
    required this.amount,
    required this.paymentType,
    this.paymentDetails,
    this.proofImage,
    this.notes,
    this.collectedAt,
    this.createdAt,
  });

  factory PaymentCollection.fromJson(Map<String, dynamic> json) {
    return PaymentCollection(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      salesperson: json['salesperson']?.toString(),
      referral: json['referral']?.toString(),
      amount: double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0,
      paymentType: json['paymentType']?.toString() ?? '',
      paymentDetails: json['paymentDetails']?.toString(),
      proofImage: json['proofImage']?.toString(),
      notes: json['notes']?.toString(),
      collectedAt: json['collectedAt'] != null
          ? DateTime.tryParse(json['collectedAt'].toString())
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}
