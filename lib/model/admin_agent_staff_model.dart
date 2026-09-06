import 'team_performance_model.dart';
export 'team_performance_model.dart';

class RegisterUserRequest {
  final String name;
  final String email;
  final String password;
  final String phone;
  final String role;

  RegisterUserRequest({
    required this.name,
    required this.email,
    required this.password,
    required this.phone,
    required this.role,
  });

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'email': email,
      'password': password,
      'phone': phone,
      'role': role,
    };
  }
}

class RegisterUserResponse {
  final String message;
  final RegisteredUser? user;
  final String referralCode;

  RegisterUserResponse({
    required this.message,
    this.user,
    required this.referralCode,
  });

  factory RegisterUserResponse.fromJson(Map<String, dynamic> json) {
    final userObj = json['user'] ?? json['data'];
    final userMap = userObj is Map<String, dynamic> ? userObj : null;
    final code = json['referralCode']?.toString() ??
        userMap?['referralCode']?.toString() ??
        json['referral_code']?.toString() ??
        userMap?['referral_code']?.toString() ??
        '';

    return RegisterUserResponse(
      message: json['message']?.toString() ??
          json['msg']?.toString() ??
          'User registered successfully!',
      user: userMap != null ? RegisteredUser.fromJson(userMap) : null,
      referralCode: code,
    );
  }
}

class RegisteredUser {
  final String id;
  final String name;
  final String email;
  final String role;
  final String referralCode;

  RegisteredUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.referralCode,
  });

  factory RegisteredUser.fromJson(Map<String, dynamic> json) {
    return RegisteredUser(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      referralCode: json['referralCode']?.toString() ?? '',
    );
  }
}

class AgentModel {
  final String id;
  final String name;
  final String role;
  final String email;
  final String phone;
  final String referralCode;

  final int referralCount;
  final int collectionCount;
  final double totalCollection;
  final double commission;
  final double commissionPercentage;

  final String status;
  final List<String> areas;
  final String? area;
  final DateTime? joined;

  AgentModel({
    required this.id,
    required this.name,
    required this.role,
    required this.email,
    required this.phone,
    required this.referralCode,
    required this.referralCount,
    required this.collectionCount,
    required this.totalCollection,
    required this.commission,
    required this.commissionPercentage,
    required this.status,
    required this.areas,
    this.area,
    this.joined,
  });

  // Getters for backward compatibility
  int get refs => referralCount;
  double get collection => totalCollection;

  factory AgentModel.fromTeamMember(TeamMemberModel member) {
    return AgentModel(
      id: member.id,
      name: member.name,
      role: member.role,
      email: member.email,
      phone: '',
      referralCode: '',
      referralCount: member.referralCount,
      collectionCount: member.collectionCount,
      totalCollection: member.totalCollection,
      commission: member.commission,
      commissionPercentage: 0.0,
      status: 'active',
      areas: member.areas,
      area: member.areas.isNotEmpty ? member.areas.join(', ') : null,
      joined: null,
    );
  }

  factory AgentModel.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] is Map<String, dynamic>
        ? (json['stats'] as Map<String, dynamic>)
        : <String, dynamic>{};

    final parsedRefs = _toInt(
      json['referralCount'] ??
          json['refs'] ??
          json['referrals'] ??
          json['totalRefs'] ??
          json['refsCount'] ??
          json['referredCount'] ??
          json['totalReferrals'] ??
          json['referredUsers'] ??
          json['refCount'] ??
          json['totalReferred'] ??
          stats['refs'] ??
          stats['referrals'] ??
          stats['referralCount'] ??
          (json['referredList'] is List ? (json['referredList'] as List).length : null) ??
          (json['referralsList'] is List ? (json['referralsList'] as List).length : null),
    );

    final parsedCollectionCount = _toInt(
      json['collectionCount'] ??
          json['currentMonthCollectionCount'] ??
          stats['collectionCount'] ??
          stats['currentMonthCollectionCount'],
    );

    final parsedCollection = _toDouble(
      json['totalCollection'] ??
          json['collection'] ??
          json['currentMonthCollection'] ??
          json['collectionAmount'] ??
          json['collections'] ??
          json['totalRevenue'] ??
          json['revenue'] ??
          json['sales'] ??
          json['totalSales'] ??
          json['salesCollection'] ??
          json['bookingRevenue'] ??
          json['amountCollected'] ??
          json['totalAmount'] ??
          stats['collection'] ??
          stats['totalCollection'] ??
          stats['currentMonthCollection'],
    );

    final parsedCommPercent = _toDouble(
      json['commissionPercentage'] ??
          json['commission_percentage'] ??
          json['commissionPercent'] ??
          json['commissionRate'] ??
          stats['commissionPercentage'] ??
          stats['commissionPercent'] ??
          0,
    );

    double parsedCommission = _toDouble(
      json['commission'] ??
          json['currentMonthCommission'] ??
          json['totalCommission'] ??
          json['commissionAmount'] ??
          json['earnedCommission'] ??
          stats['commission'] ??
          stats['currentMonthCommission'],
    );

    if (parsedCommission == 0 && parsedCollection > 0 && parsedCommPercent > 0) {
      parsedCommission = (parsedCollection * parsedCommPercent) / 100;
    }

    final parsedAreas = _parseAreas(json);
    final singleArea = _getArea(json);

    return AgentModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? json['fullName']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      phone: json['phone']?.toString() ??
          json['phoneNumber']?.toString() ??
          json['mobile']?.toString() ??
          '',
      referralCode: json['referralCode']?.toString() ??
          json['referral_code']?.toString() ??
          json['code']?.toString() ??
          '',
      referralCount: parsedRefs,
      collectionCount: parsedCollectionCount,
      totalCollection: parsedCollection,
      commission: parsedCommission,
      commissionPercentage: parsedCommPercent,
      status: json['status']?.toString() ??
          ((json['isActive'] == true || json['active'] == true)
              ? 'active'
              : 'active'),
      areas: parsedAreas,
      area: singleArea ?? (parsedAreas.isNotEmpty ? parsedAreas.join(', ') : null),
      joined: json['joined'] != null
          ? DateTime.tryParse(json['joined'].toString())
          : (json['joiningDate'] != null
              ? DateTime.tryParse(json['joiningDate'].toString())
              : (json['createdAt'] != null
                  ? DateTime.tryParse(json['createdAt'].toString())
                  : null)),
    );
  }

  static String? getAreaFromDynamic(Map<String, dynamic> json) => _getArea(json);
  static List<String> parseAreasFromDynamic(Map<String, dynamic> json) => _parseAreas(json);

  static String? _getArea(Map<String, dynamic> json) {
    final areaObj = json['currentArea'] ??
        json['current_area'] ??
        json['area'] ??
        json['assignedArea'] ??
        json['areas'] ??
        json['assignedAreas'] ??
        (json['stats'] is Map
            ? (json['stats']['currentArea'] ?? json['stats']['area'] ?? json['stats']['assignedArea'])
            : null);

    if (areaObj == null) {
      return null;
    }

    if (areaObj is String) {
      return areaObj.trim().isEmpty ? null : areaObj.trim();
    }

    if (areaObj is Map) {
      final name = areaObj['name']?.toString() ??
          areaObj['areaName']?.toString() ??
          areaObj['title']?.toString();
      if (name != null && name.trim().isNotEmpty) {
        return name.trim();
      }
    }

    if (areaObj is List) {
      final names = areaObj
          .map((e) {
            if (e is String) return e.trim();
            if (e is Map) {
              return (e['name']?.toString() ?? e['areaName']?.toString() ?? '').trim();
            }
            return e.toString().trim();
          })
          .where((e) => e.isNotEmpty)
          .toList();
      if (names.isNotEmpty) {
        return names.join(', ');
      }
    }

    return null;
  }

  static List<String> _parseAreas(Map<String, dynamic> json) {
    final areaObj = json['currentArea'] ??
        json['current_area'] ??
        json['areas'] ??
        json['area'] ??
        json['assignedArea'] ??
        json['assignedAreas'] ??
        (json['stats'] is Map
            ? (json['stats']['currentArea'] ?? json['stats']['areas'] ?? json['stats']['area'])
            : null);

    if (areaObj == null) return [];

    if (areaObj is List) {
      return areaObj
          .map((e) {
            if (e is String) return e.trim();
            if (e is Map) {
              return (e['name']?.toString() ?? e['areaName']?.toString() ?? '').trim();
            }
            return e.toString().trim();
          })
          .where((e) => e.isNotEmpty)
          .toList();
    }

    if (areaObj is String && areaObj.trim().isNotEmpty) {
      return [areaObj.trim()];
    }

    if (areaObj is Map) {
      final name = areaObj['name']?.toString() ?? areaObj['areaName']?.toString();
      if (name != null && name.trim().isNotEmpty) {
        return [name.trim()];
      }
    }

    return [];
  }

  AgentModel copyWith({
    String? id,
    String? name,
    String? role,
    String? email,
    String? phone,
    String? referralCode,
    int? referralCount,
    int? collectionCount,
    double? totalCollection,
    double? commission,
    double? commissionPercentage,
    String? status,
    List<String>? areas,
    String? area,
    DateTime? joined,
  }) {
    return AgentModel(
      id: id ?? this.id,
      name: name ?? this.name,
      role: role ?? this.role,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      referralCode: referralCode ?? this.referralCode,
      referralCount: referralCount ?? this.referralCount,
      collectionCount: collectionCount ?? this.collectionCount,
      totalCollection: totalCollection ?? this.totalCollection,
      commission: commission ?? this.commission,
      commissionPercentage: commissionPercentage ?? this.commissionPercentage,
      status: status ?? this.status,
      areas: areas ?? this.areas,
      area: area ?? this.area,
      joined: joined ?? this.joined,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'name': name,
      'role': role,
      'email': email,
      'phone': phone,
      'referralCode': referralCode,
      'referralCount': referralCount,
      'collectionCount': collectionCount,
      'totalCollection': totalCollection,
      'commission': commission,
      'commissionPercentage': commissionPercentage,
      'status': status,
      'areas': areas,
      'area': area,
      'joined': joined?.toIso8601String(),
    };
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    return int.tryParse(value.toString()) ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }
}

class AgentsResponse {
  final List<AgentModel> agents;

  AgentsResponse({required this.agents});

  factory AgentsResponse.fromDynamic(dynamic json) {
    List rawList = [];

    if (json is List) {
      rawList = json;
    } else if (json is Map<String, dynamic>) {
      if (json['agents'] is List) {
        rawList = json['agents'] as List;
      } else if (json['users'] is List) {
        rawList = json['users'] as List;
      } else if (json['data'] is List) {
        rawList = json['data'] as List;
      } else if (json['data'] is Map && json['data']['agents'] is List) {
        rawList = json['data']['agents'] as List;
      } else if (json['data'] is Map && json['data']['users'] is List) {
        rawList = json['data']['users'] as List;
      } else if (json['staff'] is List) {
        rawList = json['staff'] as List;
      } else if (json['agents-staff'] is List) {
        rawList = json['agents-staff'] as List;
      } else if (json['team'] is List) {
        rawList = json['team'] as List;
      }
    }

    return AgentsResponse(
      agents: rawList
          .whereType<Map<String, dynamic>>()
          .map((e) => AgentModel.fromJson(e))
          .toList(),
    );
  }
}
