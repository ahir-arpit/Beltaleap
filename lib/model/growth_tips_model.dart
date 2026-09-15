class GrowthTipsModel {
  final QuickTip? quickTip;
  final PricingStrategy? pricingStrategy;
  final List<String> newCustomerOffers;
  final List<String> vipLoyaltyOffers;
  final SocialMediaGrowth? socialMediaGrowth;
  final String bookingCtaText;
  final String slotsMessage;
  final String source; // 'database' | 'gemini'

  GrowthTipsModel({
    this.quickTip,
    this.pricingStrategy,
    this.newCustomerOffers = const [],
    this.vipLoyaltyOffers = const [],
    this.socialMediaGrowth,
    this.bookingCtaText = '',
    this.slotsMessage = '',
    this.source = '',
  });

  factory GrowthTipsModel.fromJson(Map<String, dynamic> json, String source) {
    final tips = json['tips'] as Map<String, dynamic>? ?? {};
    return GrowthTipsModel(
      quickTip: tips['quickTip'] != null
          ? QuickTip.fromJson(Map<String, dynamic>.from(tips['quickTip']))
          : null,
      pricingStrategy: tips['pricingStrategy'] != null
          ? PricingStrategy.fromJson(Map<String, dynamic>.from(tips['pricingStrategy']))
          : null,
      newCustomerOffers: (tips['newCustomerAttraction']?['offers'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      vipLoyaltyOffers: (tips['vipLoyaltyOffers']?['offers'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      socialMediaGrowth: tips['socialMediaGrowth'] != null
          ? SocialMediaGrowth.fromJson(Map<String, dynamic>.from(tips['socialMediaGrowth']))
          : null,
      bookingCtaText: tips['bookingCTA']?['text']?.toString() ?? '',
      slotsMessage: tips['bookingCTA']?['slotsMessage']?.toString() ?? '',
      source: source,
    );
  }
}

class QuickTip {
  final String emoji, title, tip, highlight;
  QuickTip({
    required this.emoji,
    required this.title,
    required this.tip,
    required this.highlight,
  });

  factory QuickTip.fromJson(Map<String, dynamic> json) => QuickTip(
        emoji: json['emoji']?.toString() ?? '💡',
        title: json['title']?.toString() ?? 'Quick Tip',
        tip: json['tip']?.toString() ?? '',
        highlight: json['highlight']?.toString() ?? '',
      );
}

class PricingBundle {
  final String name, services, price, savings;
  PricingBundle({
    required this.name,
    required this.services,
    required this.price,
    required this.savings,
  });

  factory PricingBundle.fromJson(Map<String, dynamic> json) => PricingBundle(
        name: json['name']?.toString() ?? '',
        services: json['services']?.toString() ?? '',
        price: json['price']?.toString() ?? '',
        savings: json['savings']?.toString() ?? '',
      );
}

class PricingStrategy {
  final String title, tip;
  final List<PricingBundle> bundles;
  PricingStrategy({
    required this.title,
    required this.tip,
    required this.bundles,
  });

  factory PricingStrategy.fromJson(Map<String, dynamic> json) => PricingStrategy(
        title: json['title']?.toString() ?? 'Pricing Strategy',
        tip: json['tip']?.toString() ?? '',
        bundles: (json['bundles'] as List? ?? [])
            .map((e) => PricingBundle.fromJson(Map<String, dynamic>.from(e)))
            .toList(),
      );
}

class SocialMediaGrowth {
  final List<String> reelIdeas, captionSuggestions, hashtags;
  SocialMediaGrowth({
    required this.reelIdeas,
    required this.captionSuggestions,
    required this.hashtags,
  });

  factory SocialMediaGrowth.fromJson(Map<String, dynamic> json) => SocialMediaGrowth(
        reelIdeas: (json['reelIdeas'] as List? ?? []).map((e) => e.toString()).toList(),
        captionSuggestions:
            (json['captionSuggestions'] as List? ?? []).map((e) => e.toString()).toList(),
        hashtags: (json['hashtags'] as List? ?? []).map((e) => e.toString()).toList(),
      );
}
