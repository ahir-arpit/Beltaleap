import 'package:flutter/material.dart';

class ReferredByInfo {
  final String id;
  final String name;
  final String? phone;
  final String? email;

  ReferredByInfo({
    required this.id,
    required this.name,
    this.phone,
    this.email,
  });

  factory ReferredByInfo.fromJson(Map<String, dynamic> json) {
    return ReferredByInfo(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
      phone: json['phone']?.toString(),
      email: json['email']?.toString(),
    );
  }
}

class AssignedToInfo {
  final String id;
  final String name;

  AssignedToInfo({
    required this.id,
    required this.name,
  });

  factory AssignedToInfo.fromJson(Map<String, dynamic> json) {
    return AssignedToInfo(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? '',
    );
  }
}

class CreateClientRequest {
  final String name;
  final String phone;
  final String? email;
  final String customerType;
  final String? birthday;
  final String? anniversary;
  final String? skinType;
  final String? hairType;
  final String? notes;
  final String? referredBy;
  final String? assignedTo;

  CreateClientRequest({
    required this.name,
    required this.phone,
    this.email,
    required this.customerType,
    this.birthday,
    this.anniversary,
    this.skinType,
    this.hairType,
    this.notes,
    this.referredBy,
    this.assignedTo,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      'name': name,
      'phone': phone,
      'customerType': customerType,
    };
    if (email != null && email!.isNotEmpty) data['email'] = email;
    if (birthday != null && birthday!.isNotEmpty) data['birthday'] = birthday;
    if (anniversary != null && anniversary!.isNotEmpty) data['anniversary'] = anniversary;
    if (skinType != null && skinType!.isNotEmpty) data['skinType'] = skinType!.toLowerCase();
    if (hairType != null && hairType!.isNotEmpty) data['hairType'] = hairType!.toLowerCase();
    if (notes != null && notes!.isNotEmpty) data['notes'] = notes;
    if (referredBy != null && referredBy!.isNotEmpty) data['referredBy'] = referredBy;
    if (assignedTo != null && assignedTo!.isNotEmpty) data['assignedTo'] = assignedTo;
    return data;
  }
}

class ClientModel {
  final String id;
  final String name;
  final String phone;
  final String email;
  final int totalVisits;
  final double totalSpent;
  final String lastVisit;
  final String customerType;
  final String status;
  final String skinType;
  final String hairType;
  final String referralCode;
  final ReferredByInfo? referredByInfo;
  final AssignedToInfo? assignedToInfo;
  final int referrals;
  final String notes;
  final DateTime? birthday;
  final DateTime? anniversary;

  final double totalPaid;
  final double totalDue;

  String? get referredBy => referredByInfo?.name;
  String? get assignedTo => assignedToInfo?.name;

  ClientModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email = '',
    required this.totalVisits,
    required this.totalSpent,
    this.totalPaid = 0.0,
    this.totalDue = 0.0,
    required this.lastVisit,
    required this.customerType,
    required this.status,
    this.skinType = '',
    this.hairType = '',
    this.referralCode = '',
    String? referredBy,
    String? assignedTo,
    ReferredByInfo? referredByInfo,
    AssignedToInfo? assignedToInfo,
    this.referrals = 0,
    this.notes = '',
    this.birthday,
    this.anniversary,
  })  : referredByInfo = referredByInfo ??
            (referredBy != null && referredBy.isNotEmpty
                ? ReferredByInfo(id: referredBy, name: referredBy)
                : null),
        assignedToInfo = assignedToInfo ??
            (assignedTo != null && assignedTo.isNotEmpty
                ? AssignedToInfo(id: assignedTo, name: assignedTo)
                : null);

  factory ClientModel.fromJson(Map<String, dynamic> json) {
    final data = (json['client'] is Map)
        ? Map<String, dynamic>.from(json['client'])
        : json;

    String lastVisitStr = '';
    if (data['lastVisit'] != null) {
      final date = DateTime.tryParse(data['lastVisit'].toString());
      if (date != null) {
        const months = [
          '',
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ];
        lastVisitStr = '${months[date.month]} ${date.day}';
      }
    }

    ReferredByInfo? refInfo;
    if (data['referredBy'] is Map) {
      refInfo = ReferredByInfo.fromJson(Map<String, dynamic>.from(data['referredBy']));
    } else if (data['referredBy'] != null && data['referredBy'].toString().isNotEmpty) {
      refInfo = ReferredByInfo(id: data['referredBy'].toString(), name: data['referredBy'].toString());
    }

    AssignedToInfo? assignInfo;
    if (data['assignedTo'] is Map) {
      assignInfo = AssignedToInfo.fromJson(Map<String, dynamic>.from(data['assignedTo']));
    } else if (data['assignedTo'] != null && data['assignedTo'].toString().isNotEmpty) {
      assignInfo = AssignedToInfo(id: data['assignedTo'].toString(), name: data['assignedTo'].toString());
    }

    return ClientModel(
      id: data['_id']?.toString() ?? data['id']?.toString() ?? '',
      name: data['name']?.toString() ?? '',
      phone: data['phone']?.toString() ?? '',
      email: data['email']?.toString() ?? '',
      totalVisits: int.tryParse(data['totalVisits'].toString()) ?? 0,
      totalSpent: double.tryParse(data['totalSpent'].toString()) ?? 0.0,
      totalPaid: double.tryParse(
              (data['totalPaid'] ?? data['paidAmount'] ?? data['paid'] ?? 0)
                  .toString()) ??
          0.0,
      totalDue: double.tryParse(
              (data['totalDue'] ?? data['dueAmount'] ?? data['due'] ?? 0)
                  .toString()) ??
          0.0,
      lastVisit: lastVisitStr,
      customerType: data['customerType']?.toString() ?? 'new',
      status: data['status']?.toString() ?? 'active',
      skinType: data['skinType']?.toString() ?? '',
      hairType: data['hairType']?.toString() ?? '',
      referralCode: data['referralCode']?.toString() ??
          data['code']?.toString() ??
          data['clientCode']?.toString() ??
          data['refCode']?.toString() ??
          '',
      referredByInfo: refInfo,
      assignedToInfo: assignInfo,
      referrals: int.tryParse(data['referrals'].toString()) ?? 0,
      notes: data['notes']?.toString() ?? '',
      birthday: data['birthday'] != null
          ? DateTime.tryParse(data['birthday'].toString())
          : null,
      anniversary: data['anniversary'] != null
          ? DateTime.tryParse(data['anniversary'].toString())
          : null,
    );
  }

  static String formatDateOnly(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    if (email.isNotEmpty) 'email': email,
    'customerType': customerType,
    if (skinType.isNotEmpty) 'skinType': skinType.toLowerCase(),
    if (hairType.isNotEmpty) 'hairType': hairType.toLowerCase(),
    if (referredByInfo != null) 'referredBy': referredByInfo!.id.isNotEmpty ? referredByInfo!.id : referredByInfo!.name,
    if (assignedToInfo != null) 'assignedTo': assignedToInfo!.id.isNotEmpty ? assignedToInfo!.id : assignedToInfo!.name,
    if (notes.isNotEmpty) 'notes': notes,
    if (birthday != null) 'birthday': formatDateOnly(birthday!),
    if (anniversary != null) 'anniversary': formatDateOnly(anniversary!),
  };

  String get initial => name.trim().isNotEmpty
      ? name.trim().split(' ').map((e) => e[0]).take(2).join().toUpperCase()
      : 'U';

  String get displayStatus {
    switch (customerType.toLowerCase()) {
      case 'new':
        return 'New';
      case 'regular':
        return 'Regular';
      case 'vip':
        return 'VIP';
      case 'inactive':
        return 'Inactive';
      default:
        return 'New';
    }
  }

  Color get statusColor {
    switch (customerType.toLowerCase()) {
      case 'regular':
        return const Color(0xFF10B981);
      case 'vip':
        return const Color(0xFFF59E0B);
      case 'inactive':
        return const Color(0xFF9CA3AF);
      case 'new':
      default:
        return const Color(0xFFEC4899);
    }
  }

  ClientModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    int? totalVisits,
    double? totalSpent,
    double? totalPaid,
    double? totalDue,
    String? lastVisit,
    String? customerType,
    String? status,
    String? skinType,
    String? hairType,
    String? referralCode,
    String? referredBy,
    String? assignedTo,
    ReferredByInfo? referredByInfo,
    AssignedToInfo? assignedToInfo,
    int? referrals,
    String? notes,
    DateTime? birthday,
    DateTime? anniversary,
  }) {
    return ClientModel(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      totalVisits: totalVisits ?? this.totalVisits,
      totalSpent: totalSpent ?? this.totalSpent,
      totalPaid: totalPaid ?? this.totalPaid,
      totalDue: totalDue ?? this.totalDue,
      lastVisit: lastVisit ?? this.lastVisit,
      customerType: customerType ?? this.customerType,
      status: status ?? this.status,
      skinType: skinType ?? this.skinType,
      hairType: hairType ?? this.hairType,
      referralCode: referralCode ?? this.referralCode,
      referredBy: referredBy,
      assignedTo: assignedTo,
      referredByInfo: referredByInfo ?? this.referredByInfo,
      assignedToInfo: assignedToInfo ?? this.assignedToInfo,
      referrals: referrals ?? this.referrals,
      notes: notes ?? this.notes,
      birthday: birthday ?? this.birthday,
      anniversary: anniversary ?? this.anniversary,
    );
  }
}
