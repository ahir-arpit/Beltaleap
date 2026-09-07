class OwnerModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String? owner;
  final String? business;
  final String? businessName;
  final String referralCode;
  final String? referredBy;
  final bool isActive;

  OwnerModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    this.owner,
    this.business,
    this.businessName,
    required this.referralCode,
    this.referredBy,
    required this.isActive,
  });

  factory OwnerModel.fromJson(Map<String, dynamic> json) {
    return OwnerModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ?? '',
      role: json['role']?.toString() ?? 'owner',
      owner: json['owner']?.toString(),
      business: json['business']?.toString(),
      businessName: json['businessName']?.toString(),
      referralCode: json['referralCode']?.toString() ?? '',
      referredBy: json['referredBy']?.toString(),
      isActive: json['isActive'] == true || json['isActive'] == 'true',
    );
  }
}
