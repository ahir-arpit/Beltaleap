import 'package:flutter/material.dart';
import '../model/admin_salon_model.dart';
import '../services/admin_salon_service.dart';

class AdminSalonsController extends ChangeNotifier {
  final AdminSalonService _service;

  AdminSalonsController({AdminSalonService? service})
      : _service = service ?? AdminSalonService();

  List<AdminSalonModel> _salons = [];
  List<AdminSalonModel> _filteredSalons = [];

  bool _isLoading = false;
  String? _error;

  String _searchQuery = '';
  String _selectedCity = 'All Cities';

  List<AdminSalonModel> get salons => _salons;
  List<AdminSalonModel> get filteredSalons => _filteredSalons;
  bool get isLoading => _isLoading;
  String? get error => _error;

  String get searchQuery => _searchQuery;
  String get selectedCity => _selectedCity;

  // Statistics
  int get totalSalons => _salons.length;

  int get activeSalons => _salons.where((s) => s.isActive).length;

  int get inactiveSalons => _salons.where((s) => !s.isActive).length;

  int get subscribedSalons => _salons
      .where(
        (s) =>
            s.subscription != null &&
            s.subscription!.status.toLowerCase() == 'active',
      )
      .length;

  // Cities List for Filter Dropdown
  List<String> get cities {
    final citySet = _salons
        .map((s) => s.address?.city ?? '')
        .where((c) => c.isNotEmpty && c.toLowerCase() != 'n/a')
        .toSet()
        .toList();

    citySet.sort();
    return ['All Cities', ...citySet];
  }

  Future<void> fetchSalons() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _service.getSalons();
      _salons = result;
      _error = null;
      applyFilters();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      debugPrint("FETCH SALONS ERROR: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    applyFilters();
  }

  void setSelectedCity(String city) {
    _selectedCity = city;
    applyFilters();
  }

  void applyFilters() {
    List<AdminSalonModel> result = List.from(_salons);

    // 1. Search Query Filter (Business Name or Description)
    final query = _searchQuery.trim().toLowerCase();
    if (query.isNotEmpty) {
      result = result.where((salon) {
        return salon.businessName.toLowerCase().contains(query) ||
            salon.description.toLowerCase().contains(query);
      }).toList();
    }

    // 2. City Filter
    if (_selectedCity != 'All Cities') {
      result = result.where((salon) {
        return salon.address?.city.toLowerCase() == _selectedCity.toLowerCase();
      }).toList();
    }

    _filteredSalons = result;
    notifyListeners();
  }

  Future<bool> updateSalonStatus({
    required String salonId,
    required bool isActive,
  }) async {
    final updatedStatus = await _service.updateSalonStatus(
      salonId: salonId,
      isActive: isActive,
    );
    await fetchSalons();
    return updatedStatus;
  }

  Future<AdminSalonModel> getSalonDetail(String salonId) {
    return _service.getSalonDetail(salonId);
  }
}
