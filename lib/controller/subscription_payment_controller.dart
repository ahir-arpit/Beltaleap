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

  double _totalRevenue = 131598;
  double _totalDiscount = 14399;
  double _totalProfit = 117199;

  String _selectedStatus = 'all';
  String _searchText = '';
  int _currentPage = 1;
  int _totalPages = 1;
  int _totalCount = 0;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<SubscriptionPayment> get payments => _filteredPayments;
  List<SubscriptionPayment> get rawPayments => _payments;

  double get totalRevenue => _totalRevenue;
  double get totalDiscount => _totalDiscount;
  double get totalProfit => _totalProfit;

  String get selectedStatus => _selectedStatus;
  String get searchText => _searchText;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;
  int get totalCount => _totalCount;

  Future<void> fetchPayments({String? token}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _service.getPayments(
        token: token,
        status: _selectedStatus,
        page: _currentPage,
        limit: 20,
        search: _searchText,
      );

      _payments = response.payments;
      _totalRevenue = response.summary.totalRevenue;
      _totalDiscount = response.summary.totalDiscount;
      _totalProfit = response.summary.totalProfit;
      _currentPage = response.pagination.page;
      _totalPages = response.pagination.pages;
      _totalCount = response.pagination.total;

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
    _currentPage = 1;
    await fetchPayments(token: token);
  }

  void setSearchText(String search) {
    _searchText = search;
    applyLocalFilter();
  }

  void applyLocalFilter() {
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
        final name = p.owner?.name.toLowerCase() ?? '';
        final email = p.owner?.email.toLowerCase() ?? '';
        final coupon = p.coupon?.toLowerCase() ?? '';
        return name.contains(q) || email.contains(q) || coupon.contains(q);
      }).toList();
    }

    _filteredPayments = result;
    notifyListeners();
  }
}
