import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/admin_notification_model.dart';
import '../utils/api_constants.dart';
import 'api_client.dart';
import 'token_storage.dart';

class AdminNotificationService {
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

  Future<List<AdminNotification>> fetchNotifications() async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.adminNotifications);

      debugPrint('========== GET ADMIN NOTIFICATIONS API ==========');
      debugPrint('URL: $url');
      final response = await ApiClient.get(url, headers: headers);
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');
      debugPrint('=================================================');

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          !response.body.trim().startsWith('<')) {
        final decoded = jsonDecode(response.body);
        if (decoded is List) {
          return decoded
              .whereType<Map<String, dynamic>>()
              .map((e) => AdminNotification.fromJson(e))
              .toList();
        } else if (decoded is Map<String, dynamic>) {
          final List listData = decoded['notifications'] ?? decoded['data'] ?? [];
          return listData
              .whereType<Map<String, dynamic>>()
              .map((e) => AdminNotification.fromJson(e))
              .toList();
        }
      }
    } catch (e) {
      debugPrint('FETCH ADMIN NOTIFICATIONS ERROR: $e');
    }
    return [];
  }
}
