class BookingModel {
  final String id;
  final ClientModel client;
  final List<ServiceItemModel> services;
  final DateTime date;    // schedule booking ahhe bag aaaaaa
  final String time;
  final String status;
  final DateTime? completedAt;
  final int totalDuration;
  final int totalPrice;
  final String notes;
  final String owner;
  final String createdBy;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get clientId => client.id;
  String get clientName => client.name;
  String get clientPhone => client.phone;
  String get clientEmail => client.email;
  String get serviceName => services.isNotEmpty ? services.first.name : '';
  String get service => serviceName;

  BookingModel({
    required this.id,
    required this.client,
    required this.services,
    required this.date,
    required this.time,
    required this.status,
    this.completedAt,
    required this.totalDuration,
    required this.totalPrice,
    required this.notes,
    required this.owner,
    required this.createdBy,
    required this.createdAt,
    required this.updatedAt,
  });

 factory BookingModel.fromJson(Map<String, dynamic> json) {
  return BookingModel(
    id: json['_id']?.toString() ?? '',

    client: ClientModel.fromJson(
      json['client'] ?? {},
    ),

    services:
        (json['services'] as List<dynamic>?)
            ?.map(
              (e) => ServiceItemModel.fromJson(e),
            )
            .toList() ??
        [],

    date:
        DateTime.tryParse(
          json['date']?.toString() ?? '',
        ) ??
        DateTime.now(),

    time:
        json['time']?.toString() ?? '',

    status:
        json['status']?.toString() ?? '',

    completedAt:
        json['completedAt'] != null
            ? DateTime.tryParse(
                json['completedAt'].toString(),
              )
            : null,

    totalDuration:
        int.tryParse(
          json['totalDuration'].toString(),
        ) ?? 0,

    totalPrice:
        int.tryParse(
          json['totalPrice'].toString(),
        ) ?? 0,

    notes:
        json['notes']?.toString() ?? '',

    owner:
        json['owner']?.toString() ?? '',

    createdBy:
        json['createdBy']?.toString() ?? '',

    createdAt:
        DateTime.tryParse(
          json['createdAt']?.toString() ?? '',
        ) ??
        DateTime.now(),

    updatedAt:
        DateTime.tryParse(
          json['updatedAt']?.toString() ?? '',
        ) ??
        DateTime.now(),
  );
}

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'client': client.toJson(),
      'services': services.map((e) => e.toJson()).toList(),
      'date': date.toIso8601String(),
      'time': time,
      'status': status,
      'completedAt': completedAt?.toIso8601String(),
      'totalDuration': totalDuration,
      'totalPrice': totalPrice,
      'notes': notes,
      'owner': owner,
      'createdBy': createdBy,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  Object? operator [](String other) {
    return null;
  }
}

class ClientModel {
  final String id;
  final String name;
  final String phone;
  final String email;

  ClientModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email = '',
  });

  factory ClientModel.fromJson(Map<String, dynamic> json) {
    return ClientModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['fullName']?.toString() ?? '',
      phone: json['phone']?.toString() ?? json['mobile']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'phone': phone,
      'email': email,
    };
  }
}

class ServiceItemModel {
  final String id;
  final ServiceModel service;
  final String name;
  final int price;
  final int duration;

  String get serviceId => service.id.isNotEmpty ? service.id : id;

  ServiceItemModel({
    required this.id,
    required this.service,
    required this.name,
    required this.price,
    required this.duration,
  });

  factory ServiceItemModel.fromJson(Map<String, dynamic> json) {
    return ServiceItemModel(
      id: json['_id'] ?? '',
      service: ServiceModel.fromJson(json['service'] ?? {}),
      name: json['name'] ?? '',
      price: json['price'] ?? 0,
      duration: json['duration'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'service': service.toJson(),
      'name': name,
      'price': price,
      'duration': duration,
    };
  }
}

class ServiceModel {
  final String id;
  final String name;
  final int price;
  final int duration;

  ServiceModel({
    required this.id,
    required this.name,
    required this.price,
    required this.duration,
  });

  factory ServiceModel.fromJson(Map<String, dynamic> json) {
    return ServiceModel(
      id: json['_id'] ?? '',
      name: json['name'] ?? '',
      price: json['price'] ?? 0,
      duration: json['duration'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'price': price,
      'duration': duration,
    };
  }
}
