import 'package:flutter/material.dart';
import '../model/token_usage_model.dart';
import '../services/token_usage_api.dart';

class TokenUsageController extends ChangeNotifier {
  final TokenUsageApi _api;

  TokenUsageController({TokenUsageApi? api}) : _api = api ?? TokenUsageApi();

  TokenUsageData? _data;
  bool _isLoading = false;
  String? _errorMessage;

  DateTime? _startDate;
  DateTime? _endDate;
  String _selectedEndpoint = 'All Endpoints';

  List<String> _endpoints = [
    'All Endpoints',
    'ai-chat',
    'recommended-offers',
    'growth-tips',
    'generate-message',
  ];

  // Getters
  TokenUsageData? get data => _data;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;
  String get selectedEndpoint => _selectedEndpoint;
  List<String> get endpoints => _endpoints;

  void setStartDate(DateTime? date) {
    _startDate = date;
    notifyListeners();
  }

  void setEndDate(DateTime? date) {
    _endDate = date;
    notifyListeners();
  }

  void setSelectedEndpoint(String ep) {
    _selectedEndpoint = ep;
    notifyListeners();
  }

  void applyFilters({String? token}) {
    fetchTokenAnalytics(token: token);
  }

  void resetFilters({String? token}) {
    _startDate = null;
    _endDate = null;
    _selectedEndpoint = 'All Endpoints';
    fetchTokenAnalytics(token: token);
  }

  Future<void> fetchTokenAnalytics({String? token}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _api.getTokenUsage(
        startDate: _startDate,
        endDate: _endDate,
        endpoint: _selectedEndpoint,
        token: token,
      );

      _data = res.data;

      // Fetch dynamic endpoints list if available
      final dynamicEndpoints = await _api.getEndpoints(token: token);
      if (dynamicEndpoints.isNotEmpty) {
        final set = <String>{'All Endpoints', ...dynamicEndpoints};
        _endpoints = set.toList();
      }
    } catch (e) {
      debugPrint('Error fetching token analytics: $e');
      _errorMessage = 'Failed to load token usage data';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
