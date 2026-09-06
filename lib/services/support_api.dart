import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../model/support_ticket_model.dart';
import '../utils/api_constants.dart';

class SupportApi {
  final String baseUrl;

  SupportApi({String? baseUrl})
      : baseUrl = baseUrl ?? ApiConstants.baseUrl;

  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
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

  Future<Map<String, dynamic>> getTickets({
    String? token,
    String search = '',
    String status = '',
    String category = '',
    String priority = '',
    int page = 1,
    int limit = 20,
  }) async {
    final headers = await _headers(token);
    final query = <String, String>{
      'page': page.toString(),
      'limit': limit.toString(),
    };

    if (search.trim().isNotEmpty) query['search'] = search.trim();
    if (status.trim().isNotEmpty && status.toLowerCase() != 'all status' && status.toLowerCase() != 'all') {
      query['status'] = status.trim();
    }
    if (category.trim().isNotEmpty && category.toLowerCase() != 'all categories' && category.toLowerCase() != 'all') {
      query['category'] = category.trim();
    }
    if (priority.trim().isNotEmpty && priority.toLowerCase() != 'all priorities' && priority.toLowerCase() != 'all') {
      query['priority'] = priority.trim();
    }

    final urls = [
      ApiConstants.supportTickets,
      ApiConstants.adminSupport,
    ];

    for (final baseUrlStr in urls) {
      try {
        final uri = Uri.parse(baseUrlStr).replace(queryParameters: query);
        debugPrint('SUPPORT API URL: $uri');

        final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 15));
        debugPrint('SUPPORT API STATUS: ${response.statusCode}');
        debugPrint('SUPPORT API DATA: ${response.body}');

        if ((response.statusCode == 200 || response.statusCode == 201) &&
            !response.body.trim().startsWith('<')) {
          final decoded = _safeJsonDecode(response.body);
          if (decoded is List) {
            return {
              "success": true,
              "message": "Support tickets fetched successfully",
              "data": decoded,
            };
          } else if (decoded is Map<String, dynamic>) {
            return decoded;
          }
        }
      } catch (e) {
        debugPrint('SUPPORT API ERROR ($baseUrlStr): $e');
      }
    }

    // Return empty list if API fails
    return {
      "success": false,
      "message": "Failed to fetch tickets from server",
      "data": <Map<String, dynamic>>[],
      "pagination": {
        "page": 1,
        "limit": 20,
        "total": 0,
        "totalPages": 1
      }
    };
  }

  Future<SupportTicket?> getTicketById(String id, {String? token}) async {
    final headers = await _headers(token);
    final urls = [
      ApiConstants.supportTicketById(id),
      ApiConstants.adminSupportById(id),
    ];

    for (final url in urls) {
      try {
        final uri = Uri.parse(url);
        final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 15));
        if (response.statusCode == 200 && !response.body.trim().startsWith('<')) {
          final decoded = _safeJsonDecode(response.body);
          if (decoded is Map<String, dynamic>) {
            final ticketMap = decoded['data'] is Map ? decoded['data'] : (decoded['ticket'] is Map ? decoded['ticket'] : decoded);
            return SupportTicket.fromJson(Map<String, dynamic>.from(ticketMap));
          }
        }
      } catch (e) {
        debugPrint('GET TICKET DETAIL ERROR ($url): $e');
      }
    }
    return null;
  }

  Future<SupportTicket> createTicket(CreateTicketRequest req, {String? token}) async {
    final headers = await _headers(token);
    final uri = Uri.parse(ApiConstants.createTicketEndpoint);
    final response = await http.post(
      uri,
      headers: headers,
      body: jsonEncode(req.toJson()),
    ).timeout(const Duration(seconds: 15));

    if ((response.statusCode == 200 || response.statusCode == 201) &&
        !response.body.trim().startsWith('<')) {
      final decoded = _safeJsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        final ticketMap = decoded['data'] is Map ? decoded['data'] : (decoded['ticket'] is Map ? decoded['ticket'] : decoded);
        return SupportTicket.fromJson(Map<String, dynamic>.from(ticketMap));
      }
    }

    throw Exception('Failed to create ticket on server');
  }

  Future<SupportTicket?> updateStatus(String id, String newStatus, {String? token}) async {
    final headers = await _headers(token);
    final cleanStatus = newStatus.trim().toLowerCase();
    final bodyData = jsonEncode({'status': cleanStatus});

    final urls = [
      '${ApiConstants.supportTickets}/$id/status',
      ApiConstants.adminSupportStatus(id),
    ];

    for (final url in urls) {
      try {
        final uri = Uri.parse(url);
        debugPrint('UPDATE TICKET STATUS REQ: $uri | body: $bodyData');

        var response = await http.patch(
          uri,
          headers: headers,
          body: bodyData,
        ).timeout(const Duration(seconds: 15));

        if (response.statusCode != 200 && response.statusCode != 201) {
          response = await http.put(
            uri,
            headers: headers,
            body: bodyData,
          ).timeout(const Duration(seconds: 15));
        }

        if ((response.statusCode == 200 || response.statusCode == 201) &&
            !response.body.trim().startsWith('<')) {
          debugPrint('========== UPDATE TICKET STATUS API ==========');
          debugPrint(response.body);
          debugPrint('==============================================');
          final decoded = _safeJsonDecode(response.body);
          if (decoded is Map<String, dynamic>) {
            final ticketMap = decoded['ticket'] is Map
                ? decoded['ticket']
                : (decoded['data'] is Map ? decoded['data'] : decoded);
            return SupportTicket.fromJson(Map<String, dynamic>.from(ticketMap));
          }
        }
      } catch (e) {
        debugPrint('UPDATE TICKET STATUS ERROR ($url): $e');
      }
    }
    return null;
  }

  Future<SupportTicket?> sendReply(String id, String message, {String? token}) async {
    final headers = await _headers(token);
    final urls = [
      ApiConstants.supportTicketResponse(id),
      '${ApiConstants.supportTickets}/$id/responses',
    ];

    for (final url in urls) {
      try {
        final uri = Uri.parse(url);
        final response = await http.post(
          uri,
          headers: headers,
          body: jsonEncode({'message': message}),
        ).timeout(const Duration(seconds: 15));

        if ((response.statusCode == 200 || response.statusCode == 201) &&
            !response.body.trim().startsWith('<')) {
          final decoded = _safeJsonDecode(response.body);
          if (decoded is Map<String, dynamic>) {
            final ticketMap = decoded['data'] is Map ? decoded['data'] : (decoded['ticket'] is Map ? decoded['ticket'] : decoded);
            return SupportTicket.fromJson(Map<String, dynamic>.from(ticketMap));
          }
        }
      } catch (e) {
        debugPrint('SEND TICKET REPLY ERROR ($url): $e');
      }
    }
    return null;
  }

  Future<bool> deleteTicket(String id, {String? token}) async {
    final headers = await _headers(token);
    final urls = [
      ApiConstants.supportTicketById(id),
      ApiConstants.adminSupportById(id),
    ];

    for (final url in urls) {
      try {
        final uri = Uri.parse(url);
        final response = await http.delete(uri, headers: headers).timeout(const Duration(seconds: 15));
        if (response.statusCode == 200 || response.statusCode == 204) {
          return true;
        }
      } catch (e) {
        debugPrint('DELETE TICKET ERROR ($url): $e');
      }
    }
    return false;
  }
}
