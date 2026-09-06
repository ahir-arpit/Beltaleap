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

  Future<void> loadDashboard() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Individual calls — helps identify which endpoint returns 404
      print("FETCHING PROFILE...");
      _user = await ApiService.fetchProfile();
      print("PROFILE OK: ${_user?.name}");

      try {
        print("FETCHING STATS & REVENUE...");
        final statsRes = await ApiService.fetchDashboardStats();
        Map<String, dynamic> merged = {};

        try {
          final todayData = await ApiService.fetchRevenueData(filter: 'today');
          print("TODAY REVENUE DATA OK: $todayData");
          if (todayData['total'] != null) {
            merged['todayRevenue'] = (todayData['total'] as num).toDouble();
          }
        } catch (revError) {
          print("TODAY REVENUE ERROR: $revError");
        }

        try {
          final monthData = await ApiService.fetchRevenueData(filter: 'thisMonth');
          print("THIS MONTH REVENUE DATA OK: $monthData");
          if (monthData['total'] != null) {
            merged['monthlyRevenue'] = (monthData['total'] as num).toDouble();
          }
        } catch (mError) {
          print("THIS MONTH REVENUE ERROR: $mError");
        }

        // Add base stats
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

        _stats = DashboardModel.fromJson(merged);
        print("STATS OK: Today Revenue ${_stats.todayRevenue}, Monthly Revenue ${_stats.monthlyRevenue}, Growth ${_stats.percentChange}%");
      } catch (e) {
        print("STATS ERROR: $e");
      }

      try {
        print("FETCHING BOOKINGS...");
        _todayBookings = await ApiService.fetchTodayBookings();
        print("BOOKINGS OK: ${_todayBookings.length} appointments today");
        _stats = DashboardModel(
          todayRevenue: _stats.todayRevenue,
          monthlyRevenue: _stats.monthlyRevenue,
          currentMonth: _stats.currentMonth,
          totalClients: _stats.totalClients,
          rating: _stats.rating,
          reviewCount: _stats.reviewCount,
          todayBookings: _todayBookings.length,
          percentChange: _stats.percentChange,
          revenueChart: _stats.revenueChart,
        );
      } catch (e) {
        print("BOOKINGS ERROR: $e");
      }
    } catch (e) {
      print("DASHBOARD ERROR: $e");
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
