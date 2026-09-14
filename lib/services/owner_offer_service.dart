import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../model/owner_offer_model.dart';
import '../utils/api_constants.dart';

import 'token_storage.dart';

class OwnerOfferService {
  static Future<String?> _getToken() async {
    final token = await TokenStorage.getToken();
    if (token != null && token.isNotEmpty) return token;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') ?? prefs.getString('auth_token') ?? prefs.getString('admin_token');
  }

  Future<List<OwnerOffer>> getOwnerOffers({
    String status = 'active',
    int limit = 5,
    String? token,
  }) async {
    try {
      final authToken = token ?? await _getToken();
      final uri = Uri.parse(
        ApiConstants.ownerOffers(status: status, limit: limit),
      );

      debugPrint('GET OWNER OFFERS URL: $uri');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (authToken != null && authToken.isNotEmpty)
            'Authorization': 'Bearer $authToken',
        },
      ).timeout(const Duration(seconds: 15));

      debugPrint('GET OWNER OFFERS STATUS: ${response.statusCode}');
      debugPrint('GET OWNER OFFERS BODY: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data is Map && data['offers'] is List) {
          final List offers = data['offers'];
          return offers
              .map((e) => OwnerOffer.fromJson(Map<String, dynamic>.from(e)))
              .toList();
        }
      }
    } catch (e) {
      debugPrint('Error fetching owner offers: $e');
    }
    return [];
  }
}
