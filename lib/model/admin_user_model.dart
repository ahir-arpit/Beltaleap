class AdminUserModel {
  final String id;
  final String name;
  final String? subtitle;
  final String? avatar;
  final String email;
  final String phone;
  final String role;
  final String? subscription;
  final bool isActive;
  final String? referredBy;
  final DateTime? createdAt;

  AdminUserModel({
    required this.id,
    required this.name,
    this.subtitle,
    this.avatar,
    required this.email,
    required this.phone,
    required this.role,
    this.subscription,
    required this.isActive,
    this.referredBy,
    this.createdAt,
  });

  factory AdminUserModel.fromJson(Map<String, dynamic> json) {
    String? subText;
    if (json['subscription'] != null) {
      if (json['subscription'] is Map) {
        final subMap = json['subscription'] as Map<String, dynamic>;
        subText = subMap['plan']?.toString() ??
            subMap['name']?.toString() ??
            subMap['planName']?.toString() ??
            subMap['title']?.toString();
      } else if (json['subscription'] is String) {
        subText = json['subscription'].toString();
      }
    }
    subText ??= json['planName']?.toString();

    final avatarUrl = json['avatar']?.toString() ??
        json['profilePicture']?.toString() ??
        json['image']?.toString() ??
        json['photo']?.toString() ??
        json['avatarUrl']?.toString();

    final subtitleText = json['subtitle']?.toString() ??
        json['subTitle']?.toString() ??
        json['designation']?.toString() ??
        json['position']?.toString() ??
        json['title']?.toString();

    return AdminUserModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['fullName']?.toString() ?? 'User',
      subtitle: subtitleText,
      avatar: avatarUrl,
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? json['phoneNumber']?.toString() ?? '',
      role: json['role']?.toString() ?? 'User',
      subscription: subText,
      isActive: json['isActive'] is bool
          ? json['isActive'] as bool
          : (json['status']?.toString().toLowerCase() != 'inactive'),
      referredBy: json['referredBy']?.toString() ?? json['referred_by']?.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'subtitle': subtitle,
      'avatar': avatar,
      'email': email,
      'phone': phone,
      'role': role,
      'subscription': subscription,
      'isActive': isActive,
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
