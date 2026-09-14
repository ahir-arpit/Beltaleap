enum ServiceTypeFilter { all, services, products, packages }

class ServiceProductItem {
  final String id;
  final String name;
  final String type;
  final String category;
  final double price;
  final int? duration;
  final String? badge;
  final String? image;
  final bool isActive;
  final int? durationMinutes;
  final String? description;
  final String? imageUrl;
  final String owner;
  final DateTime createdAt;
  final DateTime updatedAt;

  ServiceProductItem({
    required this.id,
    required this.name,
    required this.type,
    required this.category,
    required this.price,
    this.duration,
    this.badge,
    this.image,
    required this.isActive,
    required this.owner,
    required this.createdAt,
    required this.updatedAt,
    this.durationMinutes,
    this.description,
    this.imageUrl,
  });

  String get typeLabel {
    switch (type.toLowerCase()) {
      case 'service':
        return 'Service';
      case 'product':
        return 'Product';
      case 'package':
        return 'Package';
      default:
        return type;
    }
  }

 factory ServiceProductItem.fromJson(
  Map<String, dynamic> json,
) {
  return ServiceProductItem(
    id:
        json['_id']?.toString() ?? '',

    name:
        json['name']?.toString() ?? '',

    type:
        json['type']?.toString() ?? '',

    category:
        json['category']?.toString() ?? 'other',

    price:
        double.tryParse(
          json['price'].toString(),
        ) ?? 0.0,

    duration:
        int.tryParse(
          json['duration'].toString(),
        ),

    badge:
        json['badge']?.toString(),

    image:
        json['image']?.toString(),

    isActive:
        json['isActive'] ?? true,

    owner:
        json['owner']?.toString() ?? '',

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

    durationMinutes:
        int.tryParse(
          json['durationMinutes'].toString(),
        ),

    description:
        json['description']?.toString(),

    imageUrl:
        json['imageUrl']?.toString(),
  );
}
    Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'type': type,
      'category': category,
      'badge': badge,
      'duration_minutes': durationMinutes ?? duration,
      'description': description,
      'image_url': imageUrl ?? image,
      'isActive': isActive,
    };
  }

  ServiceProductItem copyWith({
    String? id,
    String? name,
    String? type,
    String? category,
    double? price,
    int? duration,
    String? badge,
    String? image,
    bool? isActive,
    String? owner,
    DateTime? createdAt,
    DateTime? updatedAt,
    int? durationMinutes,
    String? description,
    String? imageUrl,
  }) {
    return ServiceProductItem(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      category: category ?? this.category,
      price: price ?? this.price,
      duration: duration ?? this.duration,
      badge: badge ?? this.badge,
      image: image ?? this.image,
      isActive: isActive ?? this.isActive,
      owner: owner ?? this.owner,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
