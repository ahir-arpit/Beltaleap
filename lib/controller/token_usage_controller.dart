import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../model/token_usage_model.dart';
import '../services/token_usage_api.dart';

class TokenUsageController extends ChangeNotifier {
  final TokenUsageApi _api;

  TokenUsageController({TokenUsageApi? api})
      : _api = api ?? TokenUsageApi() {
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, 1);
    _endDate = DateTime(now.year, now.month, now.day);
  }

  TokenUsageData? _data;
  bool _isLoading = false;
  String? _errorMessage;

  DateTime? _startDate;
  DateTime? _endDate;
  String _selectedEndpoint = 'All Endpoints';
  int _currentPage = 1;
  int _limit = 10;

  List<String> _endpoints = [
    'All Endpoints',
    'growth-tips',
    'service-recommendations',
    'personalized-offer',
    'recommended-offers',
    'generate-message',
    'ai-chat',
  ];

  // Getters
  TokenUsageData? get data => _data;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  DateTime? get startDate => _startDate;
  DateTime? get endDate => _endDate;
  String get selectedEndpoint => _selectedEndpoint;
  List<String> get endpoints => _endpoints;

  List<TokenUsageOverTime> get dailyTokenUsage => _data?.tokenUsageOverTime ?? [];

  List<TokenUsageOverTime> ensureLastThreeDays(List<TokenUsageOverTime> apiData) {
    final now = DateTime.now();
    final Map<String, TokenUsageOverTime> dataMap = {};

    for (final item in apiData) {
      final dt = DateTime.tryParse(item.date);
      if (dt != null) {
        final key = DateFormat('yyyy-MM-dd').format(DateTime(dt.year, dt.month, dt.day));
        dataMap[key] = item;
      }
    }

    final List<TokenUsageOverTime> result = [];

    for (int i = 2; i >= 0; i--) {
      final date = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final key = DateFormat('yyyy-MM-dd').format(date);

      if (dataMap.containsKey(key)) {
        result.add(dataMap[key]!);
      } else {
        result.add(
          TokenUsageOverTime(
            date: key,
            inputTokens: 0,
            outputTokens: 0,
            totalTokens: 0,
          ),
        );
      }
    }

    return result;
  }

  List<TokenUsageOverTime> getLastThreeDates(List<TokenUsageOverTime> data) =>
      ensureLastThreeDays(data);

  int get currentPage => _currentPage;
  int get limit => _limit;
  int get totalLogsCount => _data?.detailedLogs.length ?? 0;
  int get totalPages => (totalLogsCount / _limit).ceil().clamp(1, 9999);

  List<DetailedTokenLog> get paginatedDetailedLogs {
    if (_data == null || _data!.detailedLogs.isEmpty) return [];
    final startIndex = (_currentPage - 1) * _limit;
    if (startIndex >= _data!.detailedLogs.length) return [];
    final endIndex = startIndex + _limit;
    return _data!.detailedLogs.sublist(
      startIndex,
      endIndex > _data!.detailedLogs.length ? _data!.detailedLogs.length : endIndex,
    );
  }

  void setStartDate(DateTime? date) {
    _startDate = date;
    _currentPage = 1;
    notifyListeners();
  }

  void setEndDate(DateTime? date) {
    _endDate = date;
    _currentPage = 1;
    notifyListeners();
  }

  void setSelectedEndpoint(String ep) {
    _selectedEndpoint = ep;
    _currentPage = 1;
    notifyListeners();
  }

  void setPage(int page) {
    if (page >= 1 && page <= totalPages) {
      _currentPage = page;
      notifyListeners();
    }
  }

  void setLimit(int newLimit) {
    if (newLimit > 0) {
      _limit = newLimit;
      _currentPage = 1;
      notifyListeners();
    }
  }

  void applyFilters({String? token}) {
    _currentPage = 1;
    fetchTokenAnalytics(token: token);
  }

  void resetFilters({String? token}) {
    final now = DateTime.now();
    _startDate = DateTime(now.year, now.month, 1);
    _endDate = DateTime(now.year, now.month, now.day);
    _selectedEndpoint = 'All Endpoints';
    _currentPage = 1;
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

      if (_data != null) {
        debugPrint(
          'TOKEN API PARAMS => startDate: $_startDate, endDate: $_endDate, endpoint: $_selectedEndpoint',
        );
        debugPrint(
          'TOKEN LOG COUNT => ${_data!.tokenUsageOverTime.length}',
        );
        for (final item in _data!.tokenUsageOverTime) {
          debugPrint(
            '${item.date} => ${item.totalTokens}',
          );
        }
        for (final item in _data!.usageByEndpoint) {
          debugPrint(
            'ENDPOINT => ${item.endpoint} | '
            'TOKENS => ${item.totalTokens} | '
            'REQUESTS => ${item.requestCount}',
          );
        }
      }

      // Fetch dynamic endpoints list if available
      final dynamicEndpoints = await _api.getEndpoints(token: token);
      if (dynamicEndpoints.isNotEmpty) {
        final set = <String>{
          'All Endpoints',
          'growth-tips',
          'service-recommendations',
          'personalized-offer',
          'recommended-offers',
          'generate-message',
          'ai-chat',
          ...dynamicEndpoints,
        };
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
