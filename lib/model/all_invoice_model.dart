// ============================================================
// FILE: all_invoice_model.dart
// DESCRIPTION: Robust Invoice Models — maps 1:1 with API JSON
// ============================================================

class InvoiceClientRef {
  final String id;
  final String name;
  final String phone;
  final String? email;

  InvoiceClientRef({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
  });

  factory InvoiceClientRef.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return InvoiceClientRef(
        id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? 'Client',
        phone: json['phone']?.toString() ?? '',
        email: json['email']?.toString(),
      );
    } else if (json is String) {
      return InvoiceClientRef(
        id: json,
        name: 'Client',
        phone: '',
      );
    }
    return InvoiceClientRef(id: '', name: 'Client', phone: '');
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'name': name,
        'phone': phone,
        if (email != null) 'email': email,
      };
}

class InvoiceServiceRef {
  final String id;
  final String name;
  final String type;
  final double price;

  InvoiceServiceRef({
    required this.id,
    required this.name,
    required this.type,
    required this.price,
  });

  factory InvoiceServiceRef.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return InvoiceServiceRef(
        id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? 'Service',
        type: json['type']?.toString() ?? 'service',
        price: (json['price'] as num?)?.toDouble() ?? 0.0,
      );
    } else if (json is String) {
      return InvoiceServiceRef(
        id: json,
        name: 'Service',
        type: 'service',
        price: 0.0,
      );
    }
    return InvoiceServiceRef(id: '', name: 'Service', type: 'service', price: 0.0);
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'name': name,
        'type': type,
        'price': price,
      };
}

class InvoiceItem {
  final InvoiceServiceRef service;
  final String name;
  final String type;
  final double price;
  final int quantity;
  final double total;

  InvoiceItem({
    required this.service,
    required this.name,
    required this.type,
    required this.price,
    required this.quantity,
    required this.total,
  });

  factory InvoiceItem.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return InvoiceItem(
        service: InvoiceServiceRef.fromJson(json['service']),
        name: json['name']?.toString() ?? '',
        type: json['type']?.toString() ?? 'service',
        price: (json['price'] as num?)?.toDouble() ?? 0.0,
        quantity: (json['quantity'] as num?)?.toInt() ?? 1,
        total: (json['total'] as num?)?.toDouble() ?? 0.0,
      );
    }
    return InvoiceItem(
      service: InvoiceServiceRef.fromJson(null),
      name: '',
      type: 'service',
      price: 0.0,
      quantity: 1,
      total: 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'service': service.toJson(),
        'name': name,
        'type': type,
        'price': price,
        'quantity': quantity,
        'total': total,
      };
}

class InvoiceModel {
  final String id;
  final String invoiceNumber;
  final InvoiceClientRef client;
  final List<InvoiceItem> items;

  final double subtotal;
  final String discountType;
  final double discountValue;
  final double discountAmount;
  final double gstRate;
  final double gstAmount;
  final double total;

  final String paymentStatus;
  final double amountPaid;
  final double amountDue;

  final String owner;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  InvoiceModel({
    required this.id,
    required this.invoiceNumber,
    required this.client,
    required this.items,
    required this.subtotal,
    required this.discountType,
    required this.discountValue,
    required this.discountAmount,
    required this.gstRate,
    required this.gstAmount,
    required this.total,
    required this.paymentStatus,
    required this.amountPaid,
    required this.amountDue,
    required this.owner,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    return InvoiceModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      invoiceNumber: json['invoiceNumber']?.toString() ?? json['invoice_number']?.toString() ?? '',
      client: InvoiceClientRef.fromJson(json['client']),
      items: (json['items'] is List)
          ? (json['items'] as List).map((i) => InvoiceItem.fromJson(i)).toList()
          : [],
      subtotal: (json['subtotal'] as num?)?.toDouble() ?? 0.0,
      discountType: json['discountType']?.toString() ?? 'percentage',
      discountValue: (json['discountValue'] as num?)?.toDouble() ?? 0.0,
      discountAmount: (json['discountAmount'] as num?)?.toDouble() ?? 0.0,
      gstRate: (json['gstRate'] as num?)?.toDouble() ?? 0.0,
      gstAmount: (json['gstAmount'] as num?)?.toDouble() ?? 0.0,
      total: (json['total'] as num?)?.toDouble() ?? 0.0,
      paymentStatus: json['paymentStatus']?.toString() ?? json['status']?.toString() ?? 'pending',
      amountPaid: (json['amountPaid'] as num?)?.toDouble() ?? 0.0,
      amountDue: (json['amountDue'] as num?)?.toDouble() ?? 0.0,
      owner: json['owner']?.toString() ?? '',
      createdBy: json['createdBy']?.toString() ?? '',
      createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        '_id': id,
        'invoiceNumber': invoiceNumber,
        'client': client.toJson(),
        'items': items.map((i) => i.toJson()).toList(),
        'subtotal': subtotal,
        'discountType': discountType,
        'discountValue': discountValue,
        'discountAmount': discountAmount,
        'gstRate': gstRate,
        'gstAmount': gstAmount,
        'total': total,
        'paymentStatus': paymentStatus,
        'amountPaid': amountPaid,
        'amountDue': amountDue,
        'owner': owner,
        'createdBy': createdBy,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  String get displayNumber => '#$invoiceNumber';

  String get displayStatus {
    if (paymentStatus.isEmpty) return 'Pending';
    return paymentStatus[0].toUpperCase() + paymentStatus.substring(1);
  }

  String get displayDate {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${months[createdAt.month - 1]} ${createdAt.day}, ${createdAt.year}';
  }

  String get displayTotal => '₹${total.toStringAsFixed(0)}';
  String get displayAmountPaid => '₹${amountPaid.toStringAsFixed(0)}';
  String get displayAmountDue => '₹${amountDue.toStringAsFixed(0)}';
}
