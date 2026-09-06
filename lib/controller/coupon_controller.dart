import 'package:flutter/material.dart';
import '../model/coupon_model.dart';
import '../services/coupon_service.dart';

class CouponController with ChangeNotifier {
  final CouponService _service = CouponService();

  List<Coupon> _coupons = [];
  List<CouponUsageLog> _usageLogs = [];

  bool _isLoading = false;
  bool _isLogLoading = false;
  String? _errorMessage;

  // View state: 0 = Coupons Management, 1 = Usage Logs
  int _selectedView = 0;

  // Filters for Coupons
  String _selectedCategory = 'All'; // 'All', 'Discount Coupons', 'Free Trial Coupons', 'Extra Days Coupons'
  String _selectedStatus = 'Active'; // 'Active', 'Expired'

  // Filter for Usage Logs
  String _selectedLogType = 'all'; // 'all', 'discount', 'free_trial', 'extra_days'

  // Getters
  List<Coupon> get coupons => _coupons;
  List<CouponUsageLog> get usageLogs => _usageLogs;
  bool get isLoading => _isLoading;
  bool get isLogLoading => _isLogLoading;
  String? get errorMessage => _errorMessage;
  int get selectedView => _selectedView;
  String get selectedCategory => _selectedCategory;
  String get selectedStatus => _selectedStatus;
  String get selectedLogType => _selectedLogType;

  void setSelectedView(int index) {
    _selectedView = index;
    notifyListeners();
    if (index == 1 && _usageLogs.isEmpty) {
      fetchUsageLogs();
    }
  }

  void setSelectedCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void setSelectedStatus(String status) {
    _selectedStatus = status;
    notifyListeners();
  }

  void setSelectedLogType(String type) {
    _selectedLogType = type;
    notifyListeners();
  }

  bool isExpiredDate(String endDateStr) {
    if (endDateStr.isEmpty) return false;
    try {
      final end = DateTime.parse(endDateStr);
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      return end.isBefore(today);
    } catch (_) {
      return false;
    }
  }

  bool isCouponLive(Coupon c) {
    return c.isActive && !isExpiredDate(c.endDate);
  }

  bool isCouponExpired(Coupon c) {
    return !c.isActive || isExpiredDate(c.endDate);
  }

  List<Coupon> get filteredCoupons {
    return _coupons.where((c) {
      // 1. Category Filter
      if (_selectedCategory == 'Discount Coupons') {
        if (c.isFreeTrial || c.isExtraDays) return false;
      } else if (_selectedCategory == 'Free Trial Coupons') {
        if (!c.isFreeTrial) return false;
      } else if (_selectedCategory == 'Extra Days Coupons') {
        if (!c.isExtraDays) return false;
      }

      // 2. Status Filter
      final expired = isCouponExpired(c);
      if (_selectedStatus == 'Active') {
        return !expired;
      } else if (_selectedStatus == 'Expired') {
        return expired;
      }

      return true;
    }).toList();
  }

  // Type normalizer for logs
  String normalizeCouponType(String type) {
    final value = type
        .trim()
        .toLowerCase()
        .replaceAll('-', '_')
        .replaceAll(' ', '_');

    if (value == 'free_trial' ||
        value == 'freetrial' ||
        value.contains('free') ||
        value.contains('trial')) {
      return 'free_trial';
    }

    if (value == 'extra_days' ||
        value == 'extradays' ||
        value.contains('extra') ||
        value.contains('day')) {
      return 'extra_days';
    }

    if (value == 'discount' ||
        value == 'percentage' ||
        value == 'fixed' ||
        value == 'amount' ||
        value.contains('percent') ||
        value.isEmpty) {
      return 'discount';
    }

    switch (value) {
      case 'discount':
      case 'percentage':
      case 'fixed':
        return 'discount';
      case 'free_trial':
      case 'freetrial':
        return 'free_trial';
      case 'extra_days':
      case 'extradays':
        return 'extra_days';
      default:
        return value;
    }
  }

  List<CouponUsageLog> get filteredUsageLogs {
    if (_selectedLogType == 'all') {
      return _usageLogs;
    }

    return _usageLogs.where((log) {
      return normalizeCouponType(log.type) == _selectedLogType;
    }).toList();
  }

  // Log counts for tab badges
  int get allLogsCount => _usageLogs.length;

  int get discountLogsCount => _usageLogs
      .where((e) => normalizeCouponType(e.type) == 'discount')
      .length;

  int get freeTrialLogsCount => _usageLogs
      .where((e) => normalizeCouponType(e.type) == 'free_trial')
      .length;

  int get extraDaysLogsCount => _usageLogs
      .where((e) => normalizeCouponType(e.type) == 'extra_days')
      .length;

  // Fetch Coupons
  Future<void> fetchCoupons() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _coupons = await _service.getCoupons();
    } catch (e) {
      _errorMessage = 'Failed to fetch coupons: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create Coupon
  Future<bool> createCoupon(Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();

    final result = await _service.createCoupon(data);

    _isLoading = false;
    if (result != null) {
      await fetchCoupons();
      return true;
    } else {
      notifyListeners();
      return false;
    }
  }

  // Update Coupon
  Future<bool> updateCoupon(String id, Map<String, dynamic> data) async {
    _isLoading = true;
    notifyListeners();

    final result = await _service.updateCoupon(id, data);

    _isLoading = false;
    if (result != null) {
      await fetchCoupons();
      return true;
    } else {
      notifyListeners();
      return false;
    }
  }

  // Toggle Active Status
  Future<bool> toggleCouponStatus(Coupon coupon) async {
    final payload = coupon.toJson();
    payload['isActive'] = !coupon.isActive;
    return await updateCoupon(coupon.id, payload);
  }

  // Delete Coupon
  Future<bool> deleteCoupon(String id) async {
    _isLoading = true;
    notifyListeners();

    final success = await _service.deleteCoupon(id);

    _isLoading = false;
    if (success) {
      await fetchCoupons();
      return true;
    } else {
      notifyListeners();
      return false;
    }
  }

  // Fetch Usage Logs (fetches ALL logs once, client-side filters)
  Future<void> fetchUsageLogs() async {
    _isLogLoading = true;
    notifyListeners();

    try {
      _usageLogs = await _service.getUsageLogs();

      debugPrint('TOTAL LOGS FETCHED: ${_usageLogs.length}');
      for (final log in _usageLogs) {
        debugPrint(
            'CODE: ${log.couponCode} | TYPE: ${log.type} | NORMALIZED: ${normalizeCouponType(log.type)}');
      }
    } catch (e) {
      debugPrint('Error fetching logs: $e');
    } finally {
      _isLogLoading = false;
      notifyListeners();
    }
  }
}
