class OwnerOffer {
  final String id;
  final String title;
  final String description;
  final String badge;
  final String offerType;

  final String discountType;
  final double discountValue;

  final DateTime validFrom;
  final DateTime validUntil;

  final String buttonText;
  final String status;

  OwnerOffer({
    required this.id,
    required this.title,
    required this.description,
    required this.badge,
    required this.offerType,
    required this.discountType,
    required this.discountValue,
    required this.validFrom,
    required this.validUntil,
    required this.buttonText,
    required this.status,
  });

  factory OwnerOffer.fromJson(Map<String, dynamic> json) {
    final discount =
        json['discount'] is Map ? json['discount'] as Map<String, dynamic> : {};

    DateTime parseDate(dynamic dateVal) {
      if (dateVal == null) return DateTime.now();
      try {
        return DateTime.parse(dateVal.toString());
      } catch (_) {
        return DateTime.now();
      }
    }

    return OwnerOffer(
      id: json['_id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      badge: json['badge']?.toString() ?? 'OFFER',
      offerType: json['offerType']?.toString() ?? 'general',

      discountType: discount['type']?.toString() ?? 'percentage',
      discountValue: (discount['value'] as num?)?.toDouble() ?? 0.0,

      validFrom: parseDate(json['validFrom']),
      validUntil: parseDate(json['validUntil']),

      buttonText: json['buttonText']?.toString() ?? 'Get Offer',
      status: json['status']?.toString() ?? 'active',
    );
  }
}
