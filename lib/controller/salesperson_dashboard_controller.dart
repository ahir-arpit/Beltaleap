import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../model/salesperson_dashboard_model.dart';
import '../utils/api_constants.dart';

class SalespersonDashboardController extends ChangeNotifier {
  SalespersonDashboard? _dashboardData;
  bool _isLoading = false;
  String? _error;

  SalespersonDashboard? get dashboardData => _dashboardData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchDashboard() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final url = Uri.parse(ApiConstants.companyAgentDashboard);
      debugPrint('FETCH SALESPERSON DASHBOARD URL: $url');

      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (token != null && token.isNotEmpty)
            'Authorization': 'Bearer $token',
        },
      ).timeout(const Duration(seconds: 15));

      debugPrint('FETCH SALESPERSON DASHBOARD STATUS: ${response.statusCode}');
      debugPrint('FETCH SALESPERSON DASHBOARD BODY: ${response.body}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          _dashboardData = SalespersonDashboard.fromJson(decoded);
        } else if (decoded is Map) {
          _dashboardData = SalespersonDashboard.fromJson(
            Map<String, dynamic>.from(decoded),
          );
        } else {
          _error = 'Invalid dashboard response format';
        }
      } else {
        final decoded = jsonDecode(response.body);
        _error = decoded is Map && decoded['message'] != null
            ? decoded['message'].toString()
            : 'Failed to load dashboard (Status: ${response.statusCode})';
      }
    } catch (e) {
      debugPrint('Error fetching salesperson dashboard: $e');
      _error = 'Connection error. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await fetchDashboard();
  }
}
