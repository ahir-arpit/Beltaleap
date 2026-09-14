import 'dart:async';
import 'dart:io';
import 'package:http/http.dart' as http;

/// Shared HTTP wrapper with built-in timeout + automatic retry.
/// All admin services use this wrapper instead of raw http.get/post/put/patch/delete.
class ApiClient {
  static const Duration _timeout = Duration(seconds: 15);
  static const int _maxRetries = 1; // 1 retry = total 2 attempts

  static Future<http.Response> get(
    Uri url, {
    Map<String, String>? headers,
  }) =>
      _withRetry(() => http.get(url, headers: headers).timeout(_timeout));

  static Future<http.Response> post(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
  }) =>
      _withRetry(
        () => http.post(url, headers: headers, body: body).timeout(_timeout),
      );

  static Future<http.Response> put(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
  }) =>
      _withRetry(
        () => http.put(url, headers: headers, body: body).timeout(_timeout),
      );

  static Future<http.Response> patch(
    Uri url, {
    Map<String, String>? headers,
    Object? body,
  }) =>
      _withRetry(
        () => http.patch(url, headers: headers, body: body).timeout(_timeout),
      );

  static Future<http.Response> delete(
    Uri url, {
    Map<String, String>? headers,
  }) =>
      _withRetry(() => http.delete(url, headers: headers).timeout(_timeout));

  /// Handles timeout or network errors (SocketException) by retrying up to _maxRetries times.
  /// If all retries fail, throws a clean user-friendly Exception.
  static Future<http.Response> _withRetry(
    Future<http.Response> Function() request,
  ) async {
    int attempt = 0;
    while (true) {
      attempt++;
      try {
        return await request();
      } on TimeoutException {
        if (attempt > _maxRetries) {
          throw Exception(
            'Server is taking too long to respond. Please check your connection and try again.',
          );
        }
      } on SocketException {
        if (attempt > _maxRetries) {
          throw Exception(
            'No internet connection. Please check your network and try again.',
          );
        }
      }
      await Future.delayed(const Duration(seconds: 1));
    }
  }
}
