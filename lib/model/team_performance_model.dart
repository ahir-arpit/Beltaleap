class TeamMemberModel {
  final String id;
  final String name;
  final String email;
  final String role;

  final int referralCount;
  final int collectionCount;

  final double totalCollection;
  final double commission;

  final List<String> areas;

  TeamMemberModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.referralCount,
    required this.collectionCount,
    required this.totalCollection,
    required this.commission,
    required this.areas,
  });

  factory TeamMemberModel.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] is Map<String, dynamic>
        ? (json['stats'] as Map<String, dynamic>)
        : <String, dynamic>{};

    final parsedRefs = _toInt(
      json['referralCount'] ??
          json['refs'] ??
          json['referrals'] ??
          stats['referralCount'] ??
          stats['refs'] ??
          stats['referrals'],
    );

    final parsedCollectionCount = _toInt(
      json['collectionCount'] ??
          json['currentMonthCollectionCount'] ??
          stats['collectionCount'] ??
          stats['currentMonthCollectionCount'],
    );

    final parsedTotalCollection = _toDouble(
      json['totalCollection'] ??
          json['collection'] ??
          json['currentMonthCollection'] ??
          json['collectionAmount'] ??
          json['collections'] ??
          json['totalRevenue'] ??
          json['revenue'] ??
          json['sales'] ??
          stats['totalCollection'] ??
          stats['collection'] ??
          stats['currentMonthCollection'],
    );

    final parsedCommission = _toDouble(
      json['commission'] ??
          json['currentMonthCommission'] ??
          json['totalCommission'] ??
          json['commissionAmount'] ??
          stats['commission'] ??
          stats['currentMonthCommission'],
    );

    final areasList = _parseAreas(json);

    return TeamMemberModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      referralCount: parsedRefs,
      collectionCount: parsedCollectionCount,
      totalCollection: parsedTotalCollection,
      commission: parsedCommission,
      areas: areasList,
    );
  }

  static int _toInt(dynamic value) {
    if (value == null) return 0;
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(value.toString()) ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value == null) return 0;
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value.toString()) ?? 0;
  }

  static List<String> _parseAreas(Map<String, dynamic> json) {
    final areaObj = json['currentArea'] ??
        json['current_area'] ??
        json['areas'] ??
        json['area'] ??
        json['assignedArea'] ??
        json['assignedAreas'] ??
        (json['stats'] is Map ? (json['stats']['currentArea'] ?? json['stats']['areas'] ?? json['stats']['area']) : null);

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
}

class TeamPerformanceResponse {
  final List<TeamMemberModel> team;

  TeamPerformanceResponse({
    required this.team,
  });

  factory TeamPerformanceResponse.fromJson(Map<String, dynamic> json) {
    final rawList = json['team'] ?? json['agents'] ?? json['users'] ?? json['data'];
    return TeamPerformanceResponse(
      team: (rawList as List? ?? [])
          .map(
            (e) => TeamMemberModel.fromJson(
              Map<String, dynamic>.from(e),
            ),
          )
          .toList(),
    );
  }
}

class EmployeeCommissionModel {
  final String id;
  final String name;
  final String email;
  final String role;
  final double totalCollection;
  final double commission;
  final double commissionPercentage;

  EmployeeCommissionModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.totalCollection,
    required this.commission,
    required this.commissionPercentage,
  });

  factory EmployeeCommissionModel.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] is Map<String, dynamic>
        ? (json['stats'] as Map<String, dynamic>)
        : <String, dynamic>{};

    return EmployeeCommissionModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      totalCollection: TeamMemberModel._toDouble(
        json['totalCollection'] ?? json['collection'] ?? json['currentMonthCollection'] ?? json['collectionAmount'] ?? stats['collection'],
      ),
      commission: TeamMemberModel._toDouble(
        json['commission'] ?? json['currentMonthCommission'] ?? json['totalCommission'] ?? stats['commission'],
      ),
      commissionPercentage: TeamMemberModel._toDouble(
        json['commissionPercentage'] ??
            json['commission_percentage'] ??
            json['commissionPercent'] ??
            json['commissionRate'] ??
            stats['commissionPercentage'],
      ),
    );
  }
}
