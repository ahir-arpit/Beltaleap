import 'package:salon_app/utils/api_constants.dart';

class ShopOwnerModel {
  final String id;
  final String name;
  final String phone;
  final String email;
  final String businessName;

  ShopOwnerModel({
    required this.id,
    required this.name,
    this.phone = '',
    required this.email,
    this.businessName = '',
  });

  factory ShopOwnerModel.fromJson(dynamic json) {
    if (json is Map<String, dynamic>) {
      return ShopOwnerModel(
        id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
        name: json['name']?.toString() ?? json['fullName']?.toString() ?? json['ownerName']?.toString() ?? '',
        phone: json['phone']?.toString() ?? '',
        email: json['email']?.toString() ?? '',
        businessName: json['businessName']?.toString() ?? '',
      );
    }
    if (json is String) {
      return ShopOwnerModel(id: json, name: '', phone: '', email: '', businessName: '');
    }
    return ShopOwnerModel(id: '', name: '', phone: '', email: '', businessName: '');
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'businessName': businessName,
    };
  }
}

class ShopItemModel {
  final String id;
  final ShopOwnerModel? owner;
  final String title;
  final String? description;
  final String type; // product | class | session | post | event | workshop
  final double price;
  final String? image;
  final int stock;
  final DateTime? date;
  final String? time;
  final String? duration;
  final int? capacity;
  final List<String> tags;
  final String linkType;
  final String externalUrl;
  final String buttonText;
  final String visibility; // public | private
  final bool isActive;
  final bool adminDeleted;
  final String? adminDeletedReason;
  final bool isOwn;
  final String? ownerName;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  ShopItemModel({
    required this.id,
    this.owner,
    required this.title,
    this.description,
    this.type = 'product',
    this.price = 0.0,
    this.image,
    this.stock = 0,
    this.date,
    this.time,
    this.duration,
    this.capacity,
    this.tags = const [],
    this.linkType = 'internal',
    this.externalUrl = '',
    this.buttonText = '',
    this.visibility = 'public',
    this.isActive = true,
    this.adminDeleted = false,
    this.adminDeletedReason,
    this.isOwn = false,
    this.ownerName,
    this.createdAt,
    this.updatedAt,
  });

  factory ShopItemModel.fromJson(Map<String, dynamic> json, {String? currentUserId}) {
    List<String> parsedTags = [];
    if (json['tags'] is List) {
      parsedTags = (json['tags'] as List).map((e) => e.toString()).toList();
    }

    ShopOwnerModel? ownerObj;
    if (json['owner'] is Map<String, dynamic>) {
      ownerObj = ShopOwnerModel.fromJson(json['owner'] as Map<String, dynamic>);
    } else if (json['owner'] is Map) {
      ownerObj = ShopOwnerModel.fromJson(Map<String, dynamic>.from(json['owner']));
    } else if (json['createdBy'] != null) {
      ownerObj = ShopOwnerModel(
        id: json['createdBy']?.toString() ?? '',
        name: json['createdByName']?.toString() ?? json['ownerName']?.toString() ?? '',
        email: '',
      );
    }

    final String ownerIdStr = ownerObj?.id ?? (json['owner']?.toString() ?? '');

    bool ownFlag = json['isOwn'] == true ||
        json['isMine'] == true ||
        json['isOwner'] == true ||
        (currentUserId != null && currentUserId.isNotEmpty && ownerIdStr == currentUserId);

    String? nameOfOwner;
    if (ownFlag) {
      nameOfOwner = 'You';
    } else if (ownerObj != null && (ownerObj.businessName.isNotEmpty || ownerObj.name.isNotEmpty)) {
      nameOfOwner = ownerObj.businessName.isNotEmpty ? ownerObj.businessName : ownerObj.name;
    } else if (json['ownerName'] != null) {
      nameOfOwner = json['ownerName']?.toString();
    } else if (json['owner'] != null) {
      final str = json['owner']?.toString() ?? '';
      nameOfOwner = (str.length >= 18) ? 'Admin' : str;
    }

    return ShopItemModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      owner: ownerObj,
      title: json['title']?.toString() ?? json['name']?.toString() ?? 'Untitled Item',
      description: json['description']?.toString() ?? '',
      type: json['type']?.toString().toLowerCase() ?? 'product',
      price: (json['price'] is num)
          ? (json['price'] as num).toDouble()
          : (double.tryParse(json['price']?.toString() ?? '0') ?? 0.0),
      image: ApiConstants.imageUrl(json['image']?.toString() ?? json['imageUrl']?.toString()),
      stock: (json['stock'] is num)
          ? (json['stock'] as num).toInt()
          : (int.tryParse(json['stock']?.toString() ?? '0') ?? 0),
      date: json['date'] != null ? DateTime.tryParse(json['date'].toString()) : null,
      time: json['time']?.toString() ?? '',
      duration: json['duration']?.toString() ?? '',
      capacity: (json['capacity'] is num)
          ? (json['capacity'] as num).toInt()
          : (int.tryParse(json['capacity']?.toString() ?? '')),
      tags: parsedTags,
      linkType: json['linkType']?.toString() ?? 'internal',
      externalUrl: json['externalUrl']?.toString() ?? '',
      buttonText: json['buttonText']?.toString() ?? '',
      visibility: json['visibility']?.toString().toLowerCase() ?? 'public',
      isActive: json['isActive'] == true || json['isActive']?.toString().toLowerCase() == 'true',
      adminDeleted: json['adminDeleted'] == true,
      adminDeletedReason: json['adminDeletedReason']?.toString(),
      isOwn: ownFlag,
      ownerName: nameOfOwner,
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.tryParse(json['updatedAt'].toString()) : null,
    );
  }

  bool get isMine => isOwn;

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description ?? '',
      'type': type,
      'price': price,
      if (image != null && image!.isNotEmpty) 'image': image,
      'stock': stock,
      'isActive': isActive,
      'visibility': visibility,
      if (date != null) 'date': date!.toIso8601String(),
      if (time != null) 'time': time,
      if (duration != null) 'duration': duration,
      if (capacity != null) 'capacity': capacity,
      'tags': tags,
      'linkType': linkType,
      'externalUrl': externalUrl,
      'buttonText': buttonText,
    };
  }
}
