import 'package:flutter/foundation.dart';
import '../model/payment_collection_model.dart';
import '../model/subscription_model.dart';
import '../services/payment_collection_service.dart';

class PaymentCollectionController extends ChangeNotifier {
  final PaymentCollectionApi _apiService;

  PaymentCollectionController({PaymentCollectionApi? apiService})
      : _apiService = apiService ?? PaymentCollectionApi();

  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  List<PaymentCollection> _payments = [];
  Pagination? _pagination;
  List<SubscriptionPlan> _subscriptionPlans = [];
  String _roleFilter = 'all'; // all, salesperson, company_agent, support_team

  int _currentPage = 1;
  final int _itemsPerPage = 10;

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String get roleFilter => _roleFilter;

  int get currentPage => _currentPage;
  int get itemsPerPage => _itemsPerPage;
  int get totalPages {
    final filtered = filteredPayments;
    if (filtered.isEmpty) return 1;
    return (filtered.length / _itemsPerPage).ceil();
  }
  int get totalItems => filteredPayments.length;

  List<PaymentCollection> get rawPayments => _payments;
  List<PaymentCollection> get filteredPayments {
    if (_roleFilter == 'all') return _payments;
    return _payments.where((p) {
      final role = p.salesperson?.role.toLowerCase().trim() ?? '';
      if (_roleFilter == 'salesperson') return role == 'salesperson';
      if (_roleFilter == 'company_agent') {
        return role == 'company_agent' || role == 'company agent' || role == 'agent';
      }
      if (_roleFilter == 'support_team') {
        return role == 'support_team' || role == 'support team' || role == 'support';
      }
      return true;
    }).toList();
  }

  List<PaymentCollection> get payments {
    final filtered = filteredPayments;
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    if (startIndex >= filtered.length) return [];
    return filtered.skip(startIndex).take(_itemsPerPage).toList();
  }

  void setRoleFilter(String filter) {
    _roleFilter = filter;
    _currentPage = 1;
    notifyListeners();
  }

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

  Pagination? get pagination => _pagination;
  List<SubscriptionPlan> get subscriptionPlans => _subscriptionPlans;

  int get totalCollections => _pagination?.totalItems ?? _payments.length;
  double get totalAmount => _payments.fold(0.0, (sum, p) => sum + p.amount);
  int get cashCount => _payments.where((p) => p.paymentType.toLowerCase() == 'cash').length;
  int get onlineCount => _payments.where((p) => p.paymentType.toLowerCase() == 'online').length;
  int get activeSubscriptions => _payments.where((p) => p.isSubscribed).length;

  Future<void> fetchPaymentCollections({int page = 1, int limit = 100, String? token}) async {
    _isLoading = true;
    _errorMessage = null;
    _currentPage = 1;
    notifyListeners();

    try {
      final response = await _apiService.getPaymentCollections(
        token: token,
        page: page,
        limit: limit,
      );
      _payments = response.payments;
      _pagination = response.pagination;
    } catch (e) {
      debugPrint('Error fetching payment collections: $e');
      _errorMessage = 'Failed to load payment collections';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchSubscriptionPlans({String? token}) async {
    try {
      _subscriptionPlans = await _apiService.getSubscriptionPlans(token: token);
      notifyListeners();
    } catch (e) {
      debugPrint('Error fetching subscription plans: $e');
    }
  }

  Future<bool> activateSubscription({
    required String collectionId,
    required String planId,
    String? token,
  }) async {
    _isSubmitting = true;
    notifyListeners();

    try {
      final result = await _apiService.activateSubscription(
        token: token,
        collectionId: collectionId,
        planId: planId,
      );

      final subId = result['subscription']?['_id']?.toString() ?? 'sub_${DateTime.now().millisecondsSinceEpoch}';

      // Update item in local list to mark as active/subscribed
      final index = _payments.indexWhere((p) => p.id == collectionId);
      if (index != -1) {
        final old = _payments[index];
        _payments[index] = PaymentCollection(
          id: old.id,
          salesperson: old.salesperson,
          referral: old.referral,
          amount: old.amount,
          paymentType: old.paymentType,
          paymentDetails: old.paymentDetails,
          notes: old.notes,
          proofImage: old.proofImage,
          collectedAt: old.collectedAt,
          subscriptionId: subId,
        );
      }

      _isSubmitting = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error activating subscription: $e');
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }
}
