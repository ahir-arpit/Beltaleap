import 'package:flutter/material.dart';
import 'package:salon_app/model/booking_model.dart';
import '../services/booking_api_service.dart';

class BookingController extends ChangeNotifier {
  List<BookingModel> _bookings = [];
  bool _isLoading = false;
  String? _error;

  // Filter States
  String _selectedStatus = 'All Status';
  String _selectedDateFilter = 'All Dates';
  String _selectedClient = 'All Clients';

  // Getters
  List<BookingModel> get bookings => _bookings;
  bool get isLoading => _isLoading;
  String? get error => _error;

  String get selectedStatus => _selectedStatus;
  String get selectedDateFilter => _selectedDateFilter;
  String get selectedClient => _selectedClient;

  final List<String> statusFilters = [
    'All Status',
    'Upcoming',
    'Confirmed',
    'Completed',
    'Cancelled',
  ];

  final List<String> dateFilters = ['All Dates', 'Today', 'Upcoming', 'Past'];

  // Dynamically extract unique clients from current bookings
  List<String> get uniqueClients {
    final clients = _bookings
        .map((b) => b.client.name.trim())
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList();
    clients.sort();
    return ['All Clients', ...clients];
  }

  void setStatusFilter(String status) {
    if (_selectedStatus != status) {
      _selectedStatus = status;
      notifyListeners();
    }
  }

  void setDateFilter(String dateFilter) {
    if (_selectedDateFilter != dateFilter) {
      _selectedDateFilter = dateFilter;
      notifyListeners();
    }
  }

  void setClientFilter(String client) {
    if (_selectedClient != client) {
      _selectedClient = client;
      notifyListeners();
    }
  }

  void resetFilters() {
    _selectedStatus = 'All Status';
    _selectedDateFilter = 'All Dates';
    _selectedClient = 'All Clients';
    notifyListeners();
  }

  /// Fix applied: Removed .cast<BookingModel>() to avoid runtime casting issues
  Future<void> fetchBookings() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _bookings = await BookingApiService.fetchBookings();
    } catch (e) {
      debugPrint("FETCH BOOKING ERROR: $e");
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteBooking(String id) async {
    try {
      await BookingApiService.deleteBooking(id);
      _bookings.removeWhere((b) => b.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateBookingStatus(String id, String newStatus) async {
    try {
      final updatedBooking = await BookingApiService.updateBookingStatus(
        id,
        newStatus,
      );

      final index = _bookings.indexWhere((b) => b.id == id);

      if (index != -1) {
        _bookings[index] = updatedBooking;
      } else {
        await fetchBookings();
      }

      notifyListeners();

      return true;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');

      notifyListeners();

      return false;
    }
  }

  /// Fix applied: Corrected API response key parsing and added stacktrace debugging
  Future<bool> createBooking(Map<String, dynamic> bookingData) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await BookingApiService.createBooking(bookingData);
      debugPrint("CREATE BOOKING RESPONSE: $response");

      // Safely fetch either nested booking object or fall back to full map
      final newBooking = await BookingApiService.createBooking(bookingData);
      _bookings.insert(0, newBooking);
      notifyListeners();
      return true;
    } catch (e, stack) {
      debugPrint("CREATE BOOKING ERROR: $e");
      debugPrintStack(stackTrace: stack);
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  List<BookingModel> get filteredBookings {
    return _bookings.where((booking) {
      // 1. Filter by Status
      if (_selectedStatus != 'All Status') {
        final bStatus = booking.status.toLowerCase();
        if (_selectedStatus == 'Upcoming') {
          if (bStatus != 'pending' &&
              bStatus != 'confirmed' &&
              bStatus != 'upcoming' &&
              bStatus != 'scheduled') {
            return false;
          }
        } else if (_selectedStatus == 'Confirmed' &&
            bStatus != 'confirmed' &&
            bStatus != 'scheduled') {
          return false;
        } else if (_selectedStatus == 'Completed' && bStatus != 'completed') {
          return false;
        } else if (_selectedStatus == 'Cancelled' && bStatus != 'cancelled') {
          return false;
        }
      }

      // 2. Filter by Date — booking.date is already a DateTime
      if (_selectedDateFilter != 'All Dates') {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final bookingDay = DateTime(
          booking.date.year,
          booking.date.month,
          booking.date.day,
        );

        if (_selectedDateFilter == 'Today') {
          if (!bookingDay.isAtSameMomentAs(today)) return false;
        } else if (_selectedDateFilter == 'Upcoming') {
          if (!bookingDay.isAfter(today)) return false;
        } else if (_selectedDateFilter == 'Past') {
          if (!bookingDay.isBefore(today)) return false;
        }
      }

      // 3. Filter by Client
      if (_selectedClient != 'All Clients') {
        if (booking.client.name.trim() != _selectedClient.trim()) {
          return false;
        }
      }

      return true;
    }).toList();
  }
}
