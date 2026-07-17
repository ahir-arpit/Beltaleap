import 'package:flutter/material.dart';
import 'package:salon_app/model/client_model.dart';
import 'package:salon_app/services/api_services.dart';

class ClientController extends ChangeNotifier {
  List<ClientModel> _clients = [];
  List<ClientModel> _filtered = [];
  bool _isLoading = false;
  String? _error;
  String _search = '';
  String _filter = 'All';

  List<ClientModel> get clients => _filtered;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get filter => _filter;

  int get allCount      => _clients.length;
  int get newCount      => _clients.where((c) => c.customerType == 'new').length;
  int get regularCount  => _clients.where((c) => c.customerType == 'regular').length;
  int get vipCount      => _clients.where((c) => c.customerType == 'vip').length;
  int get inactiveCount => _clients.where((c) => c.status == 'inactive').length;

  // ── Load Clients ──────────────────────────────────────────
  Future<void> loadClients() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await ApiService.fetchClients();
      _clients = data.map((j) => ClientModel.fromJson(j)).toList();
      _applyFilter();
    } catch (e) {
      print("CLIENT ERROR: $e");
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Add Client ────────────────────────────────────────────
  Future<void> addClient({
    required String name,
    required String phone,
    String email = '',
    String customerType = 'new',
    String skinType = '',
    String hairType = '',
    String referredBy = '',
    DateTime? birthday,
    DateTime? anniversary,
    String notes = '',
  }) async {
    final newClient = ClientModel(
      id: '',
      name: name,
      phone: phone,
      email: email,
      totalVisits: 0,
      totalSpent: 0.0,
      lastVisit: '',
      customerType: customerType,
      status: 'active',
      skinType: skinType,
      hairType: hairType,
      referredBy: referredBy.isEmpty ? null : referredBy,
      notes: notes,
      birthday: birthday,
      anniversary: anniversary,
    );

    try {
      await ApiService.addClient(newClient.toJson());
      await loadClients();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  // ── Search ────────────────────────────────────────────────
  void setSearch(String query) {
    _search = query;
    _applyFilter();
    notifyListeners();
  }

  // ── Filter ────────────────────────────────────────────────
  void setFilter(String f) {
    _filter = f;
    _applyFilter();
    notifyListeners();
  }

  // ── Apply Filter + Search ─────────────────────────────────
  void _applyFilter() {
    var list = _clients;

    if (_filter != 'All') {
      list = list.where((c) => c.displayStatus == _filter).toList();
    }

    if (_search.isNotEmpty) {
      list = list.where((c) =>
        c.name.toLowerCase().contains(_search.toLowerCase()) ||
        c.phone.contains(_search),
      ).toList();
    }

    _filtered = list;
  }

  // ── Refresh ───────────────────────────────────────────────
  Future<void> refresh() => loadClients();
}