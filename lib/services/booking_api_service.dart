import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'package:salon_app/model/booking_model.dart';
import '../utils/api_constants.dart';

class BookingApiService {
  // ================= TOKEN =================

  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // ================= HEADERS =================

  static Future<Map<String, String>> _headers() async {
    final token = await _getToken();

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty)
        'Authorization': 'Bearer $token',
    };
  }

  // ================= FETCH BOOKINGS =================

  static Future<List<BookingModel>> fetchBookings() async {
    try {
      final url = Uri.parse(ApiConstants.bookingUrl);

      debugPrint("BOOKING URL => $url");

      final response = await http.get(
        url,
        headers: await _headers(),
      );

      debugPrint("FETCH STATUS => ${response.statusCode}");
      debugPrint("FETCH BODY => ${response.body}");

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);

        List<dynamic> bookingsJson = [];

        // CASE 1 => API returns direct list
        if (decoded is List) {
          bookingsJson = decoded;
        }

        // CASE 2 => API returns map with bookings
        else if (decoded is Map<String, dynamic>) {
          if (decoded['bookings'] is List) {
            bookingsJson = decoded['bookings'];
          } else if (decoded['data'] is List) {
            bookingsJson = decoded['data'];
          }
        }

        debugPrint("TOTAL BOOKINGS => ${bookingsJson.length}");

        return bookingsJson
            .map((e) => BookingModel.fromJson(e))
            .toList();
      } else {
        throw Exception(_parseError(response));
      }
    } catch (e, stack) {
      debugPrint("FETCH BOOKING ERROR => $e");
      debugPrintStack(stackTrace: stack);

      throw Exception("Failed to fetch bookings: $e");
    }
  }

  // ================= DELETE BOOKING =================

  static Future<void> deleteBooking(String id) async {
    try {
      final url = Uri.parse('${ApiConstants.bookingUrl}/$id');

      debugPrint("DELETE URL => $url");

      final response = await http.delete(
        url,
        headers: await _headers(),
      );

      debugPrint("DELETE STATUS => ${response.statusCode}");
      debugPrint("DELETE BODY => ${response.body}");

      if (response.statusCode != 200 &&
          response.statusCode != 204) {
        throw Exception(_parseError(response));
      }
    } catch (e, stack) {
      debugPrint("DELETE BOOKING ERROR => $e");
      debugPrintStack(stackTrace: stack);

      throw Exception("Failed to delete booking: $e");
    }
  }

  // ================= UPDATE BOOKING STATUS =================

  static Future<BookingModel> updateBookingStatus(
    String id,
    String status,
  ) async {
    try {
      final url = Uri.parse('${ApiConstants.bookingUrl}/$id');

      final body = jsonEncode({
        'status': status,
      });

      debugPrint("UPDATE URL => $url");
      debugPrint("UPDATE BODY => $body");

      final response = await http.put(
        url,
        headers: await _headers(),
        body: body,
      );

      debugPrint("UPDATE STATUS => ${response.statusCode}");
      debugPrint("UPDATE RESPONSE => ${response.body}");

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);

        Map<String, dynamic> bookingJson = {};

        if (decoded is Map<String, dynamic>) {
          bookingJson =
              decoded['booking'] ??
              decoded['data'] ??
              decoded;
        }

        return BookingModel.fromJson(bookingJson);
      } else {
        throw Exception(_parseError(response));
      }
    } catch (e, stack) {
      debugPrint("UPDATE BOOKING ERROR => $e");
      debugPrintStack(stackTrace: stack);

      throw Exception(
        "Failed to update booking status: $e",
      );
    }
  }

  // ================= CREATE BOOKING =================

  static Future<BookingModel> createBooking(
    Map<String, dynamic> bookingData,
  ) async {
    try {
      final url = Uri.parse(ApiConstants.bookingUrl);

      debugPrint("CREATE URL => $url");
      debugPrint("CREATE BODY => ${jsonEncode(bookingData)}");

      final response = await http.post(
        url,
        headers: await _headers(),
        body: jsonEncode(bookingData),
      );

      debugPrint("CREATE STATUS => ${response.statusCode}");
      debugPrint("CREATE RESPONSE => ${response.body}");

      if (response.statusCode == 200 ||
          response.statusCode == 201) {
        final dynamic decoded = jsonDecode(response.body);

        Map<String, dynamic> bookingJson = {};

        // API may return:
        // { booking : {} }
        // OR direct object

        if (decoded is Map<String, dynamic>) {
          bookingJson =
              decoded['booking'] ??
              decoded['data'] ??
              decoded;
        }

        return BookingModel.fromJson(bookingJson);
      } else {
        throw Exception(_parseError(response));
      }
    } catch (e, stack) {
      debugPrint("CREATE BOOKING ERROR => $e");
      debugPrintStack(stackTrace: stack);

      throw Exception(
        "Failed to create booking: $e",
      );
    }
  }

  // ================= ERROR PARSER =================

  static String _parseError(http.Response response) {
    try {
      final body = jsonDecode(response.body);

      return body['message']?.toString() ??
          body['error']?.toString() ??
          'Server Error ${response.statusCode}';
    } catch (e) {
      return 'Server Error ${response.statusCode}';
    }
  }
}