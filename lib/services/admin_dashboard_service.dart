import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../model/admin_stats_model.dart';
import '../model/ai_stats_model.dart';
import '../utils/api_constants.dart';
import 'token_storage.dart';

class AdminDashboardService {
  static Future<String?> _getToken() async {
    final token = await TokenStorage.getToken();
    if (token != null && token.isNotEmpty) return token;

    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') ?? prefs.getString('auth_token');
  }

  static Future<Map<String, String>> _headers() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<AdminStatsModel> getAdminStats() async {
    final headers = await _headers();
    final url = Uri.parse(ApiConstants.adminStats);

    final response = await http.get(url, headers: headers);
    print('STATUS: ${response.statusCode}');
    print('DATA: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      final json = jsonDecode(response.body);
      final data = (json is Map<String, dynamic> && json.containsKey('data'))
          ? json['data']
          : json;
      return AdminStatsModel.fromJson(data as Map<String, dynamic>);
    } else {
      throw Exception('Failed to load Admin Stats: ${response.statusCode}');
    }
  }

  Future<AiStatsModel> getCurrentMonthAiStats() async {
    final headers = await _headers();
    final url = Uri.parse(ApiConstants.aiCurrentMonthStats);

    final response = await http.get(url, headers: headers);
    print('AI TOKEN STATS STATUS: ${response.statusCode}');
    print('AI TOKEN STATS DATA: ${response.body}');

    if (response.statusCode == 200 || response.statusCode == 201) {
      final json = jsonDecode(response.body);
      final data = (json is Map<String, dynamic> && json.containsKey('data'))
          ? json['data']
          : json;
      return AiStatsModel.fromJson(data as Map<String, dynamic>);
    } else {
      return AiStatsModel.fromJson(null);
    }
  }
}
