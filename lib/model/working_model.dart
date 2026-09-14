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

  static Map<String, dynamic>? _findHoursMap(dynamic obj) {
    if (obj is! Map) return null;
    final map = Map<String, dynamic>.from(obj);
    for (final key in ['businessHours', 'business_hours', 'workingHours', 'working_hours', 'hours']) {
      if (map[key] is Map && (map[key] as Map).isNotEmpty) {
        return Map<String, dynamic>.from(map[key] as Map);
      }
    }
    for (final value in map.values) {
      if (value is Map) {
        final found = _findHoursMap(value);
        if (found != null && found.isNotEmpty) return found;
      }
    }
    return null;
  }

  static bool hasHours(Map<String, dynamic> json) {
    final map = _findHoursMap(json);
    return map != null && map.isNotEmpty;
  }

  factory BusinessResponse.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic> source = json;
    if (json['data'] is Map<String, dynamic>) {
      source = json['data'];
    } else if (json['data'] is Map) {
      source = Map<String, dynamic>.from(json['data']);
    }

    Map<String, dynamic> businessMap = source;
    if (source['business'] is Map<String, dynamic>) {
      businessMap = source['business'];
    } else if (source['business'] is Map) {
      businessMap = Map<String, dynamic>.from(source['business']);
    }

    final rawHoursMap = _findHoursMap(json) ?? {};
    Map<String, dynamic> normalizedRawHours = {};
    rawHoursMap.forEach((k, v) {
      normalizedRawHours[k.toString().toLowerCase().trim()] = v;
    });

    Map<String, BusinessHourDay> parsedHours = {};
    final days = ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday'];

    for (final day in days) {
      final val = normalizedRawHours[day] ??
          normalizedRawHours[day.substring(0, 3)] ??
          normalizedRawHours['${day}_hours'];
      if (val != null) {
        parsedHours[day] = BusinessHourDay.fromJson(val);
      } else {
        parsedHours[day] = BusinessHourDay(closed: false, open: '', close: '');
      }
    }

    return BusinessResponse(
      id: businessMap['_id'] ?? source['_id'] ?? json['_id'] ?? '',
      businessName: businessMap['businessName'] ?? businessMap['name'] ?? source['businessName'] ?? json['businessName'] ?? '',
      businessContact: BusinessContact.fromJson(businessMap['businessContact'] ?? source['businessContact'] ?? json['businessContact'] ?? {}),
      address: Address.fromJson(businessMap['address'] ?? source['address'] ?? json['address'] ?? {}),
      businessHours: parsedHours,
      socialMedia: SocialMedia.fromJson(businessMap['socialMedia'] ?? source['socialMedia'] ?? json['socialMedia'] ?? {}),
      owner: Owner.fromJson(businessMap['owner'] ?? source['owner'] ?? json['owner'] ?? {}),
      isActive: businessMap['isActive'] ?? source['isActive'] ?? json['isActive'] ?? false,
      createdAt: businessMap['createdAt'] ?? source['createdAt'] ?? json['createdAt'] ?? '',
      updatedAt: businessMap['updatedAt'] ?? source['updatedAt'] ?? json['updatedAt'] ?? '',
      v: businessMap['__v'] ?? source['__v'] ?? json['__v'] ?? 0,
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
    if (json == null) return BusinessHourDay(closed: false, open: '', close: '');
    if (json is String) {
      final str = json.trim().toLowerCase();
      if (str == 'closed' || str == 'true') {
        return BusinessHourDay(closed: true, open: '', close: '');
      }
      final parts = str.split('-');
      if (parts.length == 2) {
        return BusinessHourDay(closed: false, open: parts[0].trim(), close: parts[1].trim());
      }
      return BusinessHourDay(closed: false, open: '', close: '');
    } else if (json is Map) {
      final map = Map<String, dynamic>.from(json);
      final closedRaw = map['closed'] ?? map['isClosed'] ?? map['closedStatus'];
      final bool closedState = (closedRaw == true) ||
          (closedRaw?.toString().toLowerCase() == 'true') ||
          (closedRaw?.toString().toLowerCase() == 'closed');

      final openVal = (map['open'] ?? map['openTime'] ?? map['startTime'] ?? map['start'] ?? '').toString().trim();
      final closeVal = (map['close'] ?? map['closeTime'] ?? map['endTime'] ?? map['end'] ?? '').toString().trim();

      return BusinessHourDay(
        closed: closedState,
        open: openVal,
        close: closeVal,
      );
    }
    return BusinessHourDay(closed: false, open: '', close: '');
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