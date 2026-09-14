import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../model/subscription_payment_model.dart';
import '../utils/api_constants.dart';
import 'token_storage.dart';

class SubscriptionPaymentService {
  static Future<String?> _getToken() async {
    final token = await TokenStorage.getToken();
    if (token != null && token.isNotEmpty) return token;

    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') ?? prefs.getString('auth_token');
  }

  static Future<Map<String, String>> _headers({String? token}) async {
    final authToken = token ?? await _getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (authToken != null && authToken.isNotEmpty) 'Authorization': 'Bearer $authToken',
    };
  }

  static dynamic _safeJsonDecode(String body) {
    final trimmed = body.trim();
    if (trimmed.startsWith('<') ||
        trimmed.contains('<!DOCTYPE') ||
        trimmed.contains('<html')) {
      throw const FormatException('Server returned HTML error response instead of JSON');
    }
    return jsonDecode(body);
  }

  /// Main API call as per backend API documentation:
  /// GET /api/subscription/payments/all
  /// Header: Authorization: Bearer {token}
  /// Query params: status (completed/pending/failed/refunded), month (1-12), year (2026...)
  Future<SubscriptionPaymentsResponse> getSubscriptionPayments({
    String? status,
    int? month,
    int? year,
    String? token,
  }) async {
    final headers = await _headers(token: token);

    final queryParameters = <String, String>{};
    if (status != null && status != 'all') {
      queryParameters['status'] = status;
    }
    if (month != null) {
      queryParameters['month'] = month.toString();
    }
    if (year != null) {
      queryParameters['year'] = year.toString();
    }

    // 1. Primary Endpoint: /api/subscription/payments/all
    try {
      final uri = Uri.parse(ApiConstants.subscriptionPaymentsAll)
          .replace(queryParameters: queryParameters.isNotEmpty ? queryParameters : null);
      debugPrint('GET SUBSCRIPTION PAYMENTS ALL URL: $uri');

      final response = await http.get(uri, headers: headers);
      debugPrint('GET SUBSCRIPTION PAYMENTS ALL STATUS: ${response.statusCode}');

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          !response.body.trim().startsWith('<')) {
        final data = _safeJsonDecode(response.body);
        return SubscriptionPaymentsResponse.fromDynamic(data);
      }
    } catch (e) {
      debugPrint('GET SUBSCRIPTION PAYMENTS ALL ERROR: $e');
    }

    // 2. Fallback Endpoint: /api/admin/subscription-payments
    try {
      final uri2 = Uri.parse(ApiConstants.adminSubscriptionPayments)
          .replace(queryParameters: queryParameters.isNotEmpty ? queryParameters : null);
      debugPrint('GET SUBSCRIPTION PAYMENTS FALLBACK 1 URL: $uri2');

      final response2 = await http.get(uri2, headers: headers);
      if ((response2.statusCode == 200 || response2.statusCode == 201) &&
          !response2.body.trim().startsWith('<')) {
        final data2 = _safeJsonDecode(response2.body);
        return SubscriptionPaymentsResponse.fromDynamic(data2);
      }
    } catch (e) {
      debugPrint('GET SUBSCRIPTION PAYMENTS FALLBACK 1 ERROR: $e');
    }

    // 3. Secondary Fallback Endpoint: /api/subscription/payments
    try {
      final uri3 = Uri.parse('${ApiConstants.baseUrl}/subscription/payments')
          .replace(queryParameters: queryParameters.isNotEmpty ? queryParameters : null);
      final response3 = await http.get(uri3, headers: headers);
      if ((response3.statusCode == 200 || response3.statusCode == 201) &&
          !response3.body.trim().startsWith('<')) {
        final data3 = _safeJsonDecode(response3.body);
        return SubscriptionPaymentsResponse.fromDynamic(data3);
      }
    } catch (e) {
      debugPrint('GET SUBSCRIPTION PAYMENTS FALLBACK 2 ERROR: $e');
    }

    // Return clean empty response if no data returned from server
    return SubscriptionPaymentsResponse(
      payments: [],
      summary: PaymentSummary(
        totalRevenue: 0,
        totalDiscount: 0,
        totalProfit: 0,
      ),
    );
  }

  /// Backward-compatible wrapper for getSubscriptionPayments
  Future<SubscriptionPaymentResponse> getPayments({
    String? token,
    String status = 'all',
    int page = 1,
    int limit = 20,
    String search = '',
    int? month,
    int? year,
  }) async {
    return getSubscriptionPayments(
      status: status,
      month: month,
      year: year,
      token: token,
    );
  }
}
