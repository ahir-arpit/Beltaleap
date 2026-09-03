class ProfileModel {
  final String? id;
  final String? name;
  final String? email;
  final String? phone;
  final String? role;
  final String? profileImage;
  final String? bannerImage;
  final String? businessImage;
  final String? dateOfBirth;
  final String? businessName;
  final String? street;
  final String? city;
  final String? state;
  final String? zipCode;

  ProfileModel({
    this.id,
    this.name,
    this.email,
    this.phone,
    this.role,
    this.profileImage,
    this.bannerImage,
    this.businessImage,
    this.dateOfBirth,
    this.businessName,
    this.street,
    this.city,
    this.state,
    this.zipCode,
  });

  String? get image => profileImage;

  String? get location {
    if (city != null && city!.isNotEmpty) return city;
    if (state != null && state!.isNotEmpty) return state;
    return null;
  }

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    final address = json['address'] is Map<String, dynamic>
        ? json['address'] as Map<String, dynamic>
        : null;
    final owner = json['owner'] is Map<String, dynamic>
        ? json['owner'] as Map<String, dynamic>
        : null;

    final imgUrl = json['profileImage']?.toString() ??
        json['avatar']?.toString() ??
        json['image']?.toString() ??
        owner?['profileImage']?.toString() ??
        owner?['avatar']?.toString();

    final bannerUrl = json['bannerImage']?.toString() ??
        json['banner']?.toString() ??
        json['business']?['bannerImage']?.toString();

    final bizUrl = json['businessImage']?.toString() ??
        json['businessPicture']?.toString() ??
        json['logo']?.toString() ??
        json['businessLogo']?.toString() ??
        json['business']?['logo']?.toString();

    return ProfileModel(
      id: json['_id']?.toString() ?? json['id']?.toString(),
      name: json['name']?.toString() ?? owner?['name']?.toString(),
      email: json['email']?.toString() ?? owner?['email']?.toString(),
      phone: json['phone']?.toString() ?? owner?['phone']?.toString(),
      role: json['role']?.toString() ?? owner?['role']?.toString(),
      profileImage: imgUrl,
      bannerImage: bannerUrl,
      businessImage: bizUrl,
      dateOfBirth: json['dateOfBirth']?.toString(),
      businessName: json['businessName']?.toString() ?? json['business']?['businessName']?.toString(),
      street: address?['street']?.toString(),
      city: address?['city']?.toString(),
      state: address?['state']?.toString(),
      zipCode: address?['zipCode']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (dateOfBirth != null) 'dateOfBirth': dateOfBirth,
      'address': {
        if (street != null) 'street': street,
        if (city != null) 'city': city,
        if (state != null) 'state': state,
        if (zipCode != null) 'zipCode': zipCode,
      },
    };
  }
}
