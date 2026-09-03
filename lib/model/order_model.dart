class OrderBuyer {
  final String? id;
  final String? name;
  final String? phone;
  final String? email;

  OrderBuyer({
    this.id,
    this.name,
    this.phone,
    this.email,
  });

  factory OrderBuyer.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return OrderBuyer(
        id: json['_id']?.toString() ?? json['id']?.toString(),
        name: json['name']?.toString() ?? json['fullName']?.toString() ?? 'Customer',
        phone: json['phone']?.toString() ?? json['mobile']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
      );
    }
    if (json is String) {
      return OrderBuyer(id: json, name: 'Customer');
    }
    return OrderBuyer(name: 'Customer');
  }
}

class OrderItem {
  final String? id;
  final String? title;
  final String? name;
  final int quantity;
  final double price;
  final String? image;

  OrderItem({
    this.id,
    this.title,
    this.name,
    this.quantity = 1,
    this.price = 0.0,
    this.image,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? json['product']?.toString(),
      title: json['title']?.toString() ?? json['name']?.toString() ?? json['productName']?.toString() ?? 'Item',
      name: json['name']?.toString() ?? json['title']?.toString() ?? json['productName']?.toString() ?? 'Item',
      quantity: (json['quantity'] is num)
          ? (json['quantity'] as num).toInt()
          : (int.tryParse(json['quantity']?.toString() ?? '1') ?? 1),
      price: (json['price'] is num)
          ? (json['price'] as num).toDouble()
          : (double.tryParse(json['price']?.toString() ?? '0') ?? 0.0),
      image: json['image']?.toString() ?? json['imageUrl']?.toString(),
    );
  }

  String get displayName {
    if (name != null && name!.isNotEmpty) return name!;
    if (title != null && title!.isNotEmpty) return title!;
    return 'Item';
  }
}

class OrderAddress {
  final String? fullName;
  final String? phone;
  final String? street;
  final String? landmark;
  final String? city;
  final String? state;
  final String? zipCode;
  final String? fullAddress;

  OrderAddress({
    this.fullName,
    this.phone,
    this.street,
    this.landmark,
    this.city,
    this.state,
    this.zipCode,
    this.fullAddress,
  });

  factory OrderAddress.fromJson(dynamic json) {
    if (json is String) {
      return OrderAddress(fullAddress: json);
    }
    if (json is Map<String, dynamic>) {
      final fullName = json['fullName']?.toString() ?? json['name']?.toString() ?? '';
      final phone = json['phone']?.toString() ?? json['mobile']?.toString() ?? '';
      final street = json['street']?.toString() ?? json['address']?.toString() ?? json['line1']?.toString() ?? '';
      final landmark = json['landmark']?.toString() ?? '';
      final city = json['city']?.toString() ?? '';
      final state = json['state']?.toString() ?? '';
      final zipCode = json['zipCode']?.toString() ?? json['zip']?.toString() ?? json['pincode']?.toString() ?? '';

      final parts = [street, city, state, zipCode].where((e) => e.trim().isNotEmpty).toList();
      return OrderAddress(
        fullName: fullName,
        phone: phone,
        street: street,
        landmark: landmark,
        city: city,
        state: state,
        zipCode: zipCode,
        fullAddress: parts.isNotEmpty ? parts.join(', ') : 'N/A',
      );
    }
    return OrderAddress(fullAddress: 'N/A');
  }
}

class OrderSeller {
  final String? id;
  final String? name;
  final String? phone;
  final String? email;

  OrderSeller({
    this.id,
    this.name,
    this.phone,
    this.email,
  });

  factory OrderSeller.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return OrderSeller(
        id: json['_id']?.toString() ?? json['id']?.toString(),
        name: json['name']?.toString() ?? json['fullName']?.toString() ?? 'Seller',
        phone: json['phone']?.toString() ?? json['mobile']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
      );
    }
    if (json is String) {
      return OrderSeller(id: json, name: 'Seller');
    }
    return OrderSeller(name: 'Seller');
  }
}

class ShopOrderModel {
  final String id;
  final OrderBuyer? buyer;
  final String? seller;
  final OrderSeller? sellerInfo;
  final List<OrderItem> items;
  final OrderAddress? address;
  final double totalAmount;
  final String status;
  final String? notes;
  final DateTime? createdAt;

  ShopOrderModel({
    required this.id,
    this.buyer,
    this.seller,
    this.sellerInfo,
    this.items = const [],
    this.address,
    this.totalAmount = 0.0,
    this.status = 'pending',
    this.notes,
    this.createdAt,
  });

  factory ShopOrderModel.fromJson(Map<String, dynamic> json) {
    return ShopOrderModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      buyer: json['buyer'] != null ? OrderBuyer.fromJson(json['buyer']) : null,
      seller: json['seller'] is String ? json['seller'] as String : null,
      sellerInfo: json['seller'] != null ? OrderSeller.fromJson(json['seller']) : null,
      items: json['items'] is List
          ? (json['items'] as List)
              .map((item) => OrderItem.fromJson(item is Map<String, dynamic> ? item : {}))
              .toList()
          : [],
      address: json['address'] != null ? OrderAddress.fromJson(json['address']) : null,
      totalAmount: (json['totalAmount'] is num)
          ? (json['totalAmount'] as num).toDouble()
          : ((json['total'] is num)
              ? (json['total'] as num).toDouble()
              : (double.tryParse(json['totalAmount']?.toString() ?? json['total']?.toString() ?? '0') ?? 0.0)),
      status: json['status']?.toString().toLowerCase() ?? 'pending',
      notes: json['notes']?.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  String get buyerName => buyer?.name ?? 'Customer';
  String get buyerPhone => buyer?.phone ?? 'N/A';
  String get sellerName => sellerInfo?.name ?? 'Admin';
  String get sellerPhone => sellerInfo?.phone ?? '';
  String get sellerEmail => sellerInfo?.email ?? '';
}
