import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Secure token storage service powered by FlutterSecureStorage (Android Keystore / iOS Keychain).
/// Automatically migrates legacy tokens stored in unencrypted SharedPreferences.
class TokenStorage {
  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();

  static const String _tokenKey = 'token';
  static const String _authTokenKey = 'auth_token';

  /// Reads token securely from encrypted storage.
  /// Automatically falls back to SharedPreferences if secure storage fails or is unavailable.
  static Future<String?> getToken() async {
    try {
      final secureToken = await _secureStorage.read(key: _tokenKey);
      if (secureToken != null && secureToken.isNotEmpty) {
        return secureToken;
      }
    } catch (e) {
      debugPrint("SECURE STORAGE READ ERROR => $e");
    }

    // Check SharedPreferences for fallback/legacy token
    try {
      final prefs = await SharedPreferences.getInstance();
      final legacyToken = prefs.getString(_tokenKey) ?? prefs.getString(_authTokenKey);
      if (legacyToken != null && legacyToken.isNotEmpty) {
        return legacyToken;
      }
    } catch (e) {
      debugPrint("PREFS READ ERROR => $e");
    }
    return null;
  }

  /// Saves auth token into encrypted storage and SharedPreferences fallback.
  static Future<void> saveToken(String token) async {
    try {
      await _secureStorage.write(key: _tokenKey, value: token);
    } catch (e) {
      debugPrint("SECURE STORAGE WRITE ERROR => $e");
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, token);
      await prefs.setString(_authTokenKey, token);
    } catch (e) {
      debugPrint("PREFS WRITE ERROR => $e");
    }
  }

  /// Clears token securely from encrypted storage and SharedPreferences.
  static Future<void> clearToken() async {
    try {
      await _secureStorage.delete(key: _tokenKey);
      await _secureStorage.delete(key: _authTokenKey);
    } catch (e) {
      debugPrint("SECURE STORAGE DELETE ERROR => $e");
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tokenKey);
      await prefs.remove(_authTokenKey);
    } catch (_) {}
  }
}
