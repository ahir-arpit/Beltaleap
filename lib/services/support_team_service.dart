import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../model/support_team_model.dart';
import '../utils/api_constants.dart';

import 'token_storage.dart';

class SupportTeamService {
  static Future<String?> _getToken() async {
    final token = await TokenStorage.getToken();
    if (token != null && token.isNotEmpty) return token;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') ?? prefs.getString('auth_token') ?? prefs.getString('admin_token');
  }

  /// GET /api/support-team/stats
  Future<SupportTeamStats> getSupportTeamStats({String? token}) async {
    try {
      final authToken = token ?? await _getToken();
      final uri = Uri.parse(ApiConstants.supportTeamStats);

      debugPrint('GET SUPPORT TEAM STATS URL: $uri');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (authToken != null && authToken.isNotEmpty)
            'Authorization': 'Bearer $authToken',
        },
      ).timeout(const Duration(seconds: 15));

      debugPrint('SUPPORT STATS STATUS: ${response.statusCode}');
      debugPrint('SUPPORT STATS RESPONSE: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (data is Map<String, dynamic>) {
          return SupportTeamStats.fromJson(data);
        } else if (data is Map) {
          return SupportTeamStats.fromJson(Map<String, dynamic>.from(data));
        } else {
          throw const FormatException('Invalid support stats response');
        }
      } else {
        final errorMessage = data is Map && data['message'] != null
            ? data['message'].toString()
            : 'Failed to fetch support stats (Status: ${response.statusCode})';
        throw Exception(errorMessage);
      }
    } catch (e) {
      debugPrint('Error getting support team stats: $e');
      rethrow;
    }
  }

  /// GET /api/support-team/tickets
  Future<List<SupportTicket>> getSupportTickets({
    String? status,
    String? token,
  }) async {
    try {
      final authToken = token ?? await _getToken();
      final uri = Uri.parse(ApiConstants.supportTeamTickets(status: status));

      debugPrint('GET SUPPORT TICKETS URL: $uri');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (authToken != null && authToken.isNotEmpty)
            'Authorization': 'Bearer $authToken',
        },
      ).timeout(const Duration(seconds: 15));

      debugPrint('TICKETS STATUS: ${response.statusCode}');
      debugPrint('TICKETS RESPONSE: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        List<dynamic> list = [];
        if (data is List) {
          list = data;
        } else if (data is Map) {
          if (data['tickets'] is List) {
            list = data['tickets'];
          } else if (data['data'] is List) {
            list = data['data'];
          }
        }

        return list
            .map((item) => SupportTicket.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ))
            .toList();
      } else {
        final errorMessage = data is Map && data['message'] != null
            ? data['message'].toString()
            : 'Failed to fetch tickets (Status: ${response.statusCode})';
        throw Exception(errorMessage);
      }
    } catch (e) {
      debugPrint('Error getting support tickets: $e');
      rethrow;
    }
  }

  /// Lock or start ticket
  Future<void> lockTicket(String ticketId, {String? token}) async {
    try {
      final authToken = token ?? await _getToken();
      final uri = Uri.parse(ApiConstants.supportTeamLockTicket(ticketId));

      debugPrint('LOCK TICKET URL: $uri');

      final response = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (authToken != null && authToken.isNotEmpty)
            'Authorization': 'Bearer $authToken',
        },
      ).timeout(const Duration(seconds: 15));

      debugPrint('LOCK TICKET STATUS: ${response.statusCode}');
      debugPrint('LOCK TICKET RESPONSE: ${response.body}');

      if (response.statusCode != 200 && response.statusCode != 201) {
        final data = jsonDecode(response.body);
        final errorMessage = data is Map && data['message'] != null
            ? data['message'].toString()
            : 'Failed to lock ticket (Status: ${response.statusCode})';
        throw Exception(errorMessage);
      }
    } catch (e) {
      debugPrint('Error locking ticket: $e');
      rethrow;
    }
  }

  /// Unlock ticket
  Future<void> unlockTicket(String ticketId, {String? token}) async {
    try {
      final authToken = token ?? await _getToken();
      final urls = [
        '${ApiConstants.supportTeamTickets()}/$ticketId/unlock',
        '${ApiConstants.supportTickets}/$ticketId/unlock',
      ];

      for (final url in urls) {
        try {
          final response = await http.post(
            Uri.parse(url),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              if (authToken != null && authToken.isNotEmpty)
                'Authorization': 'Bearer $authToken',
            },
          ).timeout(const Duration(seconds: 15));

          if (response.statusCode == 200 || response.statusCode == 201) {
            return;
          }
        } catch (_) {}
      }
    } catch (e) {
      debugPrint('Error unlocking ticket: $e');
      rethrow;
    }
  }

  /// Update ticket status
  Future<void> updateTicketStatus(
    String ticketId,
    String status, {
    String? token,
  }) async {
    try {
      final authToken = token ?? await _getToken();
      final cleanStatus = status.trim().toLowerCase().replaceAll(' ', '_');
      final bodyData = jsonEncode({'status': cleanStatus});

      final urls = [
        '${ApiConstants.supportTeamTickets()}/$ticketId/status',
        '${ApiConstants.supportTickets}/$ticketId/status',
        ApiConstants.adminSupportStatus(ticketId),
      ];

      for (final url in urls) {
        try {
          final uri = Uri.parse(url);
          var response = await http.patch(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              if (authToken != null && authToken.isNotEmpty)
                'Authorization': 'Bearer $authToken',
            },
            body: bodyData,
          ).timeout(const Duration(seconds: 15));

          if (response.statusCode != 200 && response.statusCode != 201) {
            response = await http.put(
              uri,
              headers: {
                'Content-Type': 'application/json',
                'Accept': 'application/json',
                if (authToken != null && authToken.isNotEmpty)
                  'Authorization': 'Bearer $authToken',
              },
              body: bodyData,
            ).timeout(const Duration(seconds: 15));
          }

          if (response.statusCode == 200 || response.statusCode == 201) {
            return;
          }
        } catch (_) {}
      }
    } catch (e) {
      debugPrint('Error updating ticket status: $e');
      rethrow;
    }
  }

  /// GET ticket details with responses
  Future<SupportTicket> getTicketDetail(
    String ticketId, {
    String? token,
  }) async {
    try {
      final authToken = token ?? await _getToken();
      final urls = [
        '${ApiConstants.supportTeamTickets()}/$ticketId',
        ApiConstants.supportTicketById(ticketId),
      ];

      for (final url in urls) {
        try {
          final uri = Uri.parse(url);
          final response = await http.get(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              if (authToken != null && authToken.isNotEmpty)
                'Authorization': 'Bearer $authToken',
            },
          ).timeout(const Duration(seconds: 15));

          if ((response.statusCode == 200 || response.statusCode == 201) &&
              !response.body.trim().startsWith('<')) {
            final data = jsonDecode(response.body);
            final ticketMap = data is Map
                ? (data['ticket'] is Map
                    ? data['ticket']
                    : (data['data'] is Map ? data['data'] : data))
                : null;
            if (ticketMap != null && ticketMap is Map) {
              return SupportTicket.fromJson(
                Map<String, dynamic>.from(ticketMap),
              );
            }
          }
        } catch (e) {
          debugPrint('Error fetching ticket detail ($url): $e');
        }
      }
      throw Exception('Failed to fetch ticket details');
    } catch (e) {
      debugPrint('Error in getTicketDetail: $e');
      rethrow;
    }
  }

  /// Send ticket response
  Future<void> sendTicketResponse(
    String ticketId,
    String message, {
    String? token,
  }) async {
    try {
      final authToken = token ?? await _getToken();
      final bodyData = jsonEncode({'message': message});

      final urls = [
        ApiConstants.supportTicketResponse(ticketId),
        '${ApiConstants.supportTeamTickets()}/$ticketId/response',
        '${ApiConstants.supportTickets}/$ticketId/responses',
      ];

      for (final url in urls) {
        try {
          final response = await http.post(
            Uri.parse(url),
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              if (authToken != null && authToken.isNotEmpty)
                'Authorization': 'Bearer $authToken',
            },
            body: bodyData,
          ).timeout(const Duration(seconds: 15));

          if (response.statusCode == 200 || response.statusCode == 201) {
            return;
          }
        } catch (_) {}
      }
    } catch (e) {
      debugPrint('Error sending ticket response: $e');
      rethrow;
    }
  }
}
