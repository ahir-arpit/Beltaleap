import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class HolidayModel {
  final DateTime date;
  final String name;

  HolidayModel({required this.date, required this.name});

  factory HolidayModel.fromJson(Map<String, dynamic> json) {
    return HolidayModel(
      date: DateTime.parse(json['date']),
      name: json['localName'] ?? json['name'] ?? 'Holiday',
    );
  }
}

class HolidayService {
  static const String _baseUrl = 'https://date.nager.at/api/v3/PublicHolidays';

  // In-memory cache per year
  static final Map<int, List<HolidayModel>> _cache = {};

  // Comprehensive festival & holiday dataset (matching Indian Web Calendar)
  static final Map<String, String> _builtinHolidays = {
    // 2026
    '2026-01-01': "New Year's Day",
    '2026-01-14': 'Makar Sankranti',
    '2026-01-26': 'Republic Day',
    '2026-02-15': 'Maha Shivratri',
    '2026-03-04': 'Holi',
    '2026-03-20': 'March Equinox',
    '2026-03-21': 'Id-ul-Fitr',
    '2026-03-26': 'Ram Navami',
    '2026-03-31': 'Mahavir Jayanti',
    '2026-04-03': 'Good Friday',
    '2026-04-14': 'Ambedkar Jayanti',
    '2026-05-01': 'Buddha Purnima',
    '2026-05-27': 'Bakrid / Eid al-Adha',
    '2026-06-26': 'Muharram',
    '2026-08-15': 'Independence Day',
    '2026-08-26': 'Milad-un-Nabi',
    '2026-08-28': 'Raksha Bandhan',
    '2026-09-04': 'Janmashtami',
    '2026-09-04_extra': 'Janmashtami (Smartha)',
    '2026-09-14': 'Ganesh Chaturthi',
    '2026-09-23': 'September Equinox',
    '2026-10-02': 'Gandhi Jayanti',
    '2026-10-20': 'Dussehra',
    '2026-11-08': 'Diwali',
    '2026-11-24': 'Guru Nanak Jayanti',
    '2026-12-25': 'Christmas',

    // 2025
    '2025-01-01': "New Year's Day",
    '2025-01-14': 'Makar Sankranti',
    '2025-01-26': 'Republic Day',
    '2025-02-26': 'Maha Shivratri',
    '2025-03-14': 'Holi',
    '2025-03-31': 'Id-ul-Fitr',
    '2025-04-18': 'Good Friday',
    '2025-08-15': 'Independence Day',
    '2025-08-16': 'Janmashtami',
    '2025-08-27': 'Ganesh Chaturthi',
    '2025-10-02': 'Gandhi Jayanti / Dussehra',
    '2025-10-20': 'Diwali',
    '2025-12-25': 'Christmas',
  };

  static Future<List<HolidayModel>> fetchHolidays(
    int year, {
    String countryCode = 'IN',
  }) async {
    if (_cache.containsKey(year)) {
      return _cache[year]!;
    }

    final List<HolidayModel> list = [];

    // 1. Load built-in holidays for year
    _builtinHolidays.forEach((key, name) {
      final cleanKey = key.split('_')[0]; // handle _extra keys
      if (cleanKey.startsWith('$year-')) {
        try {
          final dt = DateTime.parse(cleanKey);
          list.add(HolidayModel(date: dt, name: name));
        } catch (_) {}
      }
    });

    // 2. Try fetching from public API for any missing holidays
    try {
      final url = Uri.parse('$_baseUrl/$year/$countryCode');
      final response = await http.get(url).timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        for (var item in data) {
          if (item is Map<String, dynamic> && item['date'] != null) {
            final apiDt = DateTime.parse(item['date']);
            final apiName = item['localName'] ?? item['name'] ?? 'Holiday';
            if (!list.any((existing) => existing.date.year == apiDt.year && existing.date.month == apiDt.month && existing.date.day == apiDt.day && existing.name == apiName)) {
              list.add(HolidayModel(date: apiDt, name: apiName));
            }
          }
        }
      }
    } catch (e) {
      debugPrint('API HOLIDAY FETCH NOTE => $e');
    }

    list.sort((a, b) => a.date.compareTo(b.date));
    _cache[year] = list;
    return list;
  }
}
