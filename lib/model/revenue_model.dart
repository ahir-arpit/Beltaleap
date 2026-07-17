class PaymentModel {
  final String id;
  final String clientName;
  final double amount;
  final String date;
  final String status;

  const PaymentModel({
    required this.id,
    required this.clientName,
    required this.amount,
    required this.date,
    required this.status,
  });

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id']?.toString() ?? '',
      clientName: json['client_name'] ?? json['clientName'] ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      date: json['date'] ?? '',
      status: json['status'] ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'client_name': clientName,
        'amount': amount,
        'date': date,
        'status': status,
      };
}