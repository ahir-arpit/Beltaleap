import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../model/holiday_model.dart';
import '../model/growth_tips_model.dart';
import '../utils/api_constants.dart';
import 'token_storage.dart';

class HolidayService {
  static final Map<String, List<HolidayModel>> _cache = {};

  Future<Map<String, String>> _headers() async {
    final token = await TokenStorage.getToken() ?? '';
    final prefs = await SharedPreferences.getInstance();
    final authToken = token.isNotEmpty ? token : (prefs.getString('token') ?? prefs.getString('auth_token') ?? '');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (authToken.isNotEmpty) 'Authorization': 'Bearer $authToken',
    };
  }

  Future<List<HolidayModel>> fetchMonthHolidays({required int year, required int month, String country = 'IN'}) async {
    final cacheKey = '$year-$month-$country';
    if (_cache.containsKey(cacheKey)) {
      return _cache[cacheKey]!;
    }

    try {
      final url = Uri.parse(ApiConstants.holidaysByMonth(year: year, month: month, country: country));
      debugPrint('FETCH MONTH HOLIDAYS URL => $url');
      final response = await http.get(url, headers: await _headers()).timeout(const Duration(seconds: 10));
      debugPrint('FETCH MONTH HOLIDAYS STATUS => ${response.statusCode}');

      if (response.statusCode == 200 && !response.body.trim().startsWith('<')) {
        final decoded = jsonDecode(response.body);
        final list = (decoded is Map ? decoded['holidays'] : decoded) as List? ?? [];
        final holidays = list
            .whereType<Map>()
            .map((e) => HolidayModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
        _cache[cacheKey] = holidays;
        return holidays;
      }
    } catch (e) {
      debugPrint('FETCH HOLIDAYS ERROR => $e');
    }
    return [];
  }

  static Future<List<HolidayModel>> fetchHolidays(
    int year, {
    int? month,
    String countryCode = 'IN',
  }) async {
    final service = HolidayService();
    if (month != null) {
      return service.fetchMonthHolidays(year: year, month: month, country: countryCode);
    }
    try {
      final url = Uri.parse(ApiConstants.holidaysByYear(year: year, country: countryCode));
      final response = await http.get(url, headers: await service._headers()).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200 && !response.body.trim().startsWith('<')) {
        final decoded = jsonDecode(response.body);
        final list = (decoded is Map ? decoded['holidays'] : decoded) as List? ?? [];
        return list
            .whereType<Map>()
            .map((e) => HolidayModel.fromJson(Map<String, dynamic>.from(e)))
            .toList();
      }
    } catch (e) {
      debugPrint('FETCH YEAR HOLIDAYS ERROR => $e');
    }
    return [];
  }

  Future<GrowthTipsModel?> fetchGrowthTips(HolidayModel holiday) async {
    final url = Uri.parse(ApiConstants.aiGrowthTips);
    final body = jsonEncode({
      'holidayName': holiday.name,
      'holidayDate': holiday.isoDate,
      'holidayDescription': holiday.description,
      'holidayType': holiday.type.isNotEmpty ? holiday.type.first : '',
    });

    try {
      debugPrint('FETCH AI GROWTH TIPS URL => $url');
      final response = await http.post(url, headers: await _headers(), body: body).timeout(const Duration(seconds: 15));
      debugPrint('FETCH AI GROWTH TIPS STATUS => ${response.statusCode}');
      debugPrint('FETCH AI GROWTH TIPS BODY => ${response.body}');

      if (response.statusCode == 200 && !response.body.trim().startsWith('<')) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return GrowthTipsModel.fromJson(decoded, decoded['source']?.toString() ?? '');
        }
      }

      if (!response.body.trim().startsWith('<')) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded['message'] != null) {
          throw Exception(decoded['message'].toString());
        }
      }
    } catch (e) {
      debugPrint('FETCH GROWTH TIPS ERROR => $e');
      if (e is Exception) rethrow;
      throw Exception(e.toString());
    }
    return null;
  }
}
