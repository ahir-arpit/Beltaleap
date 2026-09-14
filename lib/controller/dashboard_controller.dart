import 'package:flutter/material.dart';
import 'package:salon_app/model/booking_model.dart';
import 'package:salon_app/model/dashboard_model.dart';
import 'package:salon_app/model/user_model.dart';
import 'package:salon_app/services/api_services.dart';

class DashboardController extends ChangeNotifier {
  DashboardModel _stats = DashboardModel.empty();
  List<BookingModel> _todayBookings = [];
  UserModel? _user;
  bool _isLoading = false;
  String? _error;
  // int _notificationCount = 3;

  DashboardModel get stats => _stats;
  List<BookingModel> get todayBookings => _todayBookings;
  UserModel? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  // int get notificationCount => _notificationCount;

  Future<T?> _safe<T>(Future<T> Function() call) async {
    try {
      return await call();
    } catch (e) {
      debugPrint("Dashboard partial call failed: $e");
      return null;
    }
  }

  Future<void> loadDashboard() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _safe(() => ApiService.fetchProfile()),
        _safe(() => ApiService.fetchDashboardStats()),
        _safe(() => ApiService.fetchRevenueData(filter: 'today')),
        _safe(() => ApiService.fetchRevenueData(filter: 'thisMonth')),
        _safe(() => ApiService.fetchTodayBookings()),
      ]);

      _user = results[0] as UserModel?;
      final statsRes = results[1] as DashboardModel?;
      final todayData = results[2] as Map<String, dynamic>?;
      final monthData = results[3] as Map<String, dynamic>?;
      _todayBookings = (results[4] as List<BookingModel>?) ?? [];

      Map<String, dynamic> merged = {};

      if (todayData != null && todayData['total'] != null) {
        merged['todayRevenue'] = (todayData['total'] as num).toDouble();
      }

      if (monthData != null && monthData['total'] != null) {
        merged['monthlyRevenue'] = (monthData['total'] as num).toDouble();
      }

      if (statsRes != null) {
        merged['totalClients'] = statsRes.totalClients;
        if (!merged.containsKey('monthlyRevenue') || (merged['monthlyRevenue'] ?? 0) == 0) {
          merged['monthlyRevenue'] = statsRes.monthlyRevenue;
        }
        merged['averageRating'] = statsRes.rating;
        merged['totalReviews'] = statsRes.reviewCount;
        merged['todayBookings'] = statsRes.todayBookings;
        if (!merged.containsKey('growth') && !merged.containsKey('bookingsGrowth')) {
          merged['bookingsGrowth'] = statsRes.percentChange;
        }
      }

      merged['todayBookings'] = _todayBookings.length;

      _stats = DashboardModel.fromJson(merged);
    } catch (e) {
      debugPrint("DASHBOARD ERROR: $e");
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => loadDashboard();

  Future<void> cancelBooking(String id) async {
    try {
      await ApiService.cancelBooking(id);
      _todayBookings.removeWhere((b) => b.id == id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }
}
