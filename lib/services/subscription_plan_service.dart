import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../model/subscription_plan_model.dart';
import '../utils/api_constants.dart';

import 'token_storage.dart';

class SubscriptionPlanService {
  Future<Map<String, String>> _headers() async {
    String? token = await TokenStorage.getToken();
    if (token == null || token.isEmpty) {
      final prefs = await SharedPreferences.getInstance();
      token = prefs.getString('token') ?? prefs.getString('auth_token') ?? '';
    }
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // 1. GET — All Subscription Plans (GET /api/subscription-plans)
  Future<List<SubscriptionPlan>> getPlans() async {
    try {
      final headers = await _headers();
      final uri = Uri.parse(ApiConstants.subscriptionPlans);

      debugPrint('========== GET SUBSCRIPTION PLANS API ==========');
      debugPrint('URL: $uri');
      final response = await http.get(uri, headers: headers);
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');
      debugPrint('=================================================');

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          !response.body.trim().startsWith('<')) {
        final decoded = jsonDecode(response.body);
        final rawList = decoded is Map<String, dynamic>
            ? (decoded['plans'] ?? decoded['data'] ?? [])
            : decoded;

        if (rawList is List) {
          return rawList
              .whereType<Map<String, dynamic>>()
              .map((e) => SubscriptionPlan.fromJson(e))
              .toList();
        }
      }
    } catch (e) {
      debugPrint('GET SUBSCRIPTION PLANS ERROR: $e');
    }
    return [];
  }

  // 2. POST — Create/Add Plan (POST /api/subscription-plans)
  Future<SubscriptionPlan?> createPlan({
    required String name,
    required int duration,
    required double mrp,
    required double discountPrice,
    required String features,
    required String description,
    required bool isActive,
    required int bonusDays,
    required int bonusMonths,
  }) async {
    try {
      final headers = await _headers();
      final uri = Uri.parse(ApiConstants.subscriptionPlans);
      final body = jsonEncode({
        'name': name,
        'duration': duration,
        'mrp': mrp,
        'discountPrice': discountPrice,
        'features': features,
        'description': description,
        'isActive': isActive,
        'bonusDays': bonusDays,
        'bonusMonths': bonusMonths,
      });

      debugPrint('========== CREATE SUBSCRIPTION PLAN API ==========');
      debugPrint('URL: $uri');
      debugPrint('BODY: $body');
      final response = await http.post(uri, headers: headers, body: body);
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');
      debugPrint('==================================================');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['plan'] != null) {
          return SubscriptionPlan.fromJson(Map<String, dynamic>.from(decoded['plan']));
        }
      }
    } catch (e) {
      debugPrint('CREATE SUBSCRIPTION PLAN ERROR: $e');
    }
    return null;
  }

  // 3. PUT — Edit Plan (PUT /api/subscription-plans/:planId)
  Future<SubscriptionPlan?> updatePlan({
    required String planId,
    required String name,
    required int duration,
    required double mrp,
    required double discountPrice,
    required String features,
    required String description,
    required bool isActive,
    required int bonusDays,
    required int bonusMonths,
  }) async {
    try {
      final headers = await _headers();
      final uri = Uri.parse(ApiConstants.subscriptionPlanDetail(planId));
      final body = jsonEncode({
        'name': name,
        'duration': duration,
        'mrp': mrp,
        'discountPrice': discountPrice,
        'features': features,
        'description': description,
        'isActive': isActive,
        'bonusDays': bonusDays,
        'bonusMonths': bonusMonths,
      });

      debugPrint('========== UPDATE SUBSCRIPTION PLAN API ==========');
      debugPrint('URL: $uri');
      debugPrint('BODY: $body');
      final response = await http.put(uri, headers: headers, body: body);
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');
      debugPrint('==================================================');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['plan'] != null) {
          return SubscriptionPlan.fromJson(Map<String, dynamic>.from(decoded['plan']));
        }
      }
    } catch (e) {
      debugPrint('UPDATE SUBSCRIPTION PLAN ERROR: $e');
    }
    return null;
  }

  // 4. DELETE — Delete Plan (DELETE /api/subscription-plans/:planId)
  Future<bool> deletePlan(String planId) async {
    try {
      final headers = await _headers();
      final uri = Uri.parse(ApiConstants.subscriptionPlanDetail(planId));

      debugPrint('========== DELETE SUBSCRIPTION PLAN API ==========');
      debugPrint('URL: $uri');
      final response = await http.delete(uri, headers: headers);
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');
      debugPrint('==================================================');

      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      debugPrint('DELETE SUBSCRIPTION PLAN ERROR: $e');
    }
    return false;
  }

  // 5. POST — Seed Plans (POST /api/subscription-plans/seed)
  Future<bool> seedPlans() async {
    try {
      final headers = await _headers();
      final uri = Uri.parse(ApiConstants.seedSubscriptionPlans);

      debugPrint('========== SEED SUBSCRIPTION PLANS API ==========');
      debugPrint('URL: $uri');
      final response = await http.post(uri, headers: headers, body: jsonEncode({}));
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');
      debugPrint('=================================================');

      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      debugPrint('SEED SUBSCRIPTION PLANS ERROR: $e');
    }
    return false;
  }
}
