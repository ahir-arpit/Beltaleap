import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/admin_subscription_model.dart';
import '../utils/api_constants.dart';
import 'token_storage.dart';

class AdminSubscriptionService {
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

  // 1. GET — All Users With Subscription
  Future<List<UserSubscription>> getAllUsersWithSubscription({
    String? status,
    String? search,
    int page = 1,
    int limit = 100,
  }) async {
    try {
      final headers = await _headers();
      final Map<String, String> queryParams = {
        'page': page.toString(),
        'limit': limit.toString(),
      };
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
      final response = await ApiClient.get(uri, headers: headers);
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
      final response = await ApiClient.post(url, headers: headers, body: body);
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
      final response = await ApiClient.post(url, headers: headers);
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
      final response = await ApiClient.post(url, headers: headers, body: body);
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
      var url = Uri.parse(ApiConstants.subscriptionByOwner(ownerId));

      debugPrint('========== GET SUBSCRIPTION HISTORY API ==========');
      debugPrint('URL: $url');
      var response = await ApiClient.get(url, headers: headers);
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');
      debugPrint('==================================================');

      if (response.statusCode == 404 || response.body.trim().startsWith('<')) {
        url = Uri.parse(ApiConstants.paymentHistoryByOwner(ownerId));
        debugPrint('FALLBACK HISTORY URL: $url');
        response = await ApiClient.get(url, headers: headers);
      }

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          !response.body.trim().startsWith('<')) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return SubscriptionHistory.fromJson(decoded);
        } else if (decoded is List) {
          final List<SubscriptionHistoryItem> items = [];
          double totalRev = 0.0;
          double totalDisc = 0.0;
          for (final item in decoded) {
            if (item is Map<String, dynamic>) {
              final historyItem = SubscriptionHistoryItem.fromJson(item);
              items.add(historyItem);
              totalRev += historyItem.amount;
              totalDisc += historyItem.discount;
            }
          }
          return SubscriptionHistory(
            ownerId: ownerId,
            name: 'User',
            totalRevenue: totalRev,
            totalDiscount: totalDisc,
            totalProfit: totalRev - totalDisc,
            subscriptions: items,
          );
        }
      }
    } catch (e) {
      debugPrint('GET SUBSCRIPTION HISTORY ERROR: $e');
    }
    return null;
  }

  // 6. POST — Assign / Add Subscription Plan (POST /api/subscription/admin/add-subscription/:userId)
  Future<bool> assignSubscriptionPlan({
    required String userId,
    required String planId,
    String? planName,
    double? amount,
    int? durationMonths,
  }) async {
    final headers = await _headers();
    final bodyJson = jsonEncode({'planId': planId});

    // 1. Primary: Direct Admin Add Subscription Endpoint
    try {
      final url = Uri.parse(ApiConstants.addSubscription(userId));
      debugPrint('========== ADMIN ADD SUBSCRIPTION API ==========');
      debugPrint('URL: $url');
      debugPrint('BODY: $bodyJson');

      final response = await ApiClient.post(
        url,
        headers: headers,
        body: bodyJson,
      );
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          !response.body.trim().startsWith('<')) {
        return true;
      }
    } catch (e) {
      debugPrint('ADMIN ADD SUBSCRIPTION ERROR: $e');
    }

    // 2. Fallback: Payment Collection Lookup Activation (Legacy Support)
    String? targetCollectionId;
    try {
      final colUri = Uri.parse(ApiConstants.adminPaymentCollections);
      final colRes = await ApiClient.get(colUri, headers: headers);
      if (colRes.statusCode == 200 && !colRes.body.trim().startsWith('<')) {
        final colData = jsonDecode(colRes.body);
        final List rawList =
            colData['payments'] ??
            colData['data'] ??
            (colData is List ? colData : []);
        final match = rawList.firstWhere((item) {
          if (item is Map) {
            final colId =
                item['_id']?.toString() ?? item['id']?.toString() ?? '';
            final salesId =
                item['salesperson']?['_id']?.toString() ??
                item['salesperson']?['id']?.toString();
            final refId =
                item['referral']?['_id']?.toString() ??
                item['referral']?['id']?.toString();
            return colId == userId || salesId == userId || refId == userId;
          }
          return false;
        }, orElse: () => null);

        if (match != null && match is Map) {
          targetCollectionId =
              match['_id']?.toString() ?? match['id']?.toString();
        }
      }
    } catch (e) {
      debugPrint('PAYMENT COLLECTION LOOKUP ERROR: $e');
    }

    if (targetCollectionId != null && targetCollectionId.isNotEmpty) {
      try {
        final url = Uri.parse(
          ApiConstants.subscriptionActivation(targetCollectionId),
        );
        final response = await ApiClient.post(
          url,
          headers: headers,
          body: bodyJson,
        );
        if (response.statusCode >= 200 &&
            response.statusCode < 300 &&
            !response.body.trim().startsWith('<')) {
          return true;
        }
      } catch (e) {
        debugPrint('FALLBACK ACTIVATE SUBSCRIPTION ERROR: $e');
      }
    }

    return false;
  }
}
