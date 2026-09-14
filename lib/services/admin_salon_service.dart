import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/admin_salon_model.dart';
import '../utils/api_constants.dart';
import 'token_storage.dart';

class AdminSalonService {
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

  // 1. GET ALL SALONS (GET /api/admin/salons)
  Future<List<AdminSalonModel>> getSalons() async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.adminSalons);

      final response = await ApiClient.get(url, headers: headers);
      debugPrint('ADMIN SALONS STATUS: ${response.statusCode}');
      debugPrint('ADMIN SALONS DATA: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body);

        List rawList = [];

        if (decoded is List) {
          rawList = decoded;
        } else if (decoded is Map<String, dynamic>) {
          if (decoded['salons'] is List) {
            rawList = decoded['salons'] as List;
          } else if (decoded['data'] is List) {
            rawList = decoded['data'] as List;
          } else if (decoded['data'] is Map && decoded['data']['salons'] is List) {
            rawList = decoded['data']['salons'] as List;
          }
        }

        return rawList
            .map((e) => AdminSalonModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to load salons: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('GET SALONS ERROR: $e');
      rethrow;
    }
  }

  // 2. GET SALON DETAIL (GET /api/admin/salons/:id)
  Future<AdminSalonModel> getSalonDetail(String salonId) async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.adminSalonDetail(salonId));

      final response = await ApiClient.get(url, headers: headers);
      debugPrint('SALON DETAIL STATUS: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body);
        final map = (decoded is Map<String, dynamic> && decoded.containsKey('salon'))
            ? decoded['salon'] as Map<String, dynamic>
            : (decoded is Map<String, dynamic> && decoded.containsKey('data'))
                ? decoded['data'] as Map<String, dynamic>
                : decoded as Map<String, dynamic>;

        return AdminSalonModel.fromJson(map);
      } else {
        throw Exception('Failed to load salon detail: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('GET SALON DETAIL ERROR: $e');
      rethrow;
    }
  }

  // 3. UPDATE SALON STATUS (PATCH /api/admin/salons/:id/status)
  Future<bool> updateSalonStatus({
    required String salonId,
    required bool isActive,
  }) async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.adminSalonStatus(salonId));

      final response = await ApiClient.patch(
        url,
        headers: headers,
        body: jsonEncode({'isActive': isActive}),
      );
      debugPrint('UPDATE SALON STATUS: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body) as Map<String, dynamic>;
        return decoded['isActive'] is bool ? decoded['isActive'] as bool : isActive;
      }
      return isActive;
    } catch (e) {
      debugPrint('UPDATE SALON STATUS ERROR: $e');
      rethrow;
    }
  }
}
