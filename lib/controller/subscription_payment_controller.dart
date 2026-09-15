import 'package:flutter/material.dart';
import '../model/subscription_payment_model.dart';
import '../services/subscription_payment_service.dart';

class SubscriptionPaymentController extends ChangeNotifier {
  final SubscriptionPaymentService _service;

  SubscriptionPaymentController({SubscriptionPaymentService? service})
      : _service = service ?? SubscriptionPaymentService();

  bool _isLoading = false;
  String? _errorMessage;

  List<SubscriptionPayment> _payments = [];
  List<SubscriptionPayment> _filteredPayments = [];
  PaymentSummary? _summary;

  String _selectedStatus = 'all';
  int? _selectedMonth;
  int? _selectedYear;
  String _searchText = '';

  int _currentPage = 1;
  final int _itemsPerPage = 20;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  int get currentPage => _currentPage;
  int get itemsPerPage => _itemsPerPage;
  int get totalPages {
    if (_filteredPayments.isEmpty) return 1;
    return (_filteredPayments.length / _itemsPerPage).ceil();
  }
  int get totalItems => _filteredPayments.length;

  List<SubscriptionPayment> get payments {
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    if (startIndex >= _filteredPayments.length) return [];
    return _filteredPayments.skip(startIndex).take(_itemsPerPage).toList();
  }
  List<SubscriptionPayment> get allFilteredPayments => _filteredPayments;
  List<SubscriptionPayment> get rawPayments => _payments;
  PaymentSummary? get summary => _summary;

  double get totalRevenue => _summary?.totalRevenue ?? 0;
  double get totalDiscount => _summary?.totalDiscount ?? 0;
  double get totalProfit => _summary?.totalProfit ?? 0;

  String get selectedStatus => _selectedStatus;
  int? get selectedMonth => _selectedMonth;
  int? get selectedYear => _selectedYear;
  String get searchText => _searchText;

  void nextPage() {
    if (_currentPage < totalPages) {
      _currentPage++;
      notifyListeners();
    }
  }

  void prevPage() {
    if (_currentPage > 1) {
      _currentPage--;
      notifyListeners();
    }
  }

  void setPage(int page) {
    if (page >= 1 && page <= totalPages) {
      _currentPage = page;
      notifyListeners();
    }
  }

  Future<void> fetchPayments({String? token}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final result = await _service.getSubscriptionPayments(
        status: _selectedStatus,
        month: _selectedMonth,
        year: _selectedYear,
        token: token,
      );

      _payments = result.payments;
      _summary = result.summary;

      applyLocalFilter();
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      debugPrint('FETCH SUBSCRIPTION PAYMENTS ERROR: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> changeStatus({required String status, String? token}) async {
    _selectedStatus = status;
    await fetchPayments(token: token);
  }

  Future<void> changeMonth(int? month, {String? token}) async {
    _selectedMonth = month;
    await fetchPayments(token: token);
  }

  Future<void> changeYear(int? year, {String? token}) async {
    _selectedYear = year;
    await fetchPayments(token: token);
  }

  void setSearchText(String search) {
    _searchText = search;
    applyLocalFilter();
  }

  void applyLocalFilter() {
    _currentPage = 1;
    List<SubscriptionPayment> result = List.from(_payments);

    // Status filter
    if (_selectedStatus != 'all') {
      result = result
          .where((p) => p.status.toLowerCase() == _selectedStatus.toLowerCase())
          .toList();
    }

    // Search text filter
    final q = _searchText.trim().toLowerCase();
    if (q.isNotEmpty) {
      result = result.where((p) {
        final name = p.owner.name.toLowerCase();
        final email = p.owner.email.toLowerCase();
        final coupon = p.coupon?.toLowerCase() ?? '';
        final plan = p.plan.toLowerCase();
        return name.contains(q) || email.contains(q) || coupon.contains(q) || plan.contains(q);
      }).toList();
    }

    _filteredPayments = result;
    notifyListeners();
  }
}
