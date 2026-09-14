import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../model/coupon_model.dart';
import '../utils/api_constants.dart';
import 'token_storage.dart';

class CouponService {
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

  // 1. GET — All Coupons (GET /api/coupons)
  Future<List<Coupon>> getCoupons() async {
    try {
      final headers = await _headers();
      final uri = Uri.parse(ApiConstants.coupons);

      debugPrint('========== GET ALL COUPONS API ==========');
      debugPrint('URL: $uri');
      final response = await http.get(uri, headers: headers);
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');
      debugPrint('=========================================');

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          !response.body.trim().startsWith('<')) {
        final decoded = jsonDecode(response.body);
        final rawList = decoded is Map<String, dynamic>
            ? (decoded['coupons'] ?? decoded['data'] ?? [])
            : decoded;

        if (rawList is List) {
          return rawList
              .whereType<Map<String, dynamic>>()
              .map((e) => Coupon.fromJson(e))
              .toList();
        }
      }
    } catch (e) {
      debugPrint('GET COUPONS ERROR: $e');
    }
    return [];
  }

  // 2. POST — Create Coupon (POST /api/coupons)
  Future<Coupon?> createCoupon(Map<String, dynamic> payload) async {
    try {
      final headers = await _headers();
      final uri = Uri.parse(ApiConstants.coupons);
      final body = jsonEncode(payload);

      debugPrint('========== CREATE COUPON API ==========');
      debugPrint('URL: $uri');
      debugPrint('BODY: $body');
      final response = await http.post(uri, headers: headers, body: body);
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');
      debugPrint('=======================================');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['coupon'] != null) {
          return Coupon.fromJson(Map<String, dynamic>.from(decoded['coupon']));
        }
      }
    } catch (e) {
      debugPrint('CREATE COUPON ERROR: $e');
    }
    return null;
  }

  // 3. PUT — Edit Coupon (PUT /api/coupons/:id)
  Future<Coupon?> updateCoupon(
      String couponId, Map<String, dynamic> payload) async {
    try {
      final headers = await _headers();
      final uri = Uri.parse(ApiConstants.couponDetail(couponId));
      final body = jsonEncode(payload);

      debugPrint('========== EDIT COUPON API ==========');
      debugPrint('URL: $uri');
      debugPrint('BODY: $body');
      final response = await http.put(uri, headers: headers, body: body);
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');
      debugPrint('=====================================');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && decoded['coupon'] != null) {
          return Coupon.fromJson(Map<String, dynamic>.from(decoded['coupon']));
        }
      }
    } catch (e) {
      debugPrint('EDIT COUPON ERROR: $e');
    }
    return null;
  }

  // 4. DELETE — Delete Coupon (DELETE /api/coupons/:id)
  Future<bool> deleteCoupon(String couponId) async {
    try {
      final headers = await _headers();
      final uri = Uri.parse(ApiConstants.couponDetail(couponId));

      debugPrint('========== DELETE COUPON API ==========');
      debugPrint('URL: $uri');
      final response = await http.delete(uri, headers: headers);
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');
      debugPrint('=======================================');

      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      debugPrint('DELETE COUPON ERROR: $e');
    }
    return false;
  }

  // 5. GET — Coupon Usage Logs (GET /api/coupons/logs/usage)
  Future<List<CouponUsageLog>> getUsageLogs() async {
    try {
      final headers = await _headers();
      final uri = Uri.parse(ApiConstants.couponUsageLogs);

      debugPrint('========== GET COUPON USAGE LOGS API ==========');
      debugPrint('URL: $uri');
      final response = await http.get(uri, headers: headers);
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');
      debugPrint('===============================================');

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          !response.body.trim().startsWith('<')) {
        final decoded = jsonDecode(response.body);
        final rawList = decoded is Map<String, dynamic>
            ? (decoded['logs'] ?? decoded['data'] ?? [])
            : decoded;

        if (rawList is List) {
          return rawList
              .whereType<Map<String, dynamic>>()
              .map((e) => CouponUsageLog.fromJson(e))
              .toList();
        }
      }
    } catch (e) {
      debugPrint('GET COUPON USAGE LOGS ERROR: $e');
    }
    return [];
  }
}
