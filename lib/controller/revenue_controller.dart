import 'package:flutter/foundation.dart';
import 'package:salon_app/model/revenue_model.dart';
import 'package:salon_app/services/api_services.dart';



class RevenueController extends ChangeNotifier {
  final ApiService _service;

  RevenueController({ApiService? service})
      : _service = service ?? ApiService();

  List<PaymentModel> _payments = [];
  bool _isLoading = false;
  String? _error;

  List<PaymentModel> get payments => List.unmodifiable(_payments);
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchPayments() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _payments = await _service.getPayments();
    } catch (e) {
      _error = e.toString();
      _payments = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() => fetchPayments();
}