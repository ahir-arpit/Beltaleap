class BookingRequest {
  final String id;
  final String clientName;
  final String clientPhone;
  final String? clientEmail;
  final List<String> services;
  final DateTime date;
  final String time;
  final String status; // "pending" | "accepted" | "rejected"
  final String? notes;
  final String? owner;
  final DateTime createdAt;
  final double totalPrice;

  BookingRequest({
    required this.id,
    required this.clientName,
    required this.clientPhone,
    this.clientEmail,
    required this.services,
    required this.date,
    required this.time,
    required this.status,
    this.notes,
    this.owner,
    required this.createdAt,
    this.totalPrice = 0.0,
  });

  factory BookingRequest.fromJson(Map<String, dynamic> json) {
    List<String> parsedServices = [];
    if (json['services'] != null) {
      if (json['services'] is List) {
        parsedServices = (json['services'] as List).map((e) {
          if (e is Map && e.containsKey('name')) {
            return e['name'].toString();
          }
          return e.toString();
        }).toList();
      }
    }

    DateTime parsedDate;
    if (json['date'] != null) {
      parsedDate = DateTime.tryParse(json['date'].toString()) ?? DateTime.now();
    } else {
      parsedDate = DateTime.now();
    }

    DateTime parsedCreatedAt;
    if (json['createdAt'] != null) {
      parsedCreatedAt =
          DateTime.tryParse(json['createdAt'].toString()) ?? DateTime.now();
    } else {
      parsedCreatedAt = DateTime.now();
    }

    final price = double.tryParse(
          (json['totalPrice'] ?? json['price'] ?? json['amount'] ?? 0).toString(),
        ) ??
        0.0;

    return BookingRequest(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      clientName: json['customerName']?.toString() ??
          json['clientName']?.toString() ??
          json['client']?['name']?.toString() ??
          json['name']?.toString() ??
          '',
      clientPhone: json['customerPhone']?.toString() ??
          json['clientPhone']?.toString() ??
          json['client']?['phone']?.toString() ??
          json['phone']?.toString() ??
          '',
      clientEmail: json['customerEmail']?.toString() ??
          json['clientEmail']?.toString() ??
          json['client']?['email']?.toString() ??
          json['email']?.toString(),
      services: parsedServices,
      date: parsedDate,
      time: json['time']?.toString() ?? '',
      status: json['status']?.toString().trim().toLowerCase() ?? 'pending',
      notes: json['notes']?.toString(),
      owner: json['owner']?.toString(),
      createdAt: parsedCreatedAt,
      totalPrice: price,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'clientName': clientName,
      'clientPhone': clientPhone,
      'clientEmail': clientEmail,
      'services': services,
      'date': date.toIso8601String(),
      'time': time,
      'status': status,
      'notes': notes,
      'owner': owner,
      'createdAt': createdAt.toIso8601String(),
      'totalPrice': totalPrice,
    };
  }
}
