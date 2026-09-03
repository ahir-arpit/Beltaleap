class BusinessModel {
  String? id;
  String? businessName;
  Owner? owner;
  BusinessContact? businessContact;
  Address? address;
  BusinessHours? businessHours;
  SocialMedia? socialMedia;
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
    this.isActive,
    this.createdAt,
    this.updatedAt,
    this.v,
  });

  factory BusinessModel.fromJson(Map<String, dynamic> json) {
    return BusinessModel(
      id: json['_id'],
      businessName: json['businessName'] ?? json['name'],
      owner: json['owner'] != null ? Owner.fromJson(json['owner']) : null,
      businessContact: json['businessContact'] != null 
          ? BusinessContact.fromJson(json['businessContact']) 
          : null,
      address: json['address'] != null 
          ? Address.fromJson(json['address']) 
          : (json['businessAddress'] != null 
              ? Address.fromJson(json['businessAddress']) 
              : null),
      businessHours: json['businessHours'] != null 
          ? BusinessHours.fromJson(json['businessHours']) 
          : null,
      socialMedia: json['socialMedia'] != null 
          ? SocialMedia.fromJson(json['socialMedia']) 
          : null,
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
      'monday': monday?.toJson(),
      'tuesday': tuesday?.toJson(),
      'wednesday': wednesday?.toJson(),
      'thursday': thursday?.toJson(),
      'friday': friday?.toJson(),
      'saturday': saturday?.toJson(),
      'sunday': sunday?.toJson(),
    };
  }
}

class DayHours {
  bool? closed;
  String? openTime;
  String? closeTime;

  DayHours({this.closed, this.openTime, this.closeTime});

  factory DayHours.fromJson(dynamic json) {
    if (json is String) {
      if (json.toLowerCase() == 'closed') {
        return DayHours(closed: true, openTime: '09:00', closeTime: '18:00');
      }
      final parts = json.split('-');
      if (parts.length == 2) {
        return DayHours(closed: false, openTime: parts[0], closeTime: parts[1]);
      }
      return DayHours(closed: false, openTime: '09:00', closeTime: '18:00');
    } else if (json is Map<String, dynamic>) {
      return DayHours(
        closed: json['closed'],
        openTime: json['openTime'],
        closeTime: json['closeTime'],
      );
    }
    return DayHours(closed: false, openTime: '09:00', closeTime: '18:00');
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