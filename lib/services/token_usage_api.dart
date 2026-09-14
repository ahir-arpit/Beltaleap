import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../model/token_usage_model.dart';
import '../utils/api_constants.dart';
import 'token_storage.dart';

import 'package:intl/intl.dart';

class TokenLogsApiService {
  static const String baseUrl = 'https://beautyleap.onrender.com';

  Future<Map<String, dynamic>> getCurrentMonthStats(String token) async {
    final response = await http.get(
      Uri.parse('$baseUrl/api/ai/current-month-stats'),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    debugPrint('TOKEN STATS STATUS => ${response.statusCode}');
    debugPrint('TOKEN STATS BODY => ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('Failed to load current month stats');
    }

    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> getTokenLogs({
    required String token,
    String? startDate,
    String? endDate,
    String? ownerId,
    String? endpoint,
  }) async {
    final query = <String, String>{};

    if (startDate != null && startDate.isNotEmpty) {
      query['startDate'] = startDate;
    }

    if (endDate != null && endDate.isNotEmpty) {
      query['endDate'] = endDate;
    }

    if (ownerId != null && ownerId.isNotEmpty) {
      query['ownerId'] = ownerId;
    }

    if (endpoint != null &&
        endpoint.isNotEmpty &&
        endpoint != 'All Endpoints') {
      query['endpoint'] = endpoint;
    }

    final uri = Uri.parse(
      '$baseUrl/api/ai/token-logs',
    ).replace(
      queryParameters: query.isEmpty ? null : query,
    );

    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    debugPrint('TOKEN LOG STATUS => ${response.statusCode}');
    debugPrint('TOKEN LOG URL => $uri');
    debugPrint('TOKEN LOG BODY => ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('Failed to load token logs');
    }

    return jsonDecode(response.body);
  }

  Future<Map<String, dynamic>> getUserTokenLogs({
    required String userId,
    required String token,
    String? startDate,
    String? endDate,
    String? endpoint,
    int page = 1,
    int limit = 50,
  }) async {
    final query = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };

    if (startDate != null && startDate.isNotEmpty) {
      query['startDate'] = startDate;
    }

    if (endDate != null && endDate.isNotEmpty) {
      query['endDate'] = endDate;
    }

    if (endpoint != null &&
        endpoint.isNotEmpty &&
        endpoint != 'All Endpoints') {
      query['endpoint'] = endpoint;
    }

    final uri = Uri.parse(
      '$baseUrl/api/ai/user-token-logs/$userId',
    ).replace(
      queryParameters: query,
    );

    final response = await http.get(
      uri,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
    );

    debugPrint('USER TOKEN LOG STATUS => ${response.statusCode}');
    debugPrint('USER TOKEN LOG URL => $uri');

    if (response.statusCode != 200) {
      throw Exception('Failed to load user token logs');
    }

    return jsonDecode(response.body);
  }
}

class TokenUsageApi {
  final String baseUrl;
  final TokenLogsApiService _logsApiService;

  TokenUsageApi({String? baseUrl, TokenLogsApiService? logsApiService})
      : baseUrl = baseUrl ?? ApiConstants.baseUrl,
        _logsApiService = logsApiService ?? TokenLogsApiService();

  static Future<String?> _getToken() async {
    final t = await TokenStorage.getToken();
    if (t != null && t.isNotEmpty) return t;
    return null;
  }

  static Future<Map<String, String>> _headers([String? token]) async {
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

  Future<TokenUsageResponse> getTokenUsage({
    DateTime? startDate,
    DateTime? endDate,
    String? endpoint,
    String? ownerId,
    int page = 1,
    int limit = 50,
    String? token,
  }) async {
    final authToken = token ?? await _getToken() ?? '';
    final startStr = startDate != null ? DateFormat('yyyy-MM-dd').format(startDate) : null;
    final endStr = endDate != null ? DateFormat('yyyy-MM-dd').format(endDate) : null;

    Map<String, dynamic>? statsData;
    Map<String, dynamic>? logsData;

    if (authToken.isNotEmpty) {
      try {
        statsData = await _logsApiService.getCurrentMonthStats(authToken);
      } catch (e) {
        debugPrint('getCurrentMonthStats Error: $e');
      }

      try {
        logsData = await _logsApiService.getTokenLogs(
          token: authToken,
          startDate: startStr,
          endDate: endStr,
          ownerId: ownerId,
          endpoint: endpoint,
        );
      } catch (e) {
        debugPrint('getTokenLogs Error: $e');
      }
    }

    if (statsData != null || logsData != null) {
      final combinedMap = <String, dynamic>{
        'totals': logsData?['totals'] ?? statsData?['totals'],
        'dailyData': (logsData?['dailyData'] is List && (logsData?['dailyData'] as List).isNotEmpty)
            ? logsData!['dailyData']
            : (statsData?['dailyData'] ?? []),
        'byEndpoint': (logsData?['byEndpoint'] is List && (logsData?['byEndpoint'] as List).isNotEmpty)
            ? logsData!['byEndpoint']
            : (statsData?['byEndpoint'] ?? []),
        'byOwner': (logsData?['byOwner'] is List && (logsData?['byOwner'] as List).isNotEmpty)
            ? logsData!['byOwner']
            : (statsData?['byOwner'] ?? []),
        'logs': logsData?['logs'] ?? [],
      };

      final parsed = TokenUsageData.fromJson(combinedMap);
      return TokenUsageResponse(
        success: true,
        message: 'Token usage loaded',
        data: parsed,
      );
    }

    return TokenUsageResponse(
      success: false,
      message: 'Failed to load token analytics',
      data: TokenUsageData.empty(),
    );
  }

  Future<TokenUsageResponse> getUserTokenUsage({
    required String userId,
    DateTime? startDate,
    DateTime? endDate,
    String? endpoint,
    String? token,
  }) async {
    final authToken = token ?? await _getToken() ?? '';
    final startStr = startDate?.toIso8601String().split('T').first;
    final endStr = endDate?.toIso8601String().split('T').first;

    if (authToken.isNotEmpty) {
      try {
        final logsData = await _logsApiService.getUserTokenLogs(
          userId: userId,
          token: authToken,
          startDate: startStr,
          endDate: endStr,
          endpoint: endpoint,
        );

        final parsed = TokenUsageData.fromJson(logsData);
        return TokenUsageResponse(
          success: true,
          message: 'User token usage loaded',
          data: parsed,
        );
      } catch (e) {
        debugPrint('getUserTokenLogs Error: $e');
      }
    }

    return TokenUsageResponse(
      success: false,
      message: 'Failed to load user token analytics',
      data: TokenUsageData.empty(),
    );
  }

  Future<List<String>> getEndpoints({String? token}) async {
    final headers = await _headers(token);
    try {
      final uri = Uri.parse(ApiConstants.tokenEndpoints);
      final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200 && !response.body.trim().startsWith('<')) {
        final decoded = _safeJsonDecode(response.body);
        if (decoded is Map && decoded['data'] is List) {
          return (decoded['data'] as List).map((e) => e.toString()).toList();
        } else if (decoded is List) {
          return decoded.map((e) => e.toString()).toList();
        }
      }
    } catch (e) {
      debugPrint('GET ENDPOINTS ERROR: $e');
    }
    return [];
  }

  Future<Map<String, dynamic>?> getOwnerTokenUsage(String ownerId, {String? token}) async {
    final headers = await _headers(token);
    try {
      final uri = Uri.parse(ApiConstants.tokenOwnerUsage(ownerId));
      final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200 && !response.body.trim().startsWith('<')) {
        final decoded = _safeJsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return decoded['data'] is Map ? Map<String, dynamic>.from(decoded['data']) : decoded;
        }
      }
    } catch (e) {
      debugPrint('GET OWNER TOKEN USAGE ERROR: $e');
    }
    return null;
  }
}
