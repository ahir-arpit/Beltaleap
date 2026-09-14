import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../model/booking_request_model.dart';
import '../utils/api_constants.dart';

import 'token_storage.dart';

class BookingRequestService {
  final String baseUrl;
  final String token;

  BookingRequestService({
    String? baseUrl,
    String? token,
  })  : baseUrl = baseUrl ?? ApiConstants.baseUrl,
        token = token ?? '';

  Future<String> _getEffectiveToken() async {
    if (token.isNotEmpty) return token;
    final t = await TokenStorage.getToken();
    if (t != null && t.isNotEmpty) return t;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') ?? prefs.getString('auth_token') ?? prefs.getString('admin_token') ?? '';
  }

  Future<List<BookingRequest>> getBookingRequests() async {
    final activeToken = await _getEffectiveToken();
    final url = Uri.parse('$baseUrl/booking-requests');
    debugPrint("GET BOOKING REQUESTS URL => $url");

    final response = await http.get(
      url,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (activeToken.isNotEmpty) 'Authorization': 'Bearer $activeToken',
      },
    );

    debugPrint("GET BOOKING REQUESTS STATUS => ${response.statusCode}");
    debugPrint("GET BOOKING REQUESTS BODY => ${response.body}");

    if (response.statusCode == 200) {
      final dynamic decoded = jsonDecode(response.body);
      List<dynamic> data = [];
      if (decoded is List) {
        data = decoded;
      } else if (decoded is Map<String, dynamic>) {
        final listData = decoded['requests'] ??
            decoded['data'] ??
            decoded['bookingRequests'] ??
            decoded['pendingRequests'];
        if (listData is List) data = listData;
      }
      return data
          .whereType<Map<String, dynamic>>()
          .map((e) => BookingRequest.fromJson(e))
          .toList();
    }
    throw Exception('Failed to load booking requests (${response.statusCode})');
  }

  // Sirf pending requests filter karne ke liye (jo modal mein dikhte hain)
  Future<List<BookingRequest>> getPendingRequests() async {
    try {
      final all = await getBookingRequests();
      return all.where((r) => r.status.trim().toLowerCase() == 'pending').toList();
    } catch (e) {
      debugPrint("GET PENDING REQUESTS ERROR => $e");
      return [];
    }
  }

  Future<void> acceptRequest(String id) async {
    final activeToken = await _getEffectiveToken();
    final url = Uri.parse('$baseUrl/booking-requests/$id/accept');
    debugPrint("ACCEPT REQUEST URL => $url");

    final response = await http.put(
      url,
      headers: {
        'Authorization': 'Bearer $activeToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({}),
    );

    debugPrint("ACCEPT REQUEST STATUS => ${response.statusCode}");
    debugPrint("ACCEPT REQUEST BODY => ${response.body}");

    if (response.statusCode != 200) {
      throw Exception(
          'Failed to accept booking request (${response.statusCode})');
    }
  }

  Future<void> rejectRequest(String id) async {
    final activeToken = await _getEffectiveToken();
    final url = Uri.parse('$baseUrl/booking-requests/$id/reject');
    debugPrint("REJECT REQUEST URL => $url");

    final response = await http.put(
      url,
      headers: {
        'Authorization': 'Bearer $activeToken',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({}),
    );

    debugPrint("REJECT REQUEST STATUS => ${response.statusCode}");
    debugPrint("REJECT REQUEST BODY => ${response.body}");

    if (response.statusCode != 200) {
      throw Exception(
          'Failed to reject booking request (${response.statusCode})');
    }
  }
}
