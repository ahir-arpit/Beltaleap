import 'package:flutter/material.dart';
import '../model/company_agent_dashboard_model.dart';
import '../services/company_agent_dashboard_service.dart';

class CompanyAgentDashboardController extends ChangeNotifier {
  final CompanyAgentDashboardService _service;

  CompanyAgentDashboardController({CompanyAgentDashboardService? service})
      : _service = service ?? CompanyAgentDashboardService();

  CompanyAgentDashboardModel? _dashboardData;
  bool _isLoading = false;
  String? _error;

  CompanyAgentDashboardModel? get dashboardData => _dashboardData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchDashboard({String? token}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await _service.getDashboard(token: token);
      _dashboardData = data;
    } catch (e) {
      debugPrint('CompanyAgentDashboardController Error: $e');
      _error = 'Failed to load dashboard data. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await fetchDashboard();
  }
}
