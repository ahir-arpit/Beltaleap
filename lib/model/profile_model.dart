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
    if (city != null && city!.trim().isNotEmpty && city!.trim().toLowerCase() != 'null') {
      return city!.trim();
    }
    if (state != null && state!.trim().isNotEmpty && state!.trim().toLowerCase() != 'null') {
      return state!.trim();
    }
    if (street != null && street!.trim().isNotEmpty && street!.trim().toLowerCase() != 'null') {
      return street!.trim();
    }
    return null;
  }

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    final addressObj = json['address'];
    final Map<String, dynamic>? address = addressObj is Map<String, dynamic>
        ? addressObj
        : (json['business'] is Map && (json['business'] as Map)['address'] is Map)
            ? Map<String, dynamic>.from((json['business'] as Map)['address'] as Map)
            : null;

    final owner = json['owner'] is Map<String, dynamic>
        ? json['owner'] as Map<String, dynamic>
        : null;

    final biz = json['business'] is Map<String, dynamic>
        ? json['business'] as Map<String, dynamic>
        : null;

    final String? addressStr = addressObj is String && addressObj.trim().isNotEmpty
        ? addressObj.trim()
        : (biz?['address'] is String && biz!['address'].toString().trim().isNotEmpty)
            ? biz['address'].toString().trim()
            : null;

    final imgUrl = json['profileImage']?.toString() ??
        json['avatar']?.toString() ??
        json['image']?.toString() ??
        owner?['profileImage']?.toString() ??
        owner?['avatar']?.toString();

    final bannerUrl = json['bannerImage']?.toString() ??
        json['banner']?.toString() ??
        biz?['bannerImage']?.toString();

    final bizUrl = json['businessImage']?.toString() ??
        json['businessPicture']?.toString() ??
        json['logo']?.toString() ??
        json['businessLogo']?.toString() ??
        biz?['businessImage']?.toString() ??
        biz?['logo']?.toString();

    final parsedCity = address?['city']?.toString() ??
        json['city']?.toString() ??
        json['location']?.toString() ??
        json['businessLocation']?.toString() ??
        json['salonLocation']?.toString() ??
        biz?['city']?.toString() ??
        biz?['location']?.toString() ??
        owner?['city']?.toString() ??
        owner?['location']?.toString() ??
        addressStr;

    final parsedState = address?['state']?.toString() ??
        json['state']?.toString() ??
        biz?['state']?.toString() ??
        owner?['state']?.toString();

    final parsedStreet = address?['street']?.toString() ??
        json['street']?.toString() ??
        biz?['street']?.toString();

    final parsedZip = address?['zipCode']?.toString() ??
        address?['pincode']?.toString() ??
        json['zipCode']?.toString() ??
        json['pincode']?.toString();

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
      businessName: json['businessName']?.toString() ?? biz?['businessName']?.toString(),
      street: parsedStreet,
      city: parsedCity,
      state: parsedState,
      zipCode: parsedZip,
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
