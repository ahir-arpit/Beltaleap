import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:salon_app/model/client_model.dart';
import 'package:salon_app/utils/api_constants.dart';

class ClientInfoController extends ChangeNotifier {
  // ── State ─────────────────────────────────────────────────
  ClientModel? client;
  List<Map<String, dynamic>> appointments = [];
  List<Map<String, dynamic>> invoices = [];

  bool isLoading = false;
  bool isAppointmentsLoading = false;
  bool isBillsLoading = false;
  String? error;

  // ── Token helper ──────────────────────────────────────────
  static Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // ── Load client detail ────────────────────────────────────
  Future<void> loadClient(String clientId) async {
    isLoading = true;
    error = null;
    notifyListeners();

    try {
      final res = await http.get(
        Uri.parse(ApiConstants.clientDetail(clientId)),
        headers: await _headers(),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        client = ClientModel.fromJson(data);
      } else {
        error = 'Client load failed (${res.statusCode})';
      }
    } catch (e) {
      error = 'Network error: $e';
    }

    isLoading = false;
    notifyListeners();

    if (client != null) {
      loadAppointments(clientId);
      loadInvoices(clientId);
    }
  }

  // ── Load appointments ─────────────────────────────────────
  Future<void> loadAppointments(String clientId) async {
    isAppointmentsLoading = true;
    notifyListeners();

    try {
      final uri = Uri.parse(ApiConstants.allBookings)
          .replace(queryParameters: {'clientId': clientId});

      final res = await http.get(uri, headers: await _headers());

      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        appointments = List<Map<String, dynamic>>.from(data);
      }
    } catch (_) {}

    isAppointmentsLoading = false;
    notifyListeners();
  }

  // ── Load invoices / bills ─────────────────────────────────
  Future<void> loadInvoices(String clientId) async {
    isBillsLoading = true;
    notifyListeners();

    try {
      final uri = Uri.parse(ApiConstants.invoices)
          .replace(queryParameters: {'clientId': clientId});

      final res = await http.get(uri, headers: await _headers());

      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        invoices = List<Map<String, dynamic>>.from(data);
      }
    } catch (_) {}

    isBillsLoading = false;
    notifyListeners();
  }

  // ── Refresh ───────────────────────────────────────────────
  Future<void> refresh(String clientId) async {
    await loadClient(clientId);
  }
}