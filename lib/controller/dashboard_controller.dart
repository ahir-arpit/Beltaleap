import 'package:flutter/material.dart';
import 'package:salon_app/model/boking_model.dart';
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
      // एक एक call — कोणता 404 देतो ते दिसेल
      print("FETCHING PROFILE...");
      _user = await ApiService.fetchProfile();
      print("PROFILE OK: ${_user?.name}");

      try {
        print("FETCHING STATS...");
        _stats = await ApiService.fetchDashboardStats();
        print("STATS OK");
      } catch (e) {
        print("STATS ERROR: $e");
      }
      print("FETCHING MONTHLY REVENUE...");
      final now = DateTime.now();
      final revenueData = await ApiService.fetchMonthlyRevenue(
        month: now.month,
        year: now.year,
      );
      print("MONTHLY REVENUE OK: $revenueData");

      try {
        print("FETCHING BOOKINGS...");
        _todayBookings = await ApiService.fetchTodayBookings();
        print("BOOKINGS OK");
      } catch (e) {
        print("BOOKINGS ERROR: $e");
      }

      // print("FETCHING NOTIFICATIONS...");
      // final notifs = await ApiService.fetchNotifications();
      // print("NOTIFICATIONS OK: ${notifs.length}");
      // _notificationCount = notifs.where((n) => n['read'] == false).length;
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
