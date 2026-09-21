class BusinessModel {
  String? id;
  String? businessName;
  Owner? owner;
  BusinessContact? businessContact;
  Address? address;
  BusinessHours? businessHours;
  SocialMedia? socialMedia;
  String? bannerImage;
  String? businessImage;
  bool? isActive;
  String? createdAt;
  String? updatedAt;
  int? v;

  BusinessModel({
    this.id,
    this.businessName,
    this.owner,
    this.businessContact,
    this.address,
    this.businessHours,
    this.socialMedia,
    this.bannerImage,
    this.businessImage,
    this.isActive,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory BusinessModel.fromJson(Map<String, dynamic> rawJson) {
    final Map<String, dynamic> json = (rawJson['business'] is Map)
        ? Map<String, dynamic>.from(rawJson['business'] as Map)
        : (rawJson['data'] is Map)
            ? Map<String, dynamic>.from(rawJson['data'] as Map)
            : rawJson;

    final ownerMap = json['owner'] ?? rawJson['owner'] ?? rawJson['user'] ?? json['user'];
    final ownerObj = ownerMap is Map ? Owner.fromJson(Map<String, dynamic>.from(ownerMap)) : null;

    Map<String, dynamic>? contactJson;
    if (json['businessContact'] is Map) {
      contactJson = Map<String, dynamic>.from(json['businessContact'] as Map);
    } else if (rawJson['businessContact'] is Map) {
      contactJson = Map<String, dynamic>.from(rawJson['businessContact'] as Map);
    } else if (json['contact'] is Map) {
      contactJson = Map<String, dynamic>.from(json['contact'] as Map);
    }

    final phoneVal = contactJson?['phone']?.toString() ??
        json['phone']?.toString() ??
        json['businessPhone']?.toString() ??
        rawJson['phone']?.toString() ??
        rawJson['businessPhone']?.toString() ??
        ownerObj?.phone;

    final emailVal = contactJson?['email']?.toString() ??
        json['email']?.toString() ??
        json['businessEmail']?.toString() ??
        rawJson['email']?.toString() ??
        rawJson['businessEmail']?.toString() ??
        ownerObj?.email;

    final websiteVal = contactJson?['website']?.toString() ??
        json['website']?.toString() ??
        json['businessWebsite']?.toString() ??
        rawJson['website']?.toString();

    final contact = BusinessContact(
      phone: (phoneVal != null && phoneVal.toLowerCase() != 'null') ? phoneVal : null,
      email: (emailVal != null && emailVal.toLowerCase() != 'null') ? emailVal : null,
      website: (websiteVal != null && websiteVal.toLowerCase() != 'null') ? websiteVal : null,
    );

    final addressData = json['address'] ?? json['businessAddress'] ?? rawJson['address'];

    final String? parsedId = (json['business'] is Map
            ? (json['business']['_id'] ?? json['business']['id'])?.toString()
            : null) ??
        (rawJson['business'] is Map
            ? (rawJson['business']['_id'] ?? rawJson['business']['id'])?.toString()
            : null) ??
        (json['business'] is String && (json['business'] as String).isNotEmpty
            ? json['business'] as String
            : null) ??
        (rawJson['business'] is String && (rawJson['business'] as String).isNotEmpty
            ? rawJson['business'] as String
            : null) ??
        (json['owner'] is Map && json['owner']['business'] != null && json['owner']['business'].toString().isNotEmpty
            ? (json['owner']['business'] is Map ? (json['owner']['business']['_id'] ?? json['owner']['business']['id'])?.toString() : json['owner']['business']?.toString())
            : null) ??
        (rawJson['owner'] is Map && rawJson['owner']['business'] != null && rawJson['owner']['business'].toString().isNotEmpty
            ? (rawJson['owner']['business'] is Map ? (rawJson['owner']['business']['_id'] ?? rawJson['owner']['business']['id'])?.toString() : rawJson['owner']['business']?.toString())
            : null) ??
        json['businessId']?.toString() ??
        rawJson['businessId']?.toString() ??
        (rawJson['data'] is Map && rawJson['data']['business'] is Map
            ? (rawJson['data']['business']['_id'] ?? rawJson['data']['business']['id'])?.toString()
            : null) ??
        (rawJson['data'] is Map && rawJson['data']['business'] is String && (rawJson['data']['business'] as String).isNotEmpty
            ? rawJson['data']['business'] as String
            : null) ??
        (rawJson['data'] is Map ? (rawJson['data']['businessId'] ?? rawJson['data']['_id'] ?? rawJson['data']['id'])?.toString() : null) ??
        json['_id']?.toString() ??
        json['id']?.toString() ??
        rawJson['_id']?.toString() ??
        rawJson['id']?.toString();

    return BusinessModel(
      id: parsedId,
      businessName: json['businessName'] ?? json['name'] ?? rawJson['businessName'] ?? rawJson['name'],
      owner: ownerObj,
      businessContact: contact,
      address: addressData is Map 
          ? Address.fromJson(Map<String, dynamic>.from(addressData)) 
          : null,
      businessHours: (json['businessHours'] ?? rawJson['businessHours']) != null 
          ? BusinessHours.fromJson(json['businessHours'] ?? rawJson['businessHours']) 
          : null,
      socialMedia: json['socialMedia'] != null 
          ? SocialMedia.fromJson(json['socialMedia']) 
          : null,
      bannerImage: json['bannerImage']?.toString() ??
          json['banner']?.toString() ??
          rawJson['bannerImage']?.toString(),
      businessImage: json['businessImage']?.toString() ??
          json['businessPicture']?.toString() ??
          json['logo']?.toString() ??
          json['businessLogo']?.toString() ??
          rawJson['businessImage']?.toString(),
      isActive: json['isActive'],
      createdAt: json['createdAt'],
      updatedAt: json['updatedAt'],
      v: json['__v'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'businessName': businessName,
      'owner': owner?.toJson(),
      'businessContact': businessContact?.toJson(),
      'address': address?.toJson(),
      'businessHours': businessHours?.toJson(),
      'socialMedia': socialMedia?.toJson(),
      'bannerImage': bannerImage,
      'businessImage': businessImage,
      'isActive': isActive,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      '__v': v,
    };
  }
}

class Owner {
  String? id;
  String? name;
  String? email;
  String? phone;

  Owner({this.id, this.name, this.email, this.phone});

  factory Owner.fromJson(Map<String, dynamic> json) {
    return Owner(
      id: json['_id'],
      name: json['name'],
      email: json['email'],
      phone: json['phone'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'email': email,
      'phone': phone,
    };
  }
}

class BusinessContact {
  String? phone;
  String? email;
  String? website;

  BusinessContact({this.phone, this.email, this.website});

  factory BusinessContact.fromJson(Map<String, dynamic> json) {
    return BusinessContact(
      phone: json['phone'],
      email: json['email'],
      website: json['website'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'phone': phone,
      'email': email,
      'website': website,
    };
  }
}

class Address {
  String? street;
  String? city;
  String? state;
  String? zipCode;
  String? country;

  Address({this.street, this.city, this.state, this.zipCode, this.country});

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      street: json['street'],
      city: json['city'],
      state: json['state'],
      zipCode: json['zipCode'],
      country: json['country'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'street': street,
      'city': city,
      'state': state,
      'zipCode': zipCode,
      'country': country,
    };
  }
}

class BusinessHours {
  DayHours? monday;
  DayHours? tuesday;
  DayHours? wednesday;
  DayHours? thursday;
  DayHours? friday;
  DayHours? saturday;
  DayHours? sunday;

  BusinessHours({
    this.monday,
    this.tuesday,
    this.wednesday,
    this.thursday,
    this.friday,
    this.saturday,
    this.sunday,
  });

  factory BusinessHours.fromJson(Map<String, dynamic> json) {
    return BusinessHours(
      monday: json['monday'] != null ? DayHours.fromJson(json['monday']) : null,
      tuesday: json['tuesday'] != null ? DayHours.fromJson(json['tuesday']) : null,
      wednesday: json['wednesday'] != null ? DayHours.fromJson(json['wednesday']) : null,
      thursday: json['thursday'] != null ? DayHours.fromJson(json['thursday']) : null,
      friday: json['friday'] != null ? DayHours.fromJson(json['friday']) : null,
      saturday: json['saturday'] != null ? DayHours.fromJson(json['saturday']) : null,
      sunday: json['sunday'] != null ? DayHours.fromJson(json['sunday']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'monday': monday?.toApi() ?? 'closed',
      'tuesday': tuesday?.toApi() ?? 'closed',
      'wednesday': wednesday?.toApi() ?? 'closed',
      'thursday': thursday?.toApi() ?? 'closed',
      'friday': friday?.toApi() ?? 'closed',
      'saturday': saturday?.toApi() ?? 'closed',
      'sunday': sunday?.toApi() ?? 'closed',
    };
  }
}

class DayHours {
  bool? closed;
  String? openTime;
  String? closeTime;

  DayHours({this.closed, this.openTime, this.closeTime});

  factory DayHours.fromJson(dynamic json) {
    if (json == null) return DayHours(closed: false, openTime: '09:00', closeTime: '18:00');
    if (json is String) {
      final str = json.trim();
      if (str.toLowerCase() == 'closed') {
        return DayHours(closed: true, openTime: '09:00', closeTime: '18:00');
      }
      final parts = str.split('-');
      if (parts.length == 2) {
        return DayHours(closed: false, openTime: parts[0].trim(), closeTime: parts[1].trim());
      }
      return DayHours(closed: false, openTime: '09:00', closeTime: '18:00');
    } else if (json is Map) {
      final map = Map<String, dynamic>.from(json);
      final isClosed = map['closed'] ?? map['isClosed'];
      return DayHours(
        closed: isClosed is bool ? isClosed : false,
        openTime: (map['openTime'] ?? map['open'])?.toString() ?? '09:00',
        closeTime: (map['closeTime'] ?? map['close'])?.toString() ?? '18:00',
      );
    }
    return DayHours(closed: false, openTime: '09:00', closeTime: '18:00');
  }

  dynamic toApi() {
    if (closed == true) {
      return 'closed';
    }
    final open = (openTime != null && openTime!.trim().isNotEmpty) ? openTime!.trim() : '09:00';
    final close = (closeTime != null && closeTime!.trim().isNotEmpty) ? closeTime!.trim() : '18:00';
    return '$open-$close';
  }

  Map<String, dynamic> toJson() {
    return {
      'closed': closed,
      'openTime': openTime,
      'closeTime': closeTime,
    };
  }
}

class SocialMedia {
  String? facebook;
  String? instagram;
  String? twitter;
  String? linkedin;

  SocialMedia({this.facebook, this.instagram, this.twitter, this.linkedin});

  factory SocialMedia.fromJson(Map<String, dynamic> json) {
    return SocialMedia(
      facebook: json['facebook'],
      instagram: json['instagram'],
      twitter: json['twitter'],
      linkedin: json['linkedin'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'facebook': facebook,
      'instagram': instagram,
      'twitter': twitter,
      'linkedin': linkedin,
    };
  }
}