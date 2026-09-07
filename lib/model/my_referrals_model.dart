class ReferralOwner {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String referralCode;
  final bool isActive;
  final String? businessName;
  final DateTime? createdAt;

  ReferralOwner({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.referralCode,
    required this.isActive,
    this.businessName,
    this.createdAt,
  });

  String get salonName =>
      (businessName != null && businessName!.trim().isNotEmpty)
          ? businessName!
          : name;

  factory ReferralOwner.fromJson(Map<String, dynamic> json) {
    String? bName;
    if (json['business'] is Map) {
      bName = json['business']['businessName']?.toString();
    } else if (json['business'] != null && json['business'] is String) {
      bName = json['business'].toString();
    } else if (json['businessName'] != null) {
      bName = json['businessName']?.toString();
    } else if (json['salonName'] != null) {
      bName = json['salonName']?.toString();
    }

    return ReferralOwner(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      role: json['role']?.toString() ?? 'owner',
      referralCode: json['referralCode']?.toString() ?? '',
      isActive: json['isActive'] == true || json['isActive'] == 1 || json['isActive'] == 'true',
      businessName: bName,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}
