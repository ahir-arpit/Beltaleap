import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../model/admin_subscription_model.dart';
import '../utils/api_constants.dart';

class AdminSubscriptionService {
  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token =
        prefs.getString('token') ?? prefs.getString('auth_token') ?? '';
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // 1. GET — All Users With Subscription (GET /api/subscription/users/all?status=active&search=Naveen)
  Future<List<UserSubscription>> getAllUsersWithSubscription({
    String? status,
    String? search,
  }) async {
    try {
      final headers = await _headers();
      final Map<String, String> queryParams = {};
      if (status != null &&
          status.isNotEmpty &&
          status.toLowerCase() != 'all') {
        queryParams['status'] = status.toLowerCase();
      }
      if (search != null && search.trim().isNotEmpty) {
        queryParams['search'] = search.trim();
      }

      final uri = Uri.parse(
        ApiConstants.subscriptionUsersAll,
      ).replace(queryParameters: queryParams.isNotEmpty ? queryParams : null);

      debugPrint('========== GET ALL USERS WITH SUBSCRIPTION API ==========');
      debugPrint('URL: $uri');
      final response = await http.get(uri, headers: headers);
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');
      debugPrint('========================================================');

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          !response.body.trim().startsWith('<')) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return UserSubscriptionResponse.fromJson(decoded).users;
        } else if (decoded is List) {
          return decoded
              .whereType<Map<String, dynamic>>()
              .map((e) => UserSubscription.fromJson(e))
              .toList();
        }
      }
    } catch (e) {
      debugPrint('GET ALL USERS SUBSCRIPTION ERROR: $e');
    }
    return [];
  }

  // 2. POST — Pause Subscription (POST /api/subscription/admin/pause-subscription/:userId)
  Future<bool> pauseSubscription({
    required String userId,
    required String reason,
  }) async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.pauseSubscription(userId));
      final body = jsonEncode({'reason': reason});

      debugPrint('========== PAUSE SUBSCRIPTION API ==========');
      debugPrint('URL: $url');
      debugPrint('BODY: $body');
      final response = await http.post(url, headers: headers, body: body);
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');
      debugPrint('============================================');

      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      debugPrint('PAUSE SUBSCRIPTION ERROR: $e');
    }
    return false;
  }

  // 3. POST — Resume Subscription (POST /api/subscription/admin/resume-subscription/:userId)
  Future<bool> resumeSubscription(String userId) async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.resumeSubscription(userId));

      debugPrint('========== RESUME SUBSCRIPTION API ==========');
      debugPrint('URL: $url');
      final response = await http.post(url, headers: headers);
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');
      debugPrint('============================================');

      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      debugPrint('RESUME SUBSCRIPTION ERROR: $e');
    }
    return false;
  }

  // 4. POST — Add Extra Days (POST /api/subscription/admin/add-extra-days/:userId)
  Future<bool> addExtraDays({
    required String userId,
    required int days,
    required String reason,
  }) async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.addExtraDays(userId));
      final body = jsonEncode({'days': days, 'reason': reason});

      debugPrint('========== ADD EXTRA DAYS API ==========');
      debugPrint('URL: $url');
      debugPrint('BODY: $body');
      final response = await http.post(url, headers: headers, body: body);
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');
      debugPrint('=========================================');

      return response.statusCode >= 200 && response.statusCode < 300;
    } catch (e) {
      debugPrint('ADD EXTRA DAYS ERROR: $e');
    }
    return false;
  }

  // 5. GET — Subscription History (GET /api/subscription/by-owner/:ownerId)
  Future<SubscriptionHistory?> getSubscriptionHistory(String ownerId) async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.subscriptionByOwner(ownerId));

      debugPrint('========== GET SUBSCRIPTION HISTORY API ==========');
      debugPrint('URL: $url');
      final response = await http.get(url, headers: headers);
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');
      debugPrint('==================================================');

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          !response.body.trim().startsWith('<')) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return SubscriptionHistory.fromJson(decoded);
        }
      }
    } catch (e) {
      debugPrint('GET SUBSCRIPTION HISTORY ERROR: $e');
    }
    return null;
  }

  // 6. POST — Assign / Activate Subscription Plan (POST /api/subscription-activation/:collectionId)
  Future<bool> assignSubscriptionPlan({
    required String userId,
    required String planId,
    required String planName,
    required double amount,
    required int durationMonths,
  }) async {
    final headers = await _headers();

    // 1. Try to find an existing Payment Collection ID matching this user
    String targetCollectionId = userId;
    try {
      final colUri = Uri.parse(ApiConstants.adminPaymentCollections);
      final colRes = await http.get(colUri, headers: headers);
      if (colRes.statusCode == 200 && !colRes.body.trim().startsWith('<')) {
        final colData = jsonDecode(colRes.body);
        final List rawList = colData['payments'] ?? colData['data'] ?? (colData is List ? colData : []);
        for (final item in rawList) {
          if (item is Map) {
            final colId = item['_id']?.toString() ?? item['id']?.toString() ?? '';
            final salesId = item['salesperson']?['_id']?.toString() ?? item['salesperson']?['id']?.toString();
            final refId = item['referral']?['_id']?.toString() ?? item['referral']?['id']?.toString();
            if (colId == userId || salesId == userId || refId == userId) {
              targetCollectionId = colId;
              debugPrint('FOUND MATCHING COLLECTION ID: $targetCollectionId FOR USER: $userId');
              break;
            }
          }
        }
      }
    } catch (e) {
      debugPrint('PAYMENT COLLECTION LOOKUP ERROR: $e');
    }

    final bodyJson = jsonEncode({'planId': planId});

    // Documented Route: POST /api/subscription-activation/$targetCollectionId
    final candidateUrls = [
      ApiConstants.subscriptionActivation(targetCollectionId),
      if (targetCollectionId != userId) ApiConstants.subscriptionActivation(userId),
      '${ApiConstants.baseUrl}/subscription-activation/assign/$targetCollectionId',
      '${ApiConstants.baseUrl}/subscription',
    ];

    for (final rawUrl in candidateUrls) {
      try {
        final url = Uri.parse(rawUrl);
        final body = rawUrl.endsWith('/subscription')
            ? jsonEncode({'plan': planId, 'paymentMethod': 'manual', 'userId': userId})
            : bodyJson;

        debugPrint('========== ACTIVATE SUBSCRIPTION API ==========');
        debugPrint('URL: $url');
        debugPrint('BODY: $body');

        final response = await http.post(url, headers: headers, body: body);
        debugPrint('STATUS: ${response.statusCode}');
        debugPrint('BODY: ${response.body}');

        if ((response.statusCode == 200 || response.statusCode == 201) &&
            !response.body.trim().startsWith('<')) {
          return true;
        }
      } catch (e) {
        debugPrint('ACTIVATE SUBSCRIPTION ERROR ($rawUrl): $e');
      }
    }
    return false;
  }
}
