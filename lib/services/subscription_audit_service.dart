import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../model/subscription_audit_log_model.dart';
import '../utils/api_constants.dart';
import 'token_storage.dart';

class SubscriptionAuditService {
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

  // GET /api/subscription/audit-logs/all
  Future<List<SubscriptionAuditLog>> getAuditLogs({String? actionType}) async {
    try {
      final headers = await _headers();
      final url = ApiConstants.subscriptionAuditLogs(actionType: actionType);
      final uri = Uri.parse(url);

      debugPrint('========== GET SUBSCRIPTION AUDIT LOGS API ==========');
      debugPrint('URL: $uri');
      final response = await http.get(uri, headers: headers);
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');
      debugPrint('=====================================================');

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          !response.body.trim().startsWith('<')) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return SubscriptionAuditResponse.fromJson(decoded).logs;
        } else if (decoded is List) {
          return decoded
              .whereType<Map<String, dynamic>>()
              .map((e) => SubscriptionAuditLog.fromJson(e))
              .toList();
        }
      }
    } catch (e) {
      debugPrint('GET AUDIT LOGS ERROR: $e');
    }
    return [];
  }
}
