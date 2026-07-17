
// ============================================================
// FILE: invoice_model.dart
// DESCRIPTION: Invoice Model — matches exact API JSON response
// JSON fields: _id, client, items, subtotal, discountType,
//              discountValue, discountAmount, gstRate, gstAmount,
//              total, paymentStatus, amountPaid, amountDue,
//              invoiceNumber, createdAt, updatedAt
// ============================================================

// ── InvoiceClientRef ─────────────────────────────────────────
// Nested client object inside invoice (not full ClientModel)
class InvoiceClientRef {
  final String id;
  final String name;
  final String phone;
  final String? email; // optional — not all invoices have email

  InvoiceClientRef({
    required this.id,
    required this.name,
    required this.phone,
    this.email,
  });

  factory InvoiceClientRef.fromJson(Map<String, dynamic> json) {
    return InvoiceClientRef(
      id:    json['_id']   ?? '',
      name:  json['name']  ?? '',
      phone: json['phone'] ?? '',
      email: json['email'],         // nullable — safe
    );
  }

  Map<String, dynamic> toJson() => {
    '_id':   id,
    'name':  name,
    'phone': phone,
    if (email != null) 'email': email,
  };
}

// ── InvoiceServiceRef ─────────────────────────────────────────
// Nested service object inside each invoice item
class InvoiceServiceRef {
  final String id;
  final String name;
  final String type;   // "service" | "product" | "package"
  final double price;

  InvoiceServiceRef({
    required this.id,
    required this.name,
    required this.type,
    required this.price,
  });

  factory InvoiceServiceRef.fromJson(Map<String, dynamic> json) {
    return InvoiceServiceRef(
      id:    json['_id']   ?? '',
      name:  json['name']  ?? '',
      type:  json['type']  ?? 'service',
      price: (json['price'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    '_id':   id,
    'name':  name,
    'type':  type,
    'price': price,
  };
}

// ── InvoiceItem ───────────────────────────────────────────────
// Single item inside invoice.items[]
class InvoiceItem {
  final InvoiceServiceRef service;
  final String name;       // denormalized name
  final String type;       // denormalized type
  final double price;      // denormalized price
  final int    quantity;
  final double total;      // price × quantity

  InvoiceItem({
    required this.service,
    required this.name,
    required this.type,
    required this.price,
    required this.quantity,
    required this.total,
  });

  factory InvoiceItem.fromJson(Map<String, dynamic> json) {
    return InvoiceItem(
      service:  InvoiceServiceRef.fromJson(json['service'] ?? {}),
      name:     json['name']     ?? '',
      type:     json['type']     ?? 'service',
      price:    (json['price']    ?? 0).toDouble(),
      quantity: (json['quantity'] ?? 1).toInt(),
      total:    (json['total']    ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() => {
    'service':  service.toJson(),
    'name':     name,
    'type':     type,
    'price':    price,
    'quantity': quantity,
    'total':    total,
  };
}

// ── InvoiceModel ──────────────────────────────────────────────
// Main Invoice Model — maps 1:1 with API JSON
class InvoiceModel {
  final String           id;
  final String           invoiceNumber;  // "INV000019"
  final InvoiceClientRef client;
  final List<InvoiceItem> items;

  // Financials
  final double subtotal;
  final String discountType;    // "percentage" | "flat"
  final double discountValue;   // e.g. 5 (percent) or 50 (flat ₹)
  final double discountAmount;  // computed amount deducted
  final double gstRate;         // e.g. 18 (%)
  final double gstAmount;       // computed GST amount
  final double total;           // final invoice total

  // Payment
  final String paymentStatus;  // "paid" | "partial" | "pending"
  final double amountPaid;
  final double amountDue;

  // Meta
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

  // ── fromJson ──────────────────────────────────────────────────
  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    return InvoiceModel(
      id:             json['_id']           ?? '',
      invoiceNumber:  json['invoiceNumber'] ?? '',
      client:         InvoiceClientRef.fromJson(json['client'] ?? {}),
      items:          (json['items'] as List<dynamic>? ?? [])
                        .map((i) => InvoiceItem.fromJson(i))
                        .toList(),
      subtotal:       (json['subtotal']       ?? 0).toDouble(),
      discountType:   json['discountType']   ?? 'percentage',
      discountValue:  (json['discountValue']  ?? 0).toDouble(),
      discountAmount: (json['discountAmount'] ?? 0).toDouble(),
      gstRate:        (json['gstRate']        ?? 0).toDouble(),
      gstAmount:      (json['gstAmount']      ?? 0).toDouble(),
      total:          (json['total']          ?? 0).toDouble(),
      paymentStatus:  json['paymentStatus']  ?? 'pending',
      amountPaid:     (json['amountPaid']     ?? 0).toDouble(),
      amountDue:      (json['amountDue']      ?? 0).toDouble(),
      owner:          json['owner']          ?? '',
      createdBy:      json['createdBy']      ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
      updatedAt: DateTime.tryParse(json['updatedAt'] ?? '') ?? DateTime.now(),
    );
  }

  // ── toJson ────────────────────────────────────────────────────
  Map<String, dynamic> toJson() => {
    '_id':            id,
    'invoiceNumber':  invoiceNumber,
    'client':         client.toJson(),
    'items':          items.map((i) => i.toJson()).toList(),
    'subtotal':       subtotal,
    'discountType':   discountType,
    'discountValue':  discountValue,
    'discountAmount': discountAmount,
    'gstRate':        gstRate,
    'gstAmount':      gstAmount,
    'total':          total,
    'paymentStatus':  paymentStatus,
    'amountPaid':     amountPaid,
    'amountDue':      amountDue,
    'owner':          owner,
    'createdBy':      createdBy,
    'createdAt':      createdAt.toIso8601String(),
    'updatedAt':      updatedAt.toIso8601String(),
  };

  // ── Display Helpers ───────────────────────────────────────────

  /// Formatted invoice number: "#INV000019"
  String get displayNumber => '#$invoiceNumber';

  /// Capitalized status: "Paid" | "Partial" | "Pending"
  String get displayStatus {
    if (paymentStatus.isEmpty) return 'Pending';
    return paymentStatus[0].toUpperCase() + paymentStatus.substring(1);
  }

  /// Formatted date: "May 28, 2026"
  String get displayDate {
    const months = [
      'Jan','Feb','Mar','Apr','May','Jun',
      'Jul','Aug','Sep','Oct','Nov','Dec'
    ];
    return '${months[createdAt.month - 1]} ${createdAt.day}, ${createdAt.year}';
  }

  /// Total formatted: "₹224"
  String get displayTotal => '₹${total.toStringAsFixed(0)}';

  /// Amount paid formatted: "₹209"
  String get displayAmountPaid => '₹${amountPaid.toStringAsFixed(0)}';

  /// Amount due formatted: "₹15"
  String get displayAmountDue => '₹${amountDue.toStringAsFixed(0)}';
}
