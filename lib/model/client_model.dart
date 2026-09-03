import 'package:flutter/material.dart';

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
  final String? referredBy;
  final int referrals;
  final String notes;
  final DateTime? birthday;
  final DateTime? anniversary;

  ClientModel({
    required this.id,
    required this.name,
    required this.phone,
    this.email = '',
    required this.totalVisits,
    required this.totalSpent,
    required this.lastVisit,
    required this.customerType,
    required this.status,
    this.skinType = '',
    this.hairType = '',
    this.referralCode = '',
    this.referredBy,
    this.referrals = 0,
    this.notes = '',
    this.birthday,
    this.anniversary,
  });

  factory ClientModel.fromJson(Map<String, dynamic> json) {
    // ✅ SAFE MAP (support root or nested { "client": { ... } })
    final data = (json['client'] is Map)
        ? Map<String, dynamic>.from(json['client'])
        : json;

    // lastVisit → "May 16"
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

    return ClientModel(
      id: data['_id']?.toString() ?? '',

      name: data['name']?.toString() ?? '',

      phone: data['phone']?.toString() ?? '',

      email: data['email']?.toString() ?? '',

      totalVisits: int.tryParse(data['totalVisits'].toString()) ?? 0,

      totalSpent: double.tryParse(data['totalSpent'].toString()) ?? 0.0,

      lastVisit: lastVisitStr,

      customerType: data['customerType']?.toString() ?? 'new',

      status: data['status']?.toString() ?? 'active',

      skinType: data['skinType']?.toString() ?? '',

      hairType: data['hairType']?.toString() ?? '',

      referralCode: data['referralCode']?.toString() ?? '',

      // ✅ FIX
      referredBy: data['referredBy']?.toString(),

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

  // ── POST/PUT body ─────────────────────────────────────────
  Map<String, dynamic> toJson() => {
    'name': name,
    'phone': phone,
    if (email.isNotEmpty) 'email': email,
    'customerType': customerType,
    if (skinType.isNotEmpty) 'skinType': skinType.toLowerCase(),
    if (hairType.isNotEmpty) 'hairType': hairType.toLowerCase(),
    if (referredBy != null && referredBy!.isNotEmpty) 'referredBy': referredBy,
    if (notes.isNotEmpty) 'notes': notes,
    if (birthday != null) 'birthday': birthday!.toIso8601String(),
    if (anniversary != null) 'anniversary': anniversary!.toIso8601String(),
  };

  // ── Avatar initials ───────────────────────────────────────
  String get initial => name.trim().isNotEmpty
      ? name.trim().split(' ').map((e) => e[0]).take(2).join().toUpperCase()
      : 'U';

  // ── Display status ────────────────────────────────────────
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

  // ── Status Color ──────────────────────────────────────────
  Color get statusColor {
    switch (customerType.toLowerCase()) {
      case 'regular':
        return const Color(0xFF10B981); // Emerald Green
      case 'vip':
        return const Color(0xFFF59E0B); // Amber / Gold
      case 'inactive':
        return const Color(0xFF9CA3AF); // Muted Grey
      case 'new':
      default:
        return const Color(0xFFEC4899); // Pink
    }
  }

  // ── CopyWith ──────────────────────────────────────────────
  ClientModel copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    int? totalVisits,
    double? totalSpent,
    String? lastVisit,
    String? customerType,
    String? status,
    String? skinType,
    String? hairType,
    String? referralCode,
    String? referredBy,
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
      lastVisit: lastVisit ?? this.lastVisit,
      customerType: customerType ?? this.customerType,
      status: status ?? this.status,
      skinType: skinType ?? this.skinType,
      hairType: hairType ?? this.hairType,
      referralCode: referralCode ?? this.referralCode,
      referredBy: referredBy ?? this.referredBy,
      referrals: referrals ?? this.referrals,
      notes: notes ?? this.notes,
      birthday: birthday ?? this.birthday,
      anniversary: anniversary ?? this.anniversary,
    );
  }
}
