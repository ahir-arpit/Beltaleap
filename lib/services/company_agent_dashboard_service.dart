import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../model/company_agent_dashboard_model.dart';
import '../utils/api_constants.dart';
import 'token_storage.dart';

class CompanyAgentDashboardService {
  static Future<String?> _getToken() async {
    final token = await TokenStorage.getToken();
    if (token != null && token.isNotEmpty) return token;

    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') ?? prefs.getString('auth_token');
  }

  Future<CompanyAgentDashboardModel> getDashboard({String? token}) async {
    try {
      final authToken = token ?? await _getToken();
      final uri = Uri.parse(ApiConstants.companyAgentDashboard);

      debugPrint('GET COMPANY AGENT DASHBOARD URL: $uri');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (authToken != null && authToken.isNotEmpty)
            'Authorization': 'Bearer $authToken',
        },
      ).timeout(const Duration(seconds: 15));

      debugPrint('GET COMPANY AGENT DASHBOARD STATUS: ${response.statusCode}');
      debugPrint('GET COMPANY AGENT DASHBOARD BODY: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        if (data is Map<String, dynamic>) {
          return CompanyAgentDashboardModel.fromJson(data);
        } else if (data is Map) {
          return CompanyAgentDashboardModel.fromJson(
            Map<String, dynamic>.from(data),
          );
        } else {
          throw const FormatException('Invalid response format');
        }
      } else {
        throw Exception(
          'Failed to load company agent dashboard (Status: ${response.statusCode})',
        );
      }
    } catch (e) {
      debugPrint('Error fetching company agent dashboard: $e');
      rethrow;
    }
  }
}
