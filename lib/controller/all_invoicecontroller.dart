import 'package:flutter/material.dart';
import 'package:salon_app/model/all_invoice_model.dart';
import 'package:salon_app/services/api_services.dart';

class InvoiceController extends ChangeNotifier {
  // STATE
  List<InvoiceModel> _allInvoices = [];
  List<InvoiceModel> _filteredInvoices = [];
  bool _isLoading = false;
  String? _error;

  // FILTERS
  String _statusFilter = 'All Status';
  String _clientFilter = 'All Clients';
  String _dateFilter = 'All Dates';
  String _monthFilter = 'All Months';
  String _yearFilter = 'All Years';
  DateTimeRange? _customDateRange;

  // GETTERS
  List<InvoiceModel> get invoices => _filteredInvoices;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get statusFilter => _statusFilter;
  String get clientFilter => _clientFilter;
  String get dateFilter => _dateFilter;
  String get monthFilter => _monthFilter;
  String get yearFilter => _yearFilter;
  DateTimeRange? get customDateRange => _customDateRange;

  static const List<String> monthNames = [
    'All Months', 'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];

  static const List<String> yearNames = [
    'All Years', '2024', '2025', '2026', '2027'
  ];

  // COUNTS
  int get totalCount => _allInvoices.length;
  int get paidCount =>
      _allInvoices.where((inv) => inv.paymentStatus.toLowerCase() == 'paid').length;
  int get pendingCount =>
      _allInvoices.where((inv) => inv.paymentStatus.toLowerCase() == 'pending').length;
  int get partialCount =>
      _allInvoices.where((inv) => inv.paymentStatus.toLowerCase() == 'partial').length;

  // UNIQUE CLIENTS FOR DROPDOWN
  List<Map<String, String>> get uniqueClients {
    final seen = <String>{};
    final result = <Map<String, String>>[];

    for (final invoice in _allInvoices) {
      if (invoice.client.id.isNotEmpty && !seen.contains(invoice.client.id)) {
        seen.add(invoice.client.id);
        result.add({
          'id': invoice.client.id,
          'name': invoice.client.name,
        });
      }
    }
    return result;
  }

  // FETCH INVOICES
  Future<void> fetchInvoices() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final List<dynamic> data = await ApiService.fetchInvoices();
      _allInvoices = data.map((json) => InvoiceModel.fromJson(json)).toList();
      _applyFilters();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // CREATE INVOICE
  Future<void> createInvoice({required Map<String, dynamic> body}) async {
    try {
      final response = await ApiService.createInvoice(body);
      final newInvoice = InvoiceModel.fromJson(response);
      _allInvoices.insert(0, newInvoice);
      _applyFilters();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  // DELETE INVOICE
  Future<void> deleteInvoice(String invoiceId) async {
    try {
      await ApiService.deleteInvoice(invoiceId);
      _allInvoices = _allInvoices.where((inv) => inv.id != invoiceId).toList();
      _applyFilters();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  // UPDATE PAYMENT
  Future<void> updatePayment({
    required String invoiceId,
    required double amountPaid,
    required String paymentStatus,
  }) async {
    try {
      await ApiService.updateInvoicePayment(
        invoiceId: invoiceId,
        body: {
          'amountPaid': amountPaid,
          'paymentStatus': paymentStatus,
        },
      );
      await fetchInvoices();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  void addInvoice(InvoiceModel invoice) {
    _allInvoices = [invoice, ..._allInvoices];
    _applyFilters();
  }

  // SETTERS FOR FILTERS
  void setStatusFilter(String status) {
    _statusFilter = status;
    _applyFilters();
  }

  void setClientFilter(String clientId) {
    _clientFilter = clientId;
    _applyFilters();
  }

  void setDateFilter(String filter) {
    _dateFilter = filter;
    if (filter != 'Custom') _customDateRange = null;
    _applyFilters();
  }

  void setMonthFilter(String month) {
    _monthFilter = month;
    _applyFilters();
  }

  void setYearFilter(String year) {
    _yearFilter = year;
    _applyFilters();
  }

  void setCustomDateRange(DateTimeRange range) {
    _customDateRange = range;
    _dateFilter = 'Custom';
    _applyFilters();
  }

  Future<void> refresh() async => fetchInvoices();

  // APPLY ALL FILTERS
  void _applyFilters() {
    var list = List<InvoiceModel>.from(_allInvoices);

    // 1. STATUS FILTER
    if (_statusFilter != 'All Status') {
      final status = _statusFilter.toLowerCase();
      list = list
          .where((inv) => inv.paymentStatus.toLowerCase() == status)
          .toList();
    }

    // 2. CLIENT FILTER
    if (_clientFilter != 'All Clients') {
      list = list.where((inv) => inv.client.id == _clientFilter).toList();
    }

    // 3. DATE FILTER
    if (_dateFilter == 'Custom' && _customDateRange != null) {
      list = list.where((inv) {
        final d = inv.createdAt.toLocal();
        return d.isAfter(_customDateRange!.start.subtract(const Duration(days: 1))) &&
               d.isBefore(_customDateRange!.end.add(const Duration(days: 1)));
      }).toList();
    } else if (_dateFilter != 'All Dates') {
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      list = list.where((inv) {
        final invDate = inv.createdAt.toLocal();
        if (_dateFilter == 'Today') {
          return invDate.year == now.year &&
              invDate.month == now.month &&
              invDate.day == now.day;
        } else if (_dateFilter == 'This Week') {
          final weekAgo = today.subtract(const Duration(days: 7));
          return invDate.isAfter(weekAgo);
        } else if (_dateFilter == 'This Month') {
          return invDate.year == now.year && invDate.month == now.month;
        } else if (_dateFilter == 'This Year') {
          return invDate.year == now.year;
        }
        return true;
      }).toList();
    }

    // 4. MONTH FILTER
    if (_monthFilter != 'All Months') {
      final monthIndex = monthNames.indexOf(_monthFilter);
      if (monthIndex > 0) {
        list = list.where((inv) => inv.createdAt.toLocal().month == monthIndex).toList();
      }
    }

    // 5. YEAR FILTER
    if (_yearFilter != 'All Years') {
      final yr = int.tryParse(_yearFilter);
      if (yr != null) {
        list = list.where((inv) => inv.createdAt.toLocal().year == yr).toList();
      }
    }

    _filteredInvoices = list;
    notifyListeners();
  }
}