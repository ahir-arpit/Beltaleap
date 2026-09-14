class RecommendedOffer {
  final String title;
  final String description;
  final String discountLabel;

  RecommendedOffer({
    required this.title,
    required this.description,
    required this.discountLabel,
  });

  factory RecommendedOffer.fromDynamic(dynamic json) {
    if (json == null) {
      return RecommendedOffer(title: '', description: '', discountLabel: '');
    }
    if (json is String) {
      return RecommendedOffer(
        title: json,
        description: '',
        discountLabel: '',
      );
    }
    if (json is Map) {
      final map = Map<String, dynamic>.from(json);
      return RecommendedOffer(
        title: map['title']?.toString() ??
            map['name']?.toString() ??
            map['offer']?.toString() ??
            map['service']?.toString() ??
            map['recommendation']?.toString() ??
            '',
        description: map['description']?.toString() ?? map['details']?.toString() ?? '',
        discountLabel: map['discountLabel']?.toString() ??
            map['discount']?.toString() ??
            map['offerLabel']?.toString() ??
            map['percentage']?.toString() ??
            '',
      );
    }
    return RecommendedOffer(
      title: json.toString(),
      description: '',
      discountLabel: '',
    );
  }

  factory RecommendedOffer.fromJson(Map<String, dynamic> json) => RecommendedOffer.fromDynamic(json);
}

