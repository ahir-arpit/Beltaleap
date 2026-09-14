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
  List<ClientModel> get filteredClients => _filtered;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get filter => _filter;

  int get allCount      => _clients.length;
  int get newCount      => _clients.where((c) => c.customerType == 'new').length;
  int get regularCount  => _clients.where((c) => c.customerType == 'regular').length;
  int get vipCount      => _clients.where((c) => c.customerType == 'vip').length;
  int get inactiveCount => _clients.where((c) => c.status == 'inactive').length;

  List<ClientModel> get todaysBirthdays {
    final now = DateTime.now();
    return _clients.where((c) {
      if (c.birthday == null) return false;
      return c.birthday!.month == now.month && c.birthday!.day == now.day;
    }).toList();
  }

  List<ClientModel> get todaysAnniversaries {
    final now = DateTime.now();
    return _clients.where((c) {
      if (c.anniversary == null) return false;
      return c.anniversary!.month == now.month && c.anniversary!.day == now.day;
    }).toList();
  }

  // ── Load Clients ──────────────────────────────────────────
  Future<void> loadClients() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final data = await ApiService.fetchClients();
      final List<ClientModel> rawClients =
          data.map((j) => ClientModel.fromJson(j)).toList();

      List<dynamic> invoicesData = [];
      try {
        invoicesData = await ApiService.fetchInvoices();
      } catch (_) {}

      if (invoicesData.isNotEmpty) {
        _clients = rawClients.map((client) {
          final String currentPhone = client.phone.trim();
          final String currentName = client.name.trim().toLowerCase();

          double clientSpent = 0.0;
          bool foundInvoice = false;

          for (final inv in invoicesData) {
            if (inv is! Map) continue;
            final map = Map<String, dynamic>.from(inv);
            final cObj = map['client'];
            final cId = map['clientId'] ?? map['client_id'];
            final cPhone = (cObj is Map
                    ? cObj['phone']
                    : map['clientPhone'] ?? map['phone'])
                ?.toString()
                .trim();
            final cName = (cObj is Map ? cObj['name'] : map['clientName'])
                ?.toString()
                .trim()
                .toLowerCase();

            bool isMatch = false;
            if (cObj is String && cObj == client.id) {
              isMatch = true;
            } else if (cObj is Map &&
                (cObj['_id'] == client.id || cObj['id'] == client.id)) {
              isMatch = true;
            } else if (cId is String && cId == client.id) {
              isMatch = true;
            } else if (cId is Map &&
                (cId['_id'] == client.id || cId['id'] == client.id)) {
              isMatch = true;
            } else if (currentPhone.isNotEmpty &&
                cPhone != null &&
                cPhone.isNotEmpty) {
              final cleanCurrent = currentPhone.replaceAll(RegExp(r'\D'), '');
              final cleanCPhone = cPhone.replaceAll(RegExp(r'\D'), '');
              if (cleanCurrent.isNotEmpty && cleanCurrent == cleanCPhone) {
                isMatch = true;
              }
            } else if (currentName.isNotEmpty &&
                cName != null &&
                cName.isNotEmpty &&
                currentName == cName) {
              isMatch = true;
            }

            if (isMatch) {
              foundInvoice = true;
              final amt =
                  map['total'] ?? map['totalAmount'] ?? map['amount'] ?? 0;
              if (amt is num) {
                clientSpent += amt.toDouble();
              } else if (amt is String) {
                clientSpent += double.tryParse(amt) ?? 0.0;
              }
            }
          }

          if (foundInvoice) {
            return client.copyWith(totalSpent: clientSpent);
          }
          return client;
        }).toList();
      } else {
        _clients = rawClients;
      }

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
    String assignedTo = '',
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
      assignedTo: assignedTo.isEmpty ? null : assignedTo,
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

  // ── Update Client ─────────────────────────────────────────
  Future<void> updateClient({
    required String id,
    required String name,
    required String phone,
    String email = '',
    String customerType = 'new',
    String skinType = '',
    String hairType = '',
    String referredBy = '',
    String assignedTo = '',
    DateTime? birthday,
    DateTime? anniversary,
    String notes = '',
  }) async {
    final updatedClient = ClientModel(
      id: id,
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
      assignedTo: assignedTo.isEmpty ? null : assignedTo,
      notes: notes,
      birthday: birthday,
      anniversary: anniversary,
    );

    try {
      await ApiService.updateClient(id, updatedClient.toJson());
      await loadClients();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  // ── Delete Client ─────────────────────────────────────────
  Future<void> deleteClient(String id) async {
    try {
      await ApiService.deleteClient(id);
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