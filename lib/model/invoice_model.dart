

import 'package:salon_app/model/booking_model.dart';

class InvoiceModel {
  final String id;
  final ClientModel client;
  final double total;
  final String paymentStatus;
  final double amountPaid;
  final double amountDue;
  final String invoiceNumber;
  

  InvoiceModel({
    required this.id,
    required this.client,
    required this.total,
    required this.paymentStatus,
    required this.amountPaid,
    required this.amountDue,
    required this.invoiceNumber,
  });

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    return InvoiceModel(
      id: json['_id'] ?? '',
      client: ClientModel.fromJson(json['client']),
      total: (json['total'] ?? 0).toDouble(),
      paymentStatus: json['paymentStatus'] ?? '',
      amountPaid: (json['amountPaid'] ?? 0).toDouble(),
      amountDue: (json['amountDue'] ?? 0).toDouble(),
      invoiceNumber: json['invoiceNumber'] ?? '',
    );
  }
}