import 'package:flutter/foundation.dart';
import 'package:salon_app/services/api_services.dart';

class RevenueController extends ChangeNotifier {
  final ApiService _service;

  RevenueController({ApiService? service})
      : _service = service ?? ApiService();

  List<Map<String, dynamic>> _monthlyData = [];
  bool _isLoading = false;
  String? _error;

  // Track expanded state of month cards
  final Set<int> _expandedIndices = {};

  List<Map<String, dynamic>> get monthlyData => _monthlyData;
  bool get isLoading => _isLoading;
  String? get error => _error;

  static const List<String> shortMonthNames = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  static const List<String> fullMonthNames = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

  bool isMonthExpanded(int index) => _expandedIndices.contains(index);

  void toggleMonthExpansion(int index) {
    if (_expandedIndices.contains(index)) {
      _expandedIndices.remove(index);
    } else {
      _expandedIndices.add(index);
    }
    notifyListeners();
  }

  Future<void> fetchAllRevenue() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiService.fetchAllRevenue();
      if (res['monthlyData'] is List) {
        _monthlyData = List<Map<String, dynamic>>.from(
          (res['monthlyData'] as List).map((e) => Map<String, dynamic>.from(e)),
        );
      } else {
        _monthlyData = [];
      }

      // Default expand the first (latest) month card if available
      if (_monthlyData.isNotEmpty && _expandedIndices.isEmpty) {
        _expandedIndices.add(0);
      }
    } catch (e) {
      _error = e.toString().replaceFirst("Exception: ", "");
      _monthlyData = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => fetchAllRevenue();
}