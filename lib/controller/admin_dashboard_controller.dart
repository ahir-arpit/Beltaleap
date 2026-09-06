import 'package:flutter/material.dart';
import '../model/admin_stats_model.dart';
import '../model/ai_stats_model.dart';
import '../services/admin_dashboard_service.dart';

class AdminDashboardController extends ChangeNotifier {
  final AdminDashboardService _service;

  AdminDashboardController({AdminDashboardService? service})
      : _service = service ?? AdminDashboardService();

  bool _isLoading = false;
  String? _error;
  AdminStatsModel? _stats;
  AiStatsModel? _aiStats;

  bool get isLoading => _isLoading;
  String? get error => _error;
  AdminStatsModel? get stats => _stats;
  AiStatsModel? get aiStats => _aiStats;

  Future<void> loadDashboard() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _service.getAdminStats(),
        _service.getCurrentMonthAiStats(),
      ]);

      _stats = results[0] as AdminStatsModel;
      _aiStats = results[1] as AiStatsModel;
      _error = null;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      print("ADMIN DASHBOARD ERROR: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refreshDashboard() async {
    await loadDashboard();
  }
}
