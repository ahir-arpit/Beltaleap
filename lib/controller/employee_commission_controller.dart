import 'package:flutter/material.dart';
import '../model/employee_commission_model.dart';
import '../services/commission_api_service.dart';

class EmployeeCommissionController extends ChangeNotifier {
  final CommissionApiService _apiService = CommissionApiService();

  List<EmployeeCommission> _employees = [];
  bool _isLoading = false;
  String? _errorMessage;

  String _searchQuery = '';

  final Map<String, double> _inputPercentages = {};
  final Map<String, bool> _savingStatus = {};

  EmployeeCommissionDetail? _selectedDetail;
  bool _isDetailLoading = false;

  List<EmployeeCommission> get employees => filteredEmployees;
  List<EmployeeCommission> get rawEmployees => _employees;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String get searchQuery => _searchQuery;

  int get totalEmployees => _employees.length;
  int get commissionSetCount => _employees.where((e) => e.commissionPercentage > 0).length;
  double get totalCollection => _employees.fold(0.0, (sum, e) => sum + e.totalCollection);
  double get totalCommission => _employees.fold(0.0, (sum, e) => sum + e.commission);

  List<EmployeeCommission> get filteredEmployees {
    if (_searchQuery.trim().isEmpty) return _employees;
    final q = _searchQuery.trim().toLowerCase();
    return _employees.where((e) {
      return e.name.toLowerCase().contains(q) || e.email.toLowerCase().contains(q);
    }).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  EmployeeCommissionDetail? get selectedDetail => _selectedDetail;
  bool get isDetailLoading => _isDetailLoading;

  double getInputValue(String id, double fallback) {
    return _inputPercentages[id] ?? fallback;
  }

  void setInputValue(String id, double val) {
    _inputPercentages[id] = val;
    notifyListeners();
  }

  bool isSaving(String id) => _savingStatus[id] ?? false;

  double calculateCommission(double collection, double percentage) {
    return (collection * percentage) / 100;
  }

  Future<void> fetchEmployees() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _apiService.getEmployees();
      _employees = res;
      for (final emp in _employees) {
        _inputPercentages[emp.id] = emp.commissionPercentage;
      }
    } catch (e) {
      _errorMessage = 'Failed to load employee commissions: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> updateCommission({
    required String employeeId,
    required double commissionPercentage,
  }) async {
    _savingStatus[employeeId] = true;
    notifyListeners();

    bool success = false;
    try {
      success = await _apiService.updateCommission(
        employeeId: employeeId,
        commissionPercentage: commissionPercentage,
      );

      if (success) {
        final index = _employees.indexWhere((e) => e.id == employeeId);
        if (index != -1) {
          final old = _employees[index];
          final newComm = calculateCommission(old.totalCollection, commissionPercentage);
          _employees[index] = old.copyWith(
            commissionPercentage: commissionPercentage,
            commission: newComm,
          );
        }
      }
    } catch (e) {
      debugPrint('Error updating commission: $e');
    } finally {
      _savingStatus[employeeId] = false;
      notifyListeners();
    }

    return success;
  }

  Future<void> fetchEmployeeDetail(String employeeId) async {
    _isDetailLoading = true;
    _selectedDetail = null;
    notifyListeners();

    EmployeeCommission? fallback;
    try {
      fallback = _employees.firstWhere((e) => e.id == employeeId);
    } catch (_) {}

    try {
      final detail = await _apiService.getEmployeeDetail(
        employeeId,
        fallbackEmployee: fallback,
      );
      _selectedDetail = detail;
    } catch (e) {
      debugPrint('Error fetching detail: $e');
      if (fallback != null) {
        _selectedDetail = EmployeeCommissionDetail.fromFallback(fallback);
      }
    } finally {
      _isDetailLoading = false;
      notifyListeners();
    }
  }

  void clearDetail() {
    _selectedDetail = null;
    notifyListeners();
  }
}
