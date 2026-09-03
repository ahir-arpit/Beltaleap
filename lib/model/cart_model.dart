import 'package:salon_app/utils/api_constants.dart';

class CartShopItem {
  final String id;
  final String title;
  final double price;
  final String? image;

  CartShopItem({
    required this.id,
    required this.title,
    this.price = 0.0,
    this.image,
  });

  factory CartShopItem.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return CartShopItem(
        id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
        title: json['title']?.toString() ?? json['name']?.toString() ?? 'Shop Item',
        price: (json['price'] is num)
            ? (json['price'] as num).toDouble()
            : (double.tryParse(json['price']?.toString() ?? '0') ?? 0.0),
        image: ApiConstants.imageUrl(json['image']?.toString() ?? json['imageUrl']?.toString()),
      );
    }
    if (json is String) {
      return CartShopItem(id: json, title: 'Shop Item');
    }
    return CartShopItem(id: '', title: 'Shop Item');
  }
}

class CartOwner {
  final String? id;
  final String? name;
  final String? phone;
  final String? email;
  final String? businessName;

  CartOwner({
    this.id,
    this.name,
    this.phone,
    this.email,
    this.businessName,
  });

  factory CartOwner.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return CartOwner(
        id: json['_id']?.toString() ?? json['id']?.toString(),
        name: json['name']?.toString() ?? 'Seller',
        phone: json['phone']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        businessName: json['businessName']?.toString() ?? '',
      );
    }
    if (json is String) {
      return CartOwner(id: json, name: 'Seller');
    }
    return CartOwner(name: 'Seller');
  }
}

class CartItemModel {
  final String id;
  final CartShopItem shopItem;
  final CartOwner? owner;
  final int quantity;
  final String? notes;
  final DateTime? createdAt;

  CartItemModel({
    required this.id,
    required this.shopItem,
    this.owner,
    this.quantity = 1,
    this.notes,
    this.createdAt,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      shopItem: CartShopItem.fromJson(json['shopItem']),
      owner: json['owner'] != null ? CartOwner.fromJson(json['owner']) : null,
      quantity: (json['quantity'] is num)
          ? (json['quantity'] as num).toInt()
          : (int.tryParse(json['quantity']?.toString() ?? '1') ?? 1),
      notes: json['notes']?.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  double get totalPrice => shopItem.price * quantity;
}

class CartResponseModel {
  final List<CartItemModel> items;
  final double totalAmount;
  final int count;

  CartResponseModel({
    this.items = const [],
    this.totalAmount = 0.0,
    this.count = 0,
  });

  factory CartResponseModel.fromJson(Map<String, dynamic> json) {
    List<CartItemModel> parsedItems = [];
    if (json['items'] is List) {
      parsedItems = (json['items'] as List)
          .map((item) => CartItemModel.fromJson(item is Map<String, dynamic> ? item : {}))
          .toList();
    }

    final total = (json['totalAmount'] is num)
        ? (json['totalAmount'] as num).toDouble()
        : ((json['total'] is num)
            ? (json['total'] as num).toDouble()
            : (double.tryParse(json['totalAmount']?.toString() ?? json['total']?.toString() ?? '0') ?? 0.0));

    final countVal = (json['count'] is num)
        ? (json['count'] as num).toInt()
        : (json['itemCount'] is num)
            ? (json['itemCount'] as num).toInt()
            : parsedItems.length;

    return CartResponseModel(
      items: parsedItems,
      totalAmount: total,
      count: countVal,
    );
  }
}
