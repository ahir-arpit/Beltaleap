import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../model/support_ticket_model.dart';
import '../utils/api_constants.dart';
import 'token_storage.dart';

class AdminSupportApiService {
  static const String baseUrl = 'https://beautyleap.onrender.com/api';

  final String token;

  AdminSupportApiService({
    required this.token,
  });

  Future<Map<String, String>> getHeaders() async {
    final authToken = token.isNotEmpty ? token : (await TokenStorage.getToken() ?? '');
    return {
      if (authToken.isNotEmpty) 'Authorization': 'Bearer $authToken',
      'Content-Type': 'application/json',
    };
  }

  // ==============================
  // GET ALL TICKETS
  // ==============================
  Future<List<SupportTicket>> getTickets({
    String? status,
    String? category,
    String? priority,
    String? search,
  }) async {
    final query = <String, String>{};

    if (status != null &&
        status.isNotEmpty &&
        status != 'All Status' &&
        status != 'All') {
      query['status'] = status;
    }

    if (category != null &&
        category.isNotEmpty &&
        category != 'All Categories' &&
        category != 'All') {
      query['category'] = category;
    }

    if (priority != null &&
        priority.isNotEmpty &&
        priority != 'All Priorities' &&
        priority != 'All') {
      query['priority'] = priority;
    }

    if (search != null && search.trim().isNotEmpty) {
      query['search'] = search.trim();
    }

    final uri = Uri.parse(
      '$baseUrl/admin/support/tickets',
    ).replace(
      queryParameters: query.isEmpty ? null : query,
    );

    print('========== ADMIN SUPPORT ==========');
    print('GET TICKETS URL => $uri');

    final reqHeaders = await getHeaders();
    final response = await http.get(
      uri,
      headers: reqHeaders,
    );

    print('GET TICKETS STATUS => ${response.statusCode}');
    print('GET TICKETS RESPONSE => ${response.body}');

    if (response.statusCode != 200) {
      throw Exception('Failed to load tickets: ${response.body}');
    }

    final decoded = jsonDecode(response.body);

    final List data = decoded is List
        ? decoded
        : (decoded is Map<String, dynamic>
            ? (decoded['tickets'] ?? decoded['data'] ?? [])
            : []);

    return data
        .map((e) => SupportTicket.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  // ==============================
  // UPDATE TICKET STATUS
  // ==============================
  Future<void> updateTicketStatus(
    String ticketId,
    String status,
  ) async {
    final uri = Uri.parse(
      '$baseUrl/admin/support/tickets/$ticketId/status',
    );

    final reqHeaders = await getHeaders();
    final response = await http.patch(
      uri,
      headers: reqHeaders,
      body: jsonEncode({
        'status': status,
      }),
    );

    print('UPDATE STATUS => ${response.statusCode}');
    print('UPDATE RESPONSE => ${response.body}');

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(response.body);
    }
  }

  // ==============================
  // ADD RESPONSE - ADMIN
  // ==============================
  Future<void> addResponse(
    String ticketId,
    String message,
  ) async {
    final uri = Uri.parse(
      '$baseUrl/support/tickets/$ticketId/response',
    );

    final reqHeaders = await getHeaders();
    final response = await http.post(
      uri,
      headers: reqHeaders,
      body: jsonEncode({
        'message': message,
      }),
    );

    print('ADD RESPONSE STATUS => ${response.statusCode}');
    print('ADD RESPONSE BODY => ${response.body}');

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw Exception(response.body);
    }
  }
}

class SupportApi {
  final String baseUrl;

  SupportApi({String? baseUrl})
      : baseUrl = baseUrl ?? ApiConstants.baseUrl;

  static Future<String?> _getToken() async {
    final token = await TokenStorage.getToken();
    if (token != null && token.isNotEmpty) return token;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') ?? prefs.getString('auth_token') ?? prefs.getString('admin_token');
  }

  static Future<Map<String, String>> _headers([String? token]) async {
    final authToken = (token != null && token.isNotEmpty) ? token : await _getToken();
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
    final query = <String, String>{};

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
      ApiConstants.adminSupportTickets,
      ApiConstants.supportTickets,
    ];

    for (final baseUrlStr in urls) {
      try {
        final uri = Uri.parse(baseUrlStr).replace(queryParameters: query.isEmpty ? null : query);
        print('========== ADMIN SUPPORT ==========');
        print('GET TICKETS URL => $uri');

        final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 15));
        print('GET TICKETS STATUS => ${response.statusCode}');
        print('GET TICKETS RESPONSE => ${response.body}');

        if ((response.statusCode == 200 || response.statusCode == 201) &&
            !response.body.trim().startsWith('<')) {
          final decoded = _safeJsonDecode(response.body);
          if (decoded is List) {
            return {
              "success": true,
              "message": "Support tickets fetched successfully",
              "tickets": decoded,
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

    return {
      "success": false,
      "message": "Failed to fetch tickets from server",
      "tickets": <Map<String, dynamic>>[],
      "data": <Map<String, dynamic>>[],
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
            final ticketMap = decoded['ticket'] is Map
                ? decoded['ticket']
                : (decoded['data'] is Map ? decoded['data'] : decoded);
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
    final endpoint = ApiConstants.createTicketEndpoint;

    final categoryClean = req.category.trim().toLowerCase();
    final validCategory = (categoryClean.isEmpty || categoryClean == 'account') ? 'technical' : categoryClean;
    final validPriority = req.priority.trim().toLowerCase().isEmpty ? 'medium' : req.priority.trim().toLowerCase();

    final payloadCandidates = <Map<String, dynamic>>[
      {
        'subject': req.subject,
        'description': req.description,
        'category': validCategory,
        'priority': validPriority,
      },
      {
        'subject': req.subject,
        'title': req.subject,
        'description': req.description,
        'message': req.description,
        'category': validCategory,
        'priority': validPriority,
      },
      {
        'title': req.subject,
        'message': req.description,
        'category': validCategory,
        'priority': validPriority,
      },
      {
        'subject': req.subject,
        'description': req.description,
      },
      {
        'title': req.subject,
        'message': req.description,
      },
    ];

    http.Response? lastResponse;
    String? serverErrorMessage;

    for (final payload in payloadCandidates) {
      try {
        final uri = Uri.parse(endpoint);
        final response = await http.post(
          uri,
          headers: headers,
          body: jsonEncode(payload),
        ).timeout(const Duration(seconds: 15));

        lastResponse = response;

        print('========== CREATE TICKET ==========');
        print('CREATE TICKET URL => ${response.request?.url}');
        print('PAYLOAD => $payload');
        print('CREATE TICKET STATUS => ${response.statusCode}');
        print('CREATE TICKET RESPONSE => ${response.body}');
        print('===================================');

        if ((response.statusCode == 200 || response.statusCode == 201) &&
            !response.body.trim().startsWith('<')) {
          final decoded = _safeJsonDecode(response.body);
          if (decoded is Map<String, dynamic>) {
            final ticketMap = decoded['ticket'] is Map
                ? decoded['ticket']
                : (decoded['data'] is Map ? decoded['data'] : decoded);
            return SupportTicket.fromJson(Map<String, dynamic>.from(ticketMap));
          }
        } else {
          try {
            if (!response.body.trim().startsWith('<')) {
              final data = jsonDecode(response.body);
              if (data is Map && data['message'] != null && data['message'].toString().isNotEmpty) {
                serverErrorMessage = data['message'].toString();
              }
            }
          } catch (_) {}
        }
      } catch (e) {
        debugPrint('CREATE TICKET PAYLOAD ERROR: $e');
      }
    }

    if (serverErrorMessage != null && serverErrorMessage.isNotEmpty) {
      throw Exception(serverErrorMessage);
    }

    if (lastResponse != null) {
      String message = 'Ticket API failed: ${lastResponse.statusCode}';
      try {
        if (!lastResponse.body.trim().startsWith('<')) {
          final data = jsonDecode(lastResponse.body);
          if (data is Map && data['message'] != null) {
            message = data['message'].toString();
          }
        }
      } catch (_) {}
      throw Exception(message);
    }

    throw Exception('Failed to create ticket on server');
  }

  Future<SupportTicket?> updateStatus(String id, String newStatus, {String? token}) async {
    final headers = await _headers(token);
    final cleanStatus = newStatus.trim();
    final bodyData = jsonEncode({'status': cleanStatus});

    final uri = Uri.parse(ApiConstants.adminSupportTicketStatus(id));

    try {
      final response = await http.patch(
        uri,
        headers: headers,
        body: bodyData,
      ).timeout(const Duration(seconds: 15));

      print('UPDATE STATUS => ${response.statusCode}');
      print('UPDATE RESPONSE => ${response.body}');

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          !response.body.trim().startsWith('<')) {
        final decoded = _safeJsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          final ticketMap = decoded['ticket'] is Map
              ? decoded['ticket']
              : (decoded['data'] is Map ? decoded['data'] : decoded);
          return SupportTicket.fromJson(Map<String, dynamic>.from(ticketMap));
        }
      }
    } catch (e) {
      print('UPDATE STATUS ERROR => $e');
    }
    return null;
  }

  Future<SupportTicket?> sendReply(String id, String message, {String? token}) async {
    final headers = await _headers(token);
    final uri = Uri.parse(ApiConstants.supportTicketResponse(id));

    try {
      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode({'message': message}),
      ).timeout(const Duration(seconds: 15));

      print('ADD RESPONSE STATUS => ${response.statusCode}');
      print('ADD RESPONSE BODY => ${response.body}');

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          !response.body.trim().startsWith('<')) {
        final decoded = _safeJsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          final ticketMap = decoded['ticket'] is Map
              ? decoded['ticket']
              : (decoded['data'] is Map ? decoded['data'] : decoded);
          return SupportTicket.fromJson(Map<String, dynamic>.from(ticketMap));
        }
      }
    } catch (e) {
      print('ADD RESPONSE ERROR => $e');
    }
    return null;
  }

  Future<bool> deleteTicket(String id, {String? token}) async {
    final headers = await _headers(token);
    final urls = [
      ApiConstants.adminSupportById(id),
      ApiConstants.supportTicketById(id),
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
