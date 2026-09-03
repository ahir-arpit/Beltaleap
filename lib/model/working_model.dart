class BusinessResponse {
  final String id;
  final String businessName;
  final BusinessContact businessContact;
  final Address address;
  final Map<String, BusinessHourDay> businessHours;
  final SocialMedia socialMedia;
  final Owner owner;
  final bool isActive;
  final String createdAt;
  final String updatedAt;
  final int v;

  BusinessResponse({
    required this.id,
    required this.businessName,
    required this.businessContact,
    required this.address,
    required this.businessHours,
    required this.socialMedia,
    required this.owner,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    required this.v,
  });

  factory BusinessResponse.fromJson(Map<String, dynamic> json) {
    Map<String, BusinessHourDay> parsedHours = {};
    if (json['businessHours'] != null) {
      json['businessHours'].forEach((key, value) {
        parsedHours[key] = BusinessHourDay.fromJson(value);
      });
    }
    return BusinessResponse(
      id: json['_id'] ?? '',
      businessName: json['businessName'] ?? '',
      businessContact: BusinessContact.fromJson(json['businessContact'] ?? {}),
      address: Address.fromJson(json['address'] ?? {}),
      businessHours: parsedHours,
      socialMedia: SocialMedia.fromJson(json['socialMedia'] ?? {}),
      owner: Owner.fromJson(json['owner'] ?? {}),
      isActive: json['isActive'] ?? false,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
      v: json['__v'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    Map<String, dynamic> hoursJson = {};
    businessHours.forEach((key, value) {
      hoursJson[key] = value.toJson();
    });
    return {
      '_id': id,
      'businessName': businessName,
      'businessContact': businessContact.toJson(),
      'address': address.toJson(),
      'businessHours': hoursJson,
      'socialMedia': socialMedia.toJson(),
      'owner': owner.toJson(),
      'isActive': isActive,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
      '__v': v,
    };
  }
}

class BusinessContact {
  final String phone;
  final String email;
  final String website;
  BusinessContact({required this.phone, required this.email, required this.website});
  factory BusinessContact.fromJson(Map<String, dynamic> json) => BusinessContact(
        phone: json['phone'] ?? '',
        email: json['email'] ?? '',
        website: json['website'] ?? '',
      );
  Map<String, dynamic> toJson() => {'phone': phone, 'email': email, 'website': website};
}

class Address {
  final String street;
  final String city;
  final String state;
  final String zipCode;
  final String country;
  Address({required this.street, required this.city, required this.state, required this.zipCode, required this.country});
  factory Address.fromJson(Map<String, dynamic> json) => Address(
        street: json['street'] ?? '',
        city: json['city'] ?? '',
        state: json['state'] ?? '',
        zipCode: json['zipCode'] ?? '',
        country: json['country'] ?? 'India',
      );
  Map<String, dynamic> toJson() => {'street': street, 'city': city, 'state': state, 'zipCode': zipCode, 'country': country};
}

class BusinessHourDay {
  bool closed;
  String open;
  String close;
  BusinessHourDay({required this.closed, required this.open, required this.close});
  factory BusinessHourDay.fromJson(dynamic json) {
    if (json is String) {
      if (json.toLowerCase() == 'closed') {
        return BusinessHourDay(closed: true, open: '09:00', close: '18:00');
      }
      final parts = json.split('-');
      if (parts.length == 2) {
        return BusinessHourDay(closed: false, open: parts[0], close: parts[1]);
      }
      return BusinessHourDay(closed: false, open: '09:00', close: '18:00');
    } else if (json is Map<String, dynamic>) {
      return BusinessHourDay(
        closed: json['closed'] ?? false,
        open: json['open'] ?? '09:00',
        close: json['close'] ?? '18:00',
      );
    }
    return BusinessHourDay(closed: false, open: '09:00', close: '18:00');
  }
  Map<String, dynamic> toJson() => {'closed': closed, 'open': open, 'close': close};
}

class SocialMedia {
  final String facebook;
  final String instagram;
  final String twitter;
  final String linkedin;
  SocialMedia({required this.facebook, required this.instagram, required this.twitter, required this.linkedin});
  factory SocialMedia.fromJson(Map<String, dynamic> json) => SocialMedia(
        facebook: json['facebook'] ?? '',
        instagram: json['instagram'] ?? '',
        twitter: json['twitter'] ?? '',
        linkedin: json['linkedin'] ?? '',
      );
  Map<String, dynamic> toJson() => {'facebook': facebook, 'instagram': instagram, 'twitter': twitter, 'linkedin': linkedin};
}

class Owner {
  final String id;
  final String name;
  final String email;
  final String phone;
  Owner({required this.id, required this.name, required this.email, required this.phone});
  factory Owner.fromJson(Map<String, dynamic> json) => Owner(
        id: json['_id'] ?? '',
        name: json['name'] ?? '',
        email: json['email'] ?? '',
        phone: json['phone'] ?? '',
      );
  Map<String, dynamic> toJson() => {'_id': id, 'name': name, 'email': email, 'phone': phone};
}