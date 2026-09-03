import 'package:flutter/material.dart';
import 'package:salon_app/services/api_services.dart';

class StaffController extends ChangeNotifier {
  List<Map<String, dynamic>> _employees = [];
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get employees => _employees;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchEmployees() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final res = await ApiService.fetchEmployees();
      _employees = res.map((e) => Map<String, dynamic>.from(e)).toList();
    } catch (e) {
      _error = e.toString().replaceFirst("Exception: ", "");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addEmployee(Map<String, dynamic> body) async {
    _error = null;
    try {
      await ApiService.addEmployee(body);
      await fetchEmployees();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst("Exception: ", "");
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateEmployee(String id, Map<String, dynamic> body) async {
    _error = null;
    try {
      await ApiService.updateEmployee(id, body);
      await fetchEmployees();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst("Exception: ", "");
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteEmployee(String id) async {
    _error = null;
    try {
      await ApiService.deleteEmployee(id);
      await fetchEmployees();
      return true;
    } catch (e) {
      _error = e.toString().replaceFirst("Exception: ", "");
      notifyListeners();
      return false;
    }
  }
}
