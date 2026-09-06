import 'team_performance_model.dart';

class MemberPerformanceModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String role;
  final String referralCode;
  final String status;
  final DateTime? joined;

  final int referralCount;
  final int collectionCount;
  final int activatedSubscriptions;

  final double totalCollection;
  final double commission;
  final double commissionPercentage;

  final Map<String, int> paymentTypes;
  final List<MonthlyCommission> monthlyCommission;
  final List<CollectedPayment> collectedPayments;
  final List<ReferredUserModel> referrals;

  MemberPerformanceModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
    required this.referralCode,
    required this.status,
    this.joined,
    required this.referralCount,
    required this.collectionCount,
    required this.activatedSubscriptions,
    required this.totalCollection,
    required this.commission,
    required this.commissionPercentage,
    required this.paymentTypes,
    required this.monthlyCommission,
    required this.collectedPayments,
    required this.referrals,
  });

  factory MemberPerformanceModel.fromTeamMember(TeamMemberModel member) {
    return MemberPerformanceModel(
      id: member.id,
      name: member.name,
      email: member.email,
      phone: '',
      role: member.role,
      referralCode: '',
      status: 'active',
      joined: null,
      referralCount: member.referralCount,
      collectionCount: member.collectionCount,
      activatedSubscriptions: 0,
      totalCollection: member.totalCollection,
      commission: member.commission,
      commissionPercentage: 10,
      paymentTypes: {'cash': member.collectionCount, 'online': 0},
      monthlyCommission: member.commission > 0
          ? [MonthlyCommission(month: 'Sep 26', commission: member.commission)]
          : [],
      collectedPayments: [],
      referrals: [],
    );
  }

  factory MemberPerformanceModel.fromJson(Map<String, dynamic> json) {
    final member = json['member'] is Map<String, dynamic>
        ? (json['member'] as Map<String, dynamic>)
        : (json['data'] is Map<String, dynamic>
            ? (json['data'] as Map<String, dynamic>)
            : (json['user'] is Map<String, dynamic>
                ? (json['user'] as Map<String, dynamic>)
                : (json['performance'] is Map<String, dynamic>
                    ? (json['performance'] as Map<String, dynamic>)
                    : json)));

    final stats = member['stats'] is Map<String, dynamic>
        ? (member['stats'] as Map<String, dynamic>)
        : (json['stats'] is Map<String, dynamic>
            ? (json['stats'] as Map<String, dynamic>)
            : <String, dynamic>{});

    final parsedRefs = _toInt(
      member['referralCount'] ??
          member['refs'] ??
          (member['referrals'] is num ? member['referrals'] : null) ??
          member['totalRefs'] ??
          member['refCount'] ??
          stats['referralCount'] ??
          stats['refs'] ??
          stats['referrals'],
    );

    final parsedCollectionCount = _toInt(
      member['collectionCount'] ??
          member['currentMonthCollectionCount'] ??
          member['collectionsCount'] ??
          (member['collections'] is num ? member['collections'] : null) ??
          member['totalCollections'] ??
          stats['collectionCount'] ??
          stats['currentMonthCollectionCount'],
    );

    final parsedSubscriptions = _toInt(
      member['activatedSubscriptions'] ??
          member['activeSubscriptions'] ??
          member['subscriptions'] ??
          member['subscriptionsCount'] ??
          member['totalSubscriptions'] ??
          stats['activatedSubscriptions'] ??
          stats['activeSubscriptions'],
    );

    final parsedTotalCollection = _toDouble(
      member['totalCollection'] ??
          member['collection'] ??
          member['currentMonthCollection'] ??
          member['collectionAmount'] ??
          member['collections'] ??
          member['totalRevenue'] ??
          member['revenue'] ??
          member['sales'] ??
          stats['totalCollection'] ??
          stats['collection'] ??
          stats['currentMonthCollection'],
    );

    final parsedCommPercent = _toDouble(
      member['commissionPercentage'] ??
          member['commission_percentage'] ??
          member['commissionPercent'] ??
          member['commissionRate'] ??
          stats['commissionPercentage'] ??
          stats['commissionPercent'] ??
          10,
    );

    double parsedCommission = _toDouble(
      member['commission'] ??
          member['currentMonthCommission'] ??
          member['totalCommission'] ??
          member['commissionAmount'] ??
          member['earnedCommission'] ??
          stats['commission'] ??
          stats['currentMonthCommission'],
    );

    if (parsedCommission == 0 && parsedTotalCollection > 0 && parsedCommPercent > 0) {
      parsedCommission = (parsedTotalCollection * parsedCommPercent) / 100;
    }

    // Collected payments - check all possible list keys in member and json
    final rawPaymentsList = member['collectedPayments'] ??
        member['collections'] ??
        member['collected_payments'] ??
        member['payments'] ??
        member['collectionsList'] ??
        member['paymentList'] ??
        json['collectedPayments'] ??
        json['collections'] ??
        json['collected_payments'] ??
        json['payments'] ??
        json['collectionsList'] ??
        json['paymentList'];

    final parsedCollectedPayments = rawPaymentsList is List
        ? rawPaymentsList
            .map((e) => CollectedPayment.fromJson(e is Map ? Map<String, dynamic>.from(e) : {}))
            .toList()
        : <CollectedPayment>[];

    // Payment types
    Map<String, int> parsedPaymentTypes = {};
    final rawPaymentTypes = member['paymentTypes'] ?? member['payment_types'] ?? member['paymentMethods'] ?? stats['paymentTypes'];
    if (rawPaymentTypes is Map) {
      parsedPaymentTypes = Map<String, int>.from(rawPaymentTypes.map(
        (k, v) => MapEntry(k.toString(), _toInt(v)),
      ));
    }

    if (parsedPaymentTypes.isEmpty && parsedCollectedPayments.isNotEmpty) {
      int cash = 0;
      int online = 0;
      for (final p in parsedCollectedPayments) {
        if (p.paymentMethod.toLowerCase().contains('cash')) {
          cash++;
        } else {
          online++;
        }
      }
      parsedPaymentTypes = {'cash': cash, 'online': online};
    } else if (parsedPaymentTypes.isEmpty && parsedCollectionCount > 0) {
      parsedPaymentTypes = {'cash': parsedCollectionCount, 'online': 0};
    }

    // Monthly commission
    List<MonthlyCommission> parsedMonthlyComm = member['monthlyCommission'] is List
        ? (member['monthlyCommission'] as List)
            .map((e) => MonthlyCommission.fromJson(e is Map ? Map<String, dynamic>.from(e) : {}))
            .toList()
        : <MonthlyCommission>[];

    if (parsedMonthlyComm.isEmpty && parsedCommission > 0) {
      parsedMonthlyComm = [
        MonthlyCommission(month: 'Sep 26', commission: parsedCommission),
      ];
    }

    // Referrals - check all possible list keys in member and json
    final rawReferralsList = member['referrals'] ??
        member['referredUsers'] ??
        member['referred_users'] ??
        member['referralList'] ??
        member['referred'] ??
        json['referrals'] ??
        json['referredUsers'] ??
        json['referred_users'] ??
        json['referralList'] ??
        json['referred'];

    final parsedReferrals = rawReferralsList is List
        ? rawReferralsList
            .map((e) => ReferredUserModel.fromJson(e is Map ? Map<String, dynamic>.from(e) : {}))
            .toList()
        : <ReferredUserModel>[];

    final finalRefs = parsedRefs > 0 ? parsedRefs : parsedReferrals.length;
    final finalCollCount = parsedCollectionCount > 0 ? parsedCollectionCount : parsedCollectedPayments.length;

    return MemberPerformanceModel(
      id: member['_id']?.toString() ?? member['id']?.toString() ?? '',
      name: member['name']?.toString() ?? '',
      email: member['email']?.toString() ?? '',
      phone: member['phone']?.toString() ?? member['phoneNumber']?.toString() ?? member['mobile']?.toString() ?? '',
      role: member['role']?.toString() ?? '',
      referralCode: member['referralCode']?.toString() ?? member['referral_code']?.toString() ?? '',
      status: member['status']?.toString() ?? (member['isActive'] == false ? 'inactive' : 'active'),
      joined: member['joined'] != null
          ? DateTime.tryParse(member['joined'].toString())
          : (member['joiningDate'] != null
              ? DateTime.tryParse(member['joiningDate'].toString())
              : (member['createdAt'] != null
                  ? DateTime.tryParse(member['createdAt'].toString())
                  : null)),
      referralCount: finalRefs,
      collectionCount: finalCollCount,
      activatedSubscriptions: parsedSubscriptions,
      totalCollection: parsedTotalCollection,
      commission: parsedCommission,
      commissionPercentage: parsedCommPercent,
      paymentTypes: parsedPaymentTypes,
      monthlyCommission: parsedMonthlyComm,
      collectedPayments: parsedCollectedPayments,
      referrals: parsedReferrals,
    );
  }

  MemberPerformanceModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? role,
    String? referralCode,
    String? status,
    DateTime? joined,
    int? referralCount,
    int? collectionCount,
    int? activatedSubscriptions,
    double? totalCollection,
    double? commission,
    double? commissionPercentage,
    Map<String, int>? paymentTypes,
    List<MonthlyCommission>? monthlyCommission,
    List<CollectedPayment>? collectedPayments,
    List<ReferredUserModel>? referrals,
  }) {
    return MemberPerformanceModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? (this.phone.isNotEmpty ? this.phone : ''),
      role: role ?? this.role,
      referralCode: referralCode ?? (this.referralCode.isNotEmpty ? this.referralCode : ''),
      status: status ?? this.status,
      joined: joined ?? this.joined,
      referralCount: referralCount ?? this.referralCount,
      collectionCount: collectionCount ?? this.collectionCount,
      activatedSubscriptions: activatedSubscriptions ?? this.activatedSubscriptions,
      totalCollection: totalCollection ?? this.totalCollection,
      commission: commission ?? this.commission,
      commissionPercentage: commissionPercentage ?? this.commissionPercentage,
      paymentTypes: paymentTypes ?? this.paymentTypes,
      monthlyCommission: monthlyCommission ?? this.monthlyCommission,
      collectedPayments: collectedPayments ?? this.collectedPayments,
      referrals: referrals ?? this.referrals,
    );
  }

  static int _toInt(dynamic val) {
    if (val == null) return 0;
    if (val is num) return val.toInt();
    return int.tryParse(val.toString()) ?? 0;
  }

  static double _toDouble(dynamic val) {
    if (val == null) return 0;
    if (val is num) return val.toDouble();
    return double.tryParse(val.toString()) ?? 0;
  }
}

class MonthlyCommission {
  final String month;
  final double commission;

  MonthlyCommission({
    required this.month,
    required this.commission,
  });

  factory MonthlyCommission.fromJson(Map<String, dynamic> json) {
    return MonthlyCommission(
      month: json['month']?.toString() ?? json['date']?.toString() ?? '',
      commission: (json['commission'] as num?)?.toDouble() ?? 0,
    );
  }
}

class CollectedPayment {
  final String id;
  final double amount;
  final String? subscriptionId;
  final String clientName;
  final String clientEmail;
  final String paymentMethod;
  final DateTime? createdAt;

  CollectedPayment({
    required this.id,
    required this.amount,
    this.subscriptionId,
    required this.clientName,
    required this.clientEmail,
    required this.paymentMethod,
    this.createdAt,
  });

  factory CollectedPayment.fromJson(Map<String, dynamic> json) {
    return CollectedPayment(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      subscriptionId: json['subscriptionId']?.toString() ?? json['subscription']?.toString(),
      clientName: json['clientName']?.toString() ?? json['name']?.toString() ?? 'Client',
      clientEmail: json['clientEmail']?.toString() ?? json['email']?.toString() ?? '',
      paymentMethod: json['paymentMethod']?.toString() ?? json['paymentType']?.toString() ?? 'online',
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }
}

class ReferredUserModel {
  final String id;
  final String name;
  final String email;
  final String referralCode;
  final String status;
  final DateTime? createdAt;

  ReferredUserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.referralCode,
    required this.status,
    this.createdAt,
  });

  factory ReferredUserModel.fromJson(Map<String, dynamic> json) {
    return ReferredUserModel(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      referralCode: json['referralCode']?.toString() ?? json['referral_code']?.toString() ?? '',
      status: json['status']?.toString() ?? (json['isActive'] == false ? 'inactive' : 'active'),
      createdAt: json['createdAt'] != null ? DateTime.tryParse(json['createdAt'].toString()) : null,
    );
  }
}
