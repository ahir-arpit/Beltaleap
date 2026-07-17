import 'package:flutter/foundation.dart';
import 'package:salon_app/model/all_invoice_model.dart';
import 'package:salon_app/services/api_services.dart';

class InvoiceController extends ChangeNotifier {

  // ─────────────────────────────────────────────
  // STATE
  // ─────────────────────────────────────────────

  List<InvoiceModel> _allInvoices = [];

  List<InvoiceModel> _filteredInvoices = [];

  bool _isLoading = false;

  String? _error;

  // FILTERS

  String _statusFilter = 'All Status';

  String _clientFilter = 'All Clients';

  // ─────────────────────────────────────────────
  // GETTERS
  // ─────────────────────────────────────────────

  List<InvoiceModel> get invoices =>
      _filteredInvoices;

  bool get isLoading =>
      _isLoading;

  String? get error =>
      _error;

  String get statusFilter =>
      _statusFilter;

  String get clientFilter =>
      _clientFilter;

  // ─────────────────────────────────────────────
  // COUNTS
  // ─────────────────────────────────────────────

  int get totalCount =>
      _allInvoices.length;

  int get paidCount =>
      _allInvoices
          .where(
            (invoice) =>
                invoice.paymentStatus ==
                'paid',
          )
          .length;

  int get pendingCount =>
      _allInvoices
          .where(
            (invoice) =>
                invoice.paymentStatus ==
                'pending',
          )
          .length;

  int get partialCount =>
      _allInvoices
          .where(
            (invoice) =>
                invoice.paymentStatus ==
                'partial',
          )
          .length;

  // ─────────────────────────────────────────────
  // UNIQUE CLIENTS
  // ─────────────────────────────────────────────

  List<Map<String, String>>
      get uniqueClients {

    final seen = <String>{};

    final result =
        <Map<String, String>>[];

    for (final invoice
        in _allInvoices) {

      if (!seen.contains(
        invoice.client.id,
      )) {

        seen.add(
          invoice.client.id,
        );

        result.add({

          'id':
              invoice.client.id,

          'name':
              invoice.client.name,
        });
      }
    }

    return result;
  }

  // ─────────────────────────────────────────────
  // FETCH INVOICES
  // ─────────────────────────────────────────────

  Future<void> fetchInvoices() async {

    _isLoading = true;

    _error = null;

    notifyListeners();

    try {

      // ✅ API CALL

      final List<dynamic> data =
          await ApiService
              .fetchInvoices();

      // ✅ JSON → MODEL

      _allInvoices = data
          .map(
            (json) =>
                InvoiceModel
                    .fromJson(json),
          )
          .toList();

      // ✅ APPLY FILTERS

      _applyFilters();

    } catch (e) {

      if (kDebugMode) {

        print(
          "FETCH INVOICE ERROR: $e",
        );
      }

      _error = e
          .toString()
          .replaceFirst(
            'Exception: ',
            '',
          );

    } finally {

      _isLoading = false;

      notifyListeners();
    }
  }

  // ─────────────────────────────────────────────
  // CREATE INVOICE
  // ─────────────────────────────────────────────

  Future<void> createInvoice({

    required Map<String, dynamic>
        body,

  }) async {

    try {

      final response =
          await ApiService
              .createInvoice(body);

      // ✅ OPTIONAL:
      // Add newly created invoice instantly

      final newInvoice =
          InvoiceModel.fromJson(
        response,
      );

      _allInvoices.insert(
        0,
        newInvoice,
      );

      _applyFilters();

    } catch (e) {

      if (kDebugMode) {

        print(
          "CREATE INVOICE ERROR: $e",
        );
      }

      _error = e
          .toString()
          .replaceFirst(
            'Exception: ',
            '',
          );

      notifyListeners();

      rethrow;
    }
  }

  // ─────────────────────────────────────────────
  // DELETE INVOICE
  // ─────────────────────────────────────────────

  Future<void> deleteInvoice(
    String invoiceId,
  ) async {

    try {

      // ✅ API CALL

      await ApiService
          .deleteInvoice(
        invoiceId,
      );

      // ✅ REMOVE LOCALLY

      _allInvoices =
          _allInvoices.where(

        (invoice) =>
            invoice.id != invoiceId,

      ).toList();

      _applyFilters();

    } catch (e) {

      if (kDebugMode) {

        print(
          "DELETE INVOICE ERROR: $e",
        );
      }

      _error = e
          .toString()
          .replaceFirst(
            'Exception: ',
            '',
          );

      notifyListeners();

      rethrow;
    }
  }

  // ─────────────────────────────────────────────
  // UPDATE PAYMENT
  // ─────────────────────────────────────────────

  Future<void> updatePayment({

    required String invoiceId,

    required double amountPaid,

    required String paymentStatus,

  }) async {

    try {

      // ✅ API CALL

      await ApiService
          .updateInvoicePayment(

        invoiceId: invoiceId,

        body: {

          'amountPaid':
              amountPaid,

          'paymentStatus':
              paymentStatus,
        },
      );

      // ✅ REFRESH LIST

      await fetchInvoices();

    } catch (e) {

      if (kDebugMode) {

        print(
          "UPDATE PAYMENT ERROR: $e",
        );
      }

      _error = e
          .toString()
          .replaceFirst(
            'Exception: ',
            '',
          );

      notifyListeners();

      rethrow;
    }
  }

  // ─────────────────────────────────────────────
  // ADD INVOICE
  // ─────────────────────────────────────────────

  void addInvoice(
    InvoiceModel invoice,
  ) {

    _allInvoices = [

      invoice,

      ..._allInvoices,
    ];

    _applyFilters();
  }

  // ─────────────────────────────────────────────
  // STATUS FILTER
  // ─────────────────────────────────────────────

  void setStatusFilter(
    String status,
  ) {

    _statusFilter = status;

    _applyFilters();

    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // CLIENT FILTER
  // ─────────────────────────────────────────────

  void setClientFilter(
    String clientId,
  ) {

    _clientFilter = clientId;

    _applyFilters();

    notifyListeners();
  }

  // ─────────────────────────────────────────────
  // REFRESH
  // ─────────────────────────────────────────────

  Future<void> refresh() async {

    await fetchInvoices();
  }

  // ─────────────────────────────────────────────
  // APPLY FILTERS
  // ─────────────────────────────────────────────

  void _applyFilters() {

    var list =
        List<InvoiceModel>.from(
      _allInvoices,
    );

    // ✅ STATUS FILTER

    if (_statusFilter !=
        'All Status') {

      final status =
          _statusFilter
              .toLowerCase();

      list = list.where(

        (invoice) {

          return invoice
                  .paymentStatus ==
              status;
        },

      ).toList();
    }

    // ✅ CLIENT FILTER

    if (_clientFilter !=
        'All Clients') {

      list = list.where(

        (invoice) {

          return invoice
                  .client.id ==
              _clientFilter;
        },

      ).toList();
    }

    // ✅ UPDATE LIST

    _filteredInvoices = list;

    notifyListeners();
  }
}