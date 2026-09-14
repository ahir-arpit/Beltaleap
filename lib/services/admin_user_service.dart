import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/admin_user_model.dart';
import '../model/admin_user_action_models.dart';
import '../utils/api_constants.dart';
import 'token_storage.dart';

class AdminUserService {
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

  // 1. GET USERS LIST
  Future<List<AdminUserModel>> getUsers() async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.adminUsers);

      final response = await ApiClient.get(url, headers: headers);

      print('ADMIN USERS STATUS: ${response.statusCode}');
      print('ADMIN USERS DATA: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body);

        List rawList = [];

        if (decoded is List) {
          rawList = decoded;
        } else if (decoded is Map<String, dynamic>) {
          if (decoded['users'] is List) {
            rawList = decoded['users'] as List;
          } else if (decoded['data'] is List) {
            rawList = decoded['data'] as List;
          } else if (decoded['data'] is Map && decoded['data']['users'] is List) {
            rawList = decoded['data']['users'] as List;
          }
        }

        return rawList
            .map((e) => AdminUserModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } else {
        throw Exception('Failed to load users: ${response.statusCode}');
      }
    } catch (e) {
      print('GET USERS ERROR: $e');
      rethrow;
    }
  }

  // 2. SUBSCRIPTION HISTORY (GET /api/subscription/by-owner/:ownerId)
  Future<SubscriptionHistoryResponse> getSubscriptionHistory(String ownerId) async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.subscriptionByOwner(ownerId));

      final response = await ApiClient.get(url, headers: headers);
      print('SUBSCRIPTION HISTORY STATUS: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body);

        if (decoded is Map<String, dynamic>) {
          return SubscriptionHistoryResponse.fromJson(decoded);
        }

        if (decoded is List) {
          final subs = decoded
              .whereType<Map<String, dynamic>>()
              .map((e) => SubscriptionModel.fromJson(e))
              .toList();

          num totalRevenue = 0, totalDiscount = 0;
          for (final s in subs) {
            totalRevenue += s.amount;
            totalDiscount += s.discount;
          }

          return SubscriptionHistoryResponse(
            subscriptions: subs,
            summary: SubscriptionSummary(
              totalRevenue: totalRevenue,
              totalDiscount: totalDiscount,
              totalProfit: totalRevenue - totalDiscount,
            ),
          );
        }

        throw Exception('Unexpected response format for subscription history');
      } else {
        throw Exception('Failed to load subscription history: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('GET SUBSCRIPTION HISTORY ERROR: $e');
      rethrow;
    }
  }

  // 3. PAYMENT HISTORY (GET /api/subscription/payments/by-owner/:ownerId)
  Future<PaymentHistoryResponse> getPaymentHistory(String ownerId) async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.paymentHistoryByOwner(ownerId));

      final response = await ApiClient.get(url, headers: headers);
      print('PAYMENT HISTORY STATUS: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final decoded = jsonDecode(response.body);

        if (decoded is Map<String, dynamic>) {
          return PaymentHistoryResponse.fromJson(decoded);
        }

        if (decoded is List) {
          final payments = decoded
              .whereType<Map<String, dynamic>>()
              .map((e) => PaymentModel.fromJson(e))
              .toList();

          num totalRevenue = 0, totalDiscount = 0;
          for (final p in payments) {
            totalRevenue += p.amount;
            totalDiscount += p.discount;
          }

          return PaymentHistoryResponse(
            payments: payments,
            summary: PaymentSummary(
              totalRevenue: totalRevenue,
              totalDiscount: totalDiscount,
              totalProfit: totalRevenue - totalDiscount,
            ),
          );
        }

        throw Exception('Unexpected response format for payment history');
      } else {
        throw Exception('Failed to load payment history: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('GET PAYMENT HISTORY ERROR: $e');
      rethrow;
    }
  }

  // 4. GET CONTROLS (GET /api/admin-controls/:userId)
  Future<AdminControlsModel> getAdminControls(String userId) async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.adminControls(userId));

      final response = await ApiClient.get(url, headers: headers);
      print('GET CONTROLS STATUS: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body);
        final map = (data is Map<String, dynamic> && data.containsKey('controls'))
            ? data['controls'] as Map<String, dynamic>
            : (data as Map<String, dynamic>);
        return AdminControlsModel.fromJson(map);
      } else {
        throw Exception('Failed to load controls: ${response.statusCode}');
      }
    } catch (e) {
      print('GET CONTROLS ERROR: $e');
      rethrow;
    }
  }

  // 5. UPDATE CONTROLS (PUT /api/admin-controls/:userId)
  Future<bool> updateAdminControls(String userId, AdminControlsModel controls) async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.adminControls(userId));

      final response = await ApiClient.put(
        url,
        headers: headers,
        body: jsonEncode(controls.toJson()),
      );
      print('UPDATE CONTROLS STATUS: ${response.statusCode}');

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print('UPDATE CONTROLS ERROR: $e');
      rethrow;
    }
  }

  // 6. TOGGLE STATUS / DEACTIVATE (PATCH /api/admin/users/:id/toggle-status)
  Future<bool> toggleUserStatus(String userId) async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.toggleUserStatus(userId));

      final response = await ApiClient.patch(url, headers: headers);
      print('TOGGLE STATUS STATUS: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        return data['isActive'] is bool ? data['isActive'] as bool : false;
      }
      return false;
    } catch (e) {
      print('TOGGLE STATUS ERROR: $e');
      rethrow;
    }
  }

  // 7. EDIT USER (PUT /api/admin/users/:id)
  Future<AdminUserModel> updateUser({
    required String userId,
    required String name,
    required String email,
    required String phone,
    String? password,
    bool? isActive,
  }) async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.adminUserDetail(userId));

      final Map<String, dynamic> body = {
        'name': name,
        'email': email,
        'phone': phone,
        if (password != null && password.trim().isNotEmpty)
          'password': password.trim(),
        if (isActive != null) 'isActive': isActive,
      };

      final response = await ApiClient.put(
        url,
        headers: headers,
        body: jsonEncode(body),
      );
      print('UPDATE USER STATUS: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final userMap = data['user'] is Map<String, dynamic>
            ? data['user'] as Map<String, dynamic>
            : data;
        return AdminUserModel.fromJson(userMap);
      } else {
        throw Exception('Failed to update user: ${response.statusCode}');
      }
    } catch (e) {
      print('UPDATE USER ERROR: $e');
      rethrow;
    }
  }

  // 8. DELETE USER (DELETE /api/admin/users/:id)
  Future<bool> deleteUser(String userId) async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.adminUserDetail(userId));

      final response = await ApiClient.delete(url, headers: headers);
      print('DELETE USER STATUS: ${response.statusCode}');

      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      print('DELETE USER ERROR: $e');
      rethrow;
    }
  }
}
