import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_client.dart';
import '../utils/api_constants.dart';

class LanguageController extends ChangeNotifier {
  String _language = 'english';
  static const String _prefsKey = 'app_language';

  String get language => _language;
  bool get isMarathi => _language == 'marathi';

  Future<void> loadSavedLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    _language = prefs.getString(_prefsKey) ?? 'english';
    notifyListeners();
  }

  // Login response se sync karo (user.language)
  void syncFromUser(String userLanguage) {
    if (userLanguage.isNotEmpty) {
      final normalized = userLanguage.toLowerCase().trim();
      _language = (normalized == 'marathi') ? 'marathi' : 'english';
      _saveLocally();
      notifyListeners();
    }
  }

  Future<void> updateLanguage(String newLanguage) async {
    final previous = _language;
    final normalized = newLanguage.toLowerCase().trim();
    _language = (normalized == 'marathi') ? 'marathi' : 'english';
    notifyListeners(); // Optimistic UI update
    await _saveLocally();

    try {
      final headers = await _headers();
      final response = await ApiClient.put(
        Uri.parse(ApiConstants.updateLanguage),
        headers: headers,
        body: jsonEncode({'language': _language}),
      );
      if (response.statusCode != 200) {
        _language = previous; // Fail ho to rollback
        notifyListeners();
      }
    } catch (e) {
      _language = previous;
      notifyListeners();
    }
  }

  Future<void> _saveLocally() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsKey, _language);
  }

  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // Web ke "Method 3: Helper Function" ka exact equivalent
  String getText(String english, String marathi) {
    return isMarathi ? marathi : english;
  }
}
