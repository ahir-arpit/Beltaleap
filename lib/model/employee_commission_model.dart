class EmployeeCommission {
  final String id;
  final String name;
  final String email;
  final String role;
  final double totalCollection;
  final double commission;
  final double commissionPercentage;

  EmployeeCommission({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.totalCollection,
    required this.commission,
    required this.commissionPercentage,
  });

  factory EmployeeCommission.fromJson(Map<String, dynamic> json) {
    final stats = json['stats'] is Map<String, dynamic>
        ? (json['stats'] as Map<String, dynamic>)
        : <String, dynamic>{};

    return EmployeeCommission(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      role: json['role']?.toString() ?? '',
      totalCollection: _toDouble(
        json['totalCollection'] ?? json['collection'] ?? json['currentMonthCollection'] ?? stats['collection'],
      ),
      commission: _toDouble(
        json['commission'] ?? json['currentMonthCommission'] ?? json['totalCommission'] ?? stats['commission'],
      ),
      commissionPercentage: _toDouble(
        json['commissionPercentage'] ??
            json['commission_percentage'] ??
            json['commissionPercent'] ??
            json['commissionRate'] ??
            stats['commissionPercentage'],
      ),
    );
  }

  static double _toDouble(dynamic val) {
    if (val == null) return 0.0;
    if (val is num) return val.toDouble();
    if (val is String) {
      final cleaned = val.replaceAll(RegExp(r'[^\d.]'), '');
      return double.tryParse(cleaned) ?? 0.0;
    }
    return 0.0;
  }

  EmployeeCommission copyWith({
    String? id,
    String? name,
    String? email,
    String? role,
    double? totalCollection,
    double? commission,
    double? commissionPercentage,
  }) {
    return EmployeeCommission(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      role: role ?? this.role,
      totalCollection: totalCollection ?? this.totalCollection,
      commission: commission ?? this.commission,
      commissionPercentage: commissionPercentage ?? this.commissionPercentage,
    );
  }
}

class EmployeeCommissionResponse {
  final List<EmployeeCommission> employees;

  EmployeeCommissionResponse({
    required this.employees,
  });

  factory EmployeeCommissionResponse.fromJson(Map<String, dynamic> json) {
    final rawList = json['employees'] ?? json['data'] ?? json['users'] ?? json;
    final List<EmployeeCommission> list = [];
    if (rawList is List) {
      for (final item in rawList) {
        if (item is Map<String, dynamic>) {
          list.add(EmployeeCommission.fromJson(item));
        }
      }
    }
    return EmployeeCommissionResponse(employees: list);
  }
}

class EmployeeCommissionDetail {
  final String id;
  final String name;
  final String email;
  final String role;
  final double totalCollection;
  final double totalCommission;
  final double commissionRate;
  final List<MonthlyCollectionGroup> monthlyCollections;

  EmployeeCommissionDetail({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.totalCollection,
    required this.totalCommission,
    required this.commissionRate,
    required this.monthlyCollections,
  });

  factory EmployeeCommissionDetail.fromFallback(EmployeeCommission fallback) {
    final double comm = fallback.commission > 0
        ? fallback.commission
        : (fallback.totalCollection * fallback.commissionPercentage / 100);
    return EmployeeCommissionDetail(
      id: fallback.id,
      name: fallback.name,
      email: fallback.email,
      role: fallback.role,
      totalCollection: fallback.totalCollection,
      totalCommission: comm,
      commissionRate: fallback.commissionPercentage,
      monthlyCollections: [],
    );
  }

  factory EmployeeCommissionDetail.fromJson(
    Map<String, dynamic> json, {
    EmployeeCommission? fallbackEmployee,
  }) {
    final emp = json['employee'] is Map<String, dynamic>
        ? json['employee'] as Map<String, dynamic>
        : json['data'] is Map<String, dynamic>
            ? json['data'] as Map<String, dynamic>
            : json;

    final stats = emp['stats'] is Map<String, dynamic>
        ? (emp['stats'] as Map<String, dynamic>)
        : (json['stats'] is Map<String, dynamic>
            ? json['stats'] as Map<String, dynamic>
            : <String, dynamic>{});

    final parsedCollection = EmployeeCommission._toDouble(
      emp['totalCollection'] ??
          emp['total_collection'] ??
          emp['collection'] ??
          emp['currentMonthCollection'] ??
          emp['collectionAmount'] ??
          stats['collection'] ??
          stats['totalCollection'] ??
          json['totalCollection'] ??
          json['collection'],
    );

    final parsedCommission = EmployeeCommission._toDouble(
      emp['totalCommission'] ??
          emp['total_commission'] ??
          emp['commission'] ??
          emp['currentMonthCommission'] ??
          stats['commission'] ??
          stats['totalCommission'] ??
          json['totalCommission'] ??
          json['commission'],
    );

    final parsedRate = EmployeeCommission._toDouble(
      emp['commissionRate'] ??
          emp['commission_rate'] ??
          emp['commissionPercentage'] ??
          emp['commission_percentage'] ??
          stats['commissionRate'] ??
          stats['commissionPercentage'] ??
          json['commissionRate'] ??
          json['commissionPercentage'],
    );

    final finalCollection = (parsedCollection == 0 && fallbackEmployee != null && fallbackEmployee.totalCollection > 0)
        ? fallbackEmployee.totalCollection
        : parsedCollection;

    final double calcCommission = (finalCollection * (parsedRate > 0 ? parsedRate : (fallbackEmployee?.commissionPercentage ?? 0))) / 100;

    final finalCommission = (parsedCommission == 0 && fallbackEmployee != null && fallbackEmployee.commission > 0)
        ? fallbackEmployee.commission
        : (parsedCommission == 0 && calcCommission > 0 ? calcCommission : parsedCommission);

    final finalRate = (parsedRate == 0 && fallbackEmployee != null && fallbackEmployee.commissionPercentage > 0)
        ? fallbackEmployee.commissionPercentage
        : parsedRate;

    List<MonthlyCollectionGroup> groups = (emp['monthlyCollections'] as List? ??
            emp['monthlyBreakdown'] as List? ??
            json['monthlyCollections'] as List? ??
            json['monthlyBreakdown'] as List? ??
            json['data']?['monthlyCollections'] as List? ??
            [])
        .map((e) => MonthlyCollectionGroup.fromJson(e is Map<String, dynamic> ? e : {}))
        .toList();

    if (groups.isEmpty) {
      final rawPayments = emp['collectedPayments'] as List? ??
          emp['payments'] as List? ??
          emp['records'] as List? ??
          json['collectedPayments'] as List? ??
          json['payments'] as List? ??
          json['records'] as List? ??
          json['data']?['collectedPayments'] as List? ??
          [];

      if (rawPayments.isNotEmpty) {
        final List<MonthlyCollectionEntry> entries = [];
        for (final item in rawPayments) {
          if (item is Map<String, dynamic>) {
            entries.add(MonthlyCollectionEntry.fromJson(item));
          }
        }
        if (entries.isNotEmpty) {
          double totalColl = 0;
          for (final e in entries) {
            totalColl += e.amount;
          }
          final double totalComm = (totalColl * finalRate) / 100;
          groups = [
            MonthlyCollectionGroup(
              month: 'September 2026',
              collection: totalColl > 0 ? totalColl : finalCollection,
              commission: totalComm > 0 ? totalComm : finalCommission,
              entriesCount: entries.length,
              entries: entries,
            )
          ];
        }
      }
    }

    return EmployeeCommissionDetail(
      id: emp['_id']?.toString() ?? emp['id']?.toString() ?? fallbackEmployee?.id ?? '',
      name: emp['name']?.toString() ?? fallbackEmployee?.name ?? '',
      email: emp['email']?.toString() ?? fallbackEmployee?.email ?? '',
      role: emp['role']?.toString() ?? fallbackEmployee?.role ?? '',
      totalCollection: finalCollection,
      totalCommission: finalCommission,
      commissionRate: finalRate,
      monthlyCollections: groups,
    );
  }
}

class MonthlyCollectionGroup {
  final String month;
  final double collection;
  final double commission;
  final int entriesCount;
  final List<MonthlyCollectionEntry> entries;

  MonthlyCollectionGroup({
    required this.month,
    required this.collection,
    required this.commission,
    this.entriesCount = 0,
    this.entries = const [],
  });

  factory MonthlyCollectionGroup.fromJson(Map<String, dynamic> json) {
    final rawEntries = json['entries'] ?? json['transactions'] ?? json['records'] ?? json['referrals'] ?? json['payments'] ?? [];
    final List<MonthlyCollectionEntry> entryList = [];
    if (rawEntries is List) {
      for (final item in rawEntries) {
        if (item is Map<String, dynamic>) {
          entryList.add(MonthlyCollectionEntry.fromJson(item));
        }
      }
    }

    return MonthlyCollectionGroup(
      month: json['month']?.toString() ?? 'September 2026',
      collection: EmployeeCommission._toDouble(json['collection'] ?? json['totalAmount'] ?? json['totalCollection']),
      commission: EmployeeCommission._toDouble(json['commission'] ?? json['totalCommission']),
      entriesCount: (json['entriesCount'] as num?)?.toInt() ?? (json['count'] as num?)?.toInt() ?? entryList.length,
      entries: entryList,
    );
  }
}

class MonthlyCollectionEntry {
  final String date;
  final String referral;
  final double amount;
  final String paymentType;

  MonthlyCollectionEntry({
    required this.date,
    required this.referral,
    required this.amount,
    required this.paymentType,
  });

  factory MonthlyCollectionEntry.fromJson(Map<String, dynamic> json) {
    final referralVal = json['referral'] ?? json['referralCode'] ?? json['clientName'] ?? json['ownerName'] ?? json['salonName'];
    String refStr = '';
    if (referralVal is Map<String, dynamic>) {
      refStr = referralVal['name']?.toString() ?? referralVal['salonName']?.toString() ?? '';
    } else {
      refStr = referralVal?.toString() ?? '';
    }

    return MonthlyCollectionEntry(
      date: json['date']?.toString() ?? json['createdAt']?.toString() ?? json['collectedAt']?.toString() ?? '',
      referral: refStr,
      amount: EmployeeCommission._toDouble(json['amount'] ?? json['collection'] ?? json['price'] ?? json['totalAmount']),
      paymentType: json['paymentType']?.toString() ?? json['paymentMethod']?.toString() ?? 'Cash',
    );
  }
}
