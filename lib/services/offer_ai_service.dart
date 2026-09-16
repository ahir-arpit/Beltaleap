import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_client.dart';
import '../utils/api_constants.dart';
import '../model/client_model.dart';
import '../model/service_model.dart';
import '../model/offer_model.dart';

class OfferAiService {
  static Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token') ?? prefs.getString('token') ?? '';
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static Future<List<RecommendedOffer>> fetchRecommendedOffers({
    required ClientModel client,
    required List<ServiceProductItem> services,
  }) async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.aiRecommendedOffers);

      final body = jsonEncode({
        'clientName': client.name,
        'clientType': client.customerType,
        'totalVisits': client.totalVisits,
        'totalSpent': client.totalSpent,
        'services': services
            .map((s) => {'name': s.name, 'price': s.price})
            .toList(),
      });

      final response = await ApiClient.post(url, headers: headers, body: body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body);
        final list = decoded is List
            ? decoded
            : (decoded is Map
                ? (decoded['offers'] ?? decoded['data'] ?? decoded['recommendations'] ?? decoded['result'] ?? [])
                : []);
        if (list is List && list.isNotEmpty) {
          return list
              .map((e) => RecommendedOffer.fromDynamic(e))
              .where((o) => o.title.isNotEmpty)
              .toList();
        }
      }
      throw Exception('Failed to fetch recommended offers (${response.statusCode})');
    } catch (e) {
      debugPrint('FETCH RECOMMENDED OFFERS ERROR => $e');
      return generateFallbackOffers(client, services);
    }
  }

  static List<RecommendedOffer> generateFallbackOffers(ClientModel client, List<ServiceProductItem> services) {
    final clientName = client.name.trim().isNotEmpty ? client.name.trim() : 'Valued Customer';

    if (services.isEmpty) {
      return [
        RecommendedOffer(
          title: '🎉 Special Welcome Discount',
          description: 'Exclusive 20% OFF on all salon services for $clientName',
          discountLabel: '20% OFF',
        ),
      ];
    }

    final List<RecommendedOffer> list = [];
    final emojis = ['🎉', '💆', '🌸', '✨', '💅', '🌿'];

    for (int i = 0; i < services.length && i < 4; i++) {
      final service = services[i];
      final emoji = emojis[i % emojis.length];
      final discount = 15 + ((i * 5) % 15); // 15%, 20%, 25%
      final discountText = '$discount% OFF';

      list.add(
        RecommendedOffer(
          title: '$emoji ${service.name.trim()} Package',
          description: 'Special $discountText deal on ${service.name.trim()} for $clientName',
          discountLabel: discountText,
        ),
      );
    }

    return list;
  }

  static Future<String> generatePersonalizedMessage({
    required ClientModel client,
    required List<ServiceProductItem> services,
    String? selectedService,
    required int discount,
    required int validDays,
    required DateTime startDate,
    required DateTime endDate,
    String? manualOffer,
    String? salonName,
  }) async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.aiPersonalizedOffer);

      final body = jsonEncode({
        'clientName': client.name,
        'clientType': client.customerType,
        'totalVisits': client.totalVisits,
        'totalSpent': client.totalSpent,
        if (salonName != null && salonName.isNotEmpty) ...{
          'salonName': salonName,
          'businessName': salonName,
        },
        'services': services
            .map((s) => {'name': s.name, 'price': s.price})
            .toList(),
        'selectedService': selectedService,
        'discount': discount,
        'validDays': validDays,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        if (manualOffer != null && manualOffer.trim().isNotEmpty)
          'manualOffer': manualOffer.trim(),
      });

      final response = await ApiClient.post(url, headers: headers, body: body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          final msg = decoded['message']?.toString() ??
              decoded['reply']?.toString() ??
              decoded['offerMessage']?.toString() ??
              decoded['text']?.toString() ??
              decoded['content']?.toString() ??
              decoded['data']?.toString() ??
              decoded['offer']?.toString() ??
              '';
          if (msg.isNotEmpty) {
            return msg;
          }
        } else if (decoded is String && decoded.isNotEmpty) {
          return decoded;
        }
      }
      debugPrint('GENERATE PERSONALIZED OFFER STATUS => ${response.statusCode} BODY => ${response.body}');
      throw Exception('Failed to generate offer message (${response.statusCode})');
    } catch (e) {
      debugPrint('GENERATE PERSONALIZED MESSAGE ERROR => $e');
      rethrow;
    }
  }
}
