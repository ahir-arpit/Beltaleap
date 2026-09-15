class AddressModel {
  final String city;
  final String state;
  final String? street;

  AddressModel({
    required this.city,
    required this.state,
    this.street,
  });

  factory AddressModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return AddressModel(city: 'N/A', state: '');
    return AddressModel(
      city: json['city']?.toString() ?? 'N/A',
      state: json['state']?.toString() ?? '',
      street: json['street']?.toString() ?? json['address']?.toString(),
    );
  }
}

class SalonSubscriptionModel {
  final String plan;
  final String status;
  final DateTime? endDate;

  SalonSubscriptionModel({
    required this.plan,
    required this.status,
    this.endDate,
  });

  factory SalonSubscriptionModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return SalonSubscriptionModel(plan: 'None', status: 'not subscribed');
    DateTime? end;
    if (json['endDate'] != null) {
      end = DateTime.tryParse(json['endDate'].toString());
    } else if (json['billingEndDate'] != null) {
      end = DateTime.tryParse(json['billingEndDate'].toString());
    } else if (json['expiresAt'] != null) {
      end = DateTime.tryParse(json['expiresAt'].toString());
    } else if (json['end'] != null) {
      end = DateTime.tryParse(json['end'].toString());
    }
    return SalonSubscriptionModel(
      plan: json['plan']?.toString() ?? json['planName']?.toString() ?? json['name']?.toString() ?? 'None',
      status: json['status']?.toString() ?? '',
      endDate: end,
    );
  }
}

class SalonOwnerModel {
  final String name;
  final String email;
  final String phone;

  SalonOwnerModel({
    required this.name,
    required this.email,
    required this.phone,
  });

  factory SalonOwnerModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return SalonOwnerModel(name: 'N/A', email: '', phone: '');
    return SalonOwnerModel(
      name: json['name']?.toString() ?? json['fullName']?.toString() ?? 'N/A',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? json['phoneNumber']?.toString() ?? '',
    );
  }
}

class SalonStatsModel {
  final int totalBookings;
  final int totalClients;
  final num totalRevenue;
  final int totalServices;
  final num totalAmount;

  SalonStatsModel({
    required this.totalBookings,
    required this.totalClients,
    required this.totalRevenue,
    required this.totalServices,
    required this.totalAmount,
  });

  factory SalonStatsModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return SalonStatsModel(
        totalBookings: 0,
        totalClients: 0,
        totalRevenue: 0,
        totalServices: 0,
        totalAmount: 0,
      );
    }
    return SalonStatsModel(
      totalBookings: (json['totalBookings'] as num?)?.toInt() ?? (json['bookings'] as num?)?.toInt() ?? 0,
      totalClients: (json['totalClients'] as num?)?.toInt() ?? (json['clients'] as num?)?.toInt() ?? 0,
      totalRevenue: (json['totalRevenue'] as num?) ?? (json['revenue'] as num?) ?? 0,
      totalServices: (json['totalServices'] as num?)?.toInt() ?? (json['services'] as num?)?.toInt() ?? 0,
      totalAmount: (json['totalAmount'] as num?) ?? (json['amount'] as num?) ?? 0,
    );
  }
}

class SalonRecentBookingModel {
  final String id;
  final String clientName;
  final String serviceName;
  final String date;
  final num amount;
  final String status;

  SalonRecentBookingModel({
    required this.id,
    required this.clientName,
    required this.serviceName,
    required this.date,
    required this.amount,
    required this.status,
  });

  factory SalonRecentBookingModel.fromJson(Map<String, dynamic> json) {
    return SalonRecentBookingModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      clientName: json['clientName']?.toString() ?? json['client']?.toString() ?? 'Client',
      serviceName: json['serviceName']?.toString() ?? json['service']?.toString() ?? 'Service',
      date: json['date']?.toString() ?? json['createdAt']?.toString() ?? '',
      amount: (json['amount'] as num?) ?? (json['price'] as num?) ?? 0,
      status: json['status']?.toString() ?? 'completed',
    );
  }
}

class AdminSalonModel {
  final String id;
  final String businessName;
  final String description;
  final String? businessImage;
  final bool isActive;
  final AddressModel? address;
  final SalonSubscriptionModel? subscription;
  final SalonOwnerModel? owner;
  final String? phone;
  final String? email;
  final Map<String, dynamic>? businessHours;
  final Map<String, dynamic>? socialLinks;
  final SalonStatsModel? stats;
  final List<SalonRecentBookingModel> recentBookings;

  AdminSalonModel({
    required this.id,
    required this.businessName,
    required this.description,
    this.businessImage,
    required this.isActive,
    this.address,
    this.subscription,
    this.owner,
    this.phone,
    this.email,
    this.businessHours,
    this.socialLinks,
    this.stats,
    this.recentBookings = const [],
  });

  factory AdminSalonModel.fromJson(Map<String, dynamic> json) {
    final rawBookings = json['recentBookings'] as List? ?? json['bookings'] as List? ?? [];
    final bookingsList = rawBookings
        .map((e) => SalonRecentBookingModel.fromJson(e as Map<String, dynamic>))
        .toList();

    return AdminSalonModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      businessName: json['businessName']?.toString() ?? json['name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      businessImage: json['businessImage']?.toString() ?? json['image']?.toString() ?? json['logo']?.toString(),
      isActive: json['isActive'] is bool
          ? json['isActive'] as bool
          : (json['status']?.toString().toLowerCase() != 'inactive'),
      address: json['address'] != null
          ? AddressModel.fromJson(json['address'] as Map<String, dynamic>?)
          : null,
      subscription: json['subscription'] != null
          ? SalonSubscriptionModel.fromJson(json['subscription'] as Map<String, dynamic>?)
          : null,
      owner: json['owner'] != null
          ? SalonOwnerModel.fromJson(json['owner'] as Map<String, dynamic>?)
          : null,
      phone: json['phone']?.toString() ?? json['phoneNumber']?.toString(),
      email: json['email']?.toString(),
      businessHours: json['businessHours'] as Map<String, dynamic>?,
      socialLinks: json['socialLinks'] as Map<String, dynamic>?,
      stats: json['stats'] != null
          ? SalonStatsModel.fromJson(json['stats'] as Map<String, dynamic>?)
          : null,
      recentBookings: bookingsList,
    );
  }
}
