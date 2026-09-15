import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:salon_app/services/api_services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:salon_app/model/client_model.dart';
import 'package:salon_app/utils/api_constants.dart';

class ClientInfoController extends ChangeNotifier {
  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  @override
  void notifyListeners() {
    if (!_disposed) {
      super.notifyListeners();
    }
  }

  // ── State ─────────────────────────────────────────────────
  ClientModel? client;
  List<Map<String, dynamic>> appointments = [];
  List<Map<String, dynamic>> invoices = [];

  bool isLoading = false;
  bool isAppointmentsLoading = false;
  bool isBillsLoading = false;
  String? error;

  // ── Dynamic Spent / Paid / Due Calculation ─────────────────
  double get totalSpent {
    if (invoices.isNotEmpty) {
      double sum = 0.0;
      for (final inv in invoices) {
        final amt = inv['total'] ?? inv['totalAmount'] ?? inv['amount'] ?? 0;
        if (amt is num) {
          sum += amt.toDouble();
        } else if (amt is String) {
          sum += double.tryParse(amt) ?? 0.0;
        }
      }
      return sum;
    }
    return client?.totalSpent ?? 0.0;
  }

  double get totalPaid {
    if (invoices.isNotEmpty) {
      double sum = 0.0;
      for (final inv in invoices) {
        final total = double.tryParse((inv['total'] ?? inv['totalAmount'] ?? inv['amount'] ?? 0).toString()) ?? 0.0;
        final rawPaid = inv['amountPaid'] ?? inv['paidAmount'] ?? inv['paid'] ?? inv['receivedAmount'];
        if (rawPaid != null) {
          sum += double.tryParse(rawPaid.toString()) ?? 0.0;
        } else {
          final status = (inv['paymentStatus'] ?? inv['status'] ?? '').toString().toLowerCase();
          if (status == 'paid') {
            sum += total;
          }
        }
      }
      return sum;
    }
    return client?.totalPaid ?? 0.0;
  }

  double get totalDue {
    if (invoices.isNotEmpty) {
      double sum = 0.0;
      for (final inv in invoices) {
        final total = double.tryParse((inv['total'] ?? inv['totalAmount'] ?? inv['amount'] ?? 0).toString()) ?? 0.0;
        final rawDue = inv['due'] ?? inv['dueAmount'] ?? inv['remainingAmount'] ?? inv['balanceDue'];
        if (rawDue != null) {
          sum += double.tryParse(rawDue.toString()) ?? 0.0;
        } else {
          final rawPaid = inv['amountPaid'] ?? inv['paidAmount'] ?? inv['paid'] ?? inv['receivedAmount'];
          double paid = 0.0;
          if (rawPaid != null) {
            paid = double.tryParse(rawPaid.toString()) ?? 0.0;
          } else {
            final status = (inv['paymentStatus'] ?? inv['status'] ?? '').toString().toLowerCase();
            if (status == 'paid') {
              paid = total;
            }
          }
          final due = total - paid;
          if (due > 0) sum += due;
        }
      }
      return sum;
    }
    return client?.totalDue ?? 0.0;
  }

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
    invoices = [];
    appointments = [];
    notifyListeners();

    try {
      final res = await http.get(
        Uri.parse(ApiConstants.clientDetail(clientId)),
        headers: await _headers(),
      );

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final Map<String, dynamic> clientData =
            (data is Map && data['client'] is Map)
            ? Map<String, dynamic>.from(data['client'])
            : Map<String, dynamic>.from(data);
        client = ClientModel.fromJson(clientData);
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
      final uri = Uri.parse(
        ApiConstants.allBookings,
      ).replace(queryParameters: {'clientId': clientId});

      final res = await http.get(uri, headers: await _headers());

      if (res.statusCode == 200) {
        final dynamic decoded = jsonDecode(res.body);
        List listData = [];
        if (decoded is List) {
          listData = decoded;
        } else if (decoded is Map<String, dynamic>) {
          final items =
              decoded['bookings'] ?? decoded['data'] ?? decoded['docs'];
          if (items is List) listData = items;
        }

        final String currentPhone = client?.phone.trim() ?? '';

        final filtered = listData.where((appt) {
          if (appt is! Map) return false;
          final cObj = appt['client'];
          final cId = appt['clientId'] ?? appt['client_id'];
          final cPhone =
              (cObj is Map
                      ? cObj['phone']
                      : appt['clientPhone'] ?? appt['phone'])
                  ?.toString()
                  .trim();

          if (cObj is String && cObj == clientId) return true;
          if (cObj is Map &&
              (cObj['_id'] == clientId || cObj['id'] == clientId))
            return true;
          if (cId is String && cId == clientId) return true;
          if (cId is Map && (cId['_id'] == clientId || cId['id'] == clientId))
            return true;

          if (currentPhone.isNotEmpty && cPhone != null && cPhone.isNotEmpty) {
            final cleanCurrent = currentPhone.replaceAll(RegExp(r'\D'), '');
            final cleanCPhone = cPhone.replaceAll(RegExp(r'\D'), '');
            if (cleanCurrent.isNotEmpty && cleanCurrent == cleanCPhone)
              return true;
          }

          return false;
        }).toList();

        appointments = List<Map<String, dynamic>>.from(filtered);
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
      List listData = [];

      // 1. Try Primary Endpoint: GET /api/invoices/client/:clientId
      try {
        listData = await ApiService.fetchInvoicesByClient(clientId);
        if (listData.isNotEmpty) {
          invoices = List<Map<String, dynamic>>.from(listData);
          isBillsLoading = false;
          notifyListeners();
          return;
        }
      } catch (_) {}

      // 2. Fallback: GET /api/invoices?clientId=...
      if (listData.isEmpty) {
        try {
          final uri = Uri.parse(
            ApiConstants.invoices,
          ).replace(queryParameters: {'clientId': clientId});

          final res = await http.get(uri, headers: await _headers());
          if (res.statusCode == 200) {
            final dynamic decoded = jsonDecode(res.body);
            if (decoded is List) {
              listData = decoded;
            } else if (decoded is Map<String, dynamic>) {
              final items =
                  decoded['invoices'] ??
                  decoded['data'] ??
                  decoded['docs'] ??
                  decoded['items'];
              if (items is List) listData = items;
            }
          }
        } catch (_) {}
      }

      // 3. Fallback: GET /api/invoices and client side filter
      if (listData.isEmpty) {
        try {
          listData = await ApiService.fetchInvoices();
        } catch (_) {}
      }

      final String currentPhone = client?.phone.trim() ?? '';

      final filtered = listData.where((inv) {
        if (inv is! Map) return false;
        final map = Map<String, dynamic>.from(inv);

        final cObj = map['client'];
        final cId = map['clientId'] ?? map['client_id'];
        final cPhone =
            (cObj is Map ? cObj['phone'] : map['clientPhone'] ?? map['phone'])
                ?.toString()
                .trim();

        // 1. Check ID match
        if (cObj is String && cObj == clientId) return true;
        if (cObj is Map && (cObj['_id'] == clientId || cObj['id'] == clientId)) {
          return true;
        }
        if (cId is String && cId == clientId) return true;
        if (cId is Map && (cId['_id'] == clientId || cId['id'] == clientId)) {
          return true;
        }

        // 2. Check Phone match
        if (currentPhone.isNotEmpty && cPhone != null && cPhone.isNotEmpty) {
          final cleanCurrent = currentPhone.replaceAll(RegExp(r'\D'), '');
          final cleanCPhone = cPhone.replaceAll(RegExp(r'\D'), '');
          if (cleanCurrent.isNotEmpty && cleanCurrent == cleanCPhone) {
            return true;
          }
        }

        return false;
      }).toList();

      invoices = List<Map<String, dynamic>>.from(filtered);
    } catch (e) {
      debugPrint("LOAD INVOICES ERROR: $e");
    }

    isBillsLoading = false;
    notifyListeners();
  }

  // ── Refresh ───────────────────────────────────────────────
  Future<void> refresh(String clientId) async {
    await loadClient(clientId);
  }
}
