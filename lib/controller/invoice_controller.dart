import 'package:flutter/material.dart';
import 'package:salon_app/model/all_invoice_model.dart';
import 'package:salon_app/model/booking_model.dart';
import 'package:salon_app/services/api_services.dart';

class BillInvoicesController extends ChangeNotifier {

  List<ClientModel> _clients = [];
  List<InvoiceModel> _invoices = [];

  List<ClientModel> get clients => _clients;
  List<InvoiceModel> get invoices => _invoices;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // ---------- STATUS FILTER ----------
  final List<String> statusFilters = [
    'All',
    'paid',
    'pending',
    'partial',
  ];

  String _selectedStatus = 'All';
  String get selectedStatus => _selectedStatus;

  void selectStatus(String status) {
    _selectedStatus = status;
    notifyListeners();
  }

  // ---------- CLIENT DROPDOWN ----------
  bool _isClientDropdownOpen = false;
  bool get isClientDropdownOpen => _isClientDropdownOpen;

  void toggleClientDropdown() {
    _isClientDropdownOpen = !_isClientDropdownOpen;
    notifyListeners();
  }

  // ---------- SELECTED CLIENT ----------
  String _selectedClient = 'All Clients';
  String get selectedClient => _selectedClient;

  void selectClient(String client) {
    _selectedClient = client;
    _isClientDropdownOpen = false;
    notifyListeners();
  }

  // ---------- INITIALIZATION ----------
  Future<void> init() async {
    _isLoading = true;
    notifyListeners();

    try {
      await Future.wait([
        fetchClients(),
        fetchInvoices(),
      ]);
    } catch (e) {
      print("INIT ERROR: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ---------- API FETCH CALLS ----------
  Future<void> fetchClients() async {
    try {
      final response = await ApiService.fetchClients();

      _clients = response
          .map<ClientModel>((e) => ClientModel.fromJson(e))
          .toList();

      notifyListeners();
    } catch (e) {
      print("CLIENT ERROR: $e");
    }
  }

  Future<void> fetchInvoices() async {
    try {
      final response = await ApiService.fetchInvoices();

      _invoices = response
          .map<InvoiceModel>((e) => InvoiceModel.fromJson(e))
          .toList();

      notifyListeners();
    } catch (e) {
      print("CONTROLLER ERROR: $e");
    }
  }

  List<String> get clientNames =>
      ['All Clients', ..._clients.map((e) => e.name)];

  // ---------- COMBINED FILTER LOGIC ----------
  List<InvoiceModel> get filteredInvoices {
    return _invoices.where((invoice) {
      // 1. Filter by Client Name
      final matchesClient = _selectedClient == 'All Clients' || 
          invoice.client.name == _selectedClient;

      // 2. Filter by Payment Status
     final matchesStatus =
        _selectedStatus == 'All' ||
        invoice.paymentStatus.toLowerCase() ==
            _selectedStatus.toLowerCase();


      return matchesClient && matchesStatus;
    }).toList();
  }
}