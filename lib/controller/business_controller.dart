import 'package:flutter/material.dart';
import 'package:salon_app/services/api_services.dart';
import '../model/business_model.dart';


class BusinessController extends ChangeNotifier {
  BusinessModel? _businessModel;
  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;
  String? _successMessage;
  
  // Getters
  BusinessModel? get businessModel => _businessModel;
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  
  String get businessName => _businessModel?.businessName ?? '';
  String get businessPhone =>
      _businessModel?.businessContact?.phone ?? _businessModel?.owner?.phone ?? '';
  String get businessEmail =>
      _businessModel?.businessContact?.email ?? _businessModel?.owner?.email ?? '';
  
  String get fullAddress {
    final address = _businessModel?.address;
    if (address == null) return '';
    final parts = [
      address.street,
      address.city,
      address.state,
      address.zipCode,
      address.country,
    ].where((part) => part != null && part.isNotEmpty).toList();
    return parts.isNotEmpty ? parts.join(', ') : '';
  }
  
  // Fetch Business Profile
  Future<void> getBusinessProfile() async {
    _setLoading(true);
    _clearMessages();
    
    try {
      final business = await ApiService.getBusinessProfile();
      if (business != null) {
        _businessModel = business;
      } else {
        _errorMessage = 'Failed to load business profile';
      }
    } catch (e) {
      _errorMessage = e.toString();
    }
    
    _setLoading(false);
  }
  
  // Update Business Profile
  Future<bool> updateBusinessProfile(BusinessModel business) async {
  _setSaving(true);

  try {
    print("UPDATE STARTED");

    final success = await ApiService.updateBusinessProfile(business);

    print("API RESULT : $success");

    if (success) {
      _businessModel = business;
      _successMessage = "Updated Successfully";
      return true;
    } else {
      _errorMessage = "Update Failed";
      return false;
    }
  } catch (e) {
    print(e);
    _errorMessage = e.toString();
    return false;
  } finally {
    _setSaving(false);
  }
}
  
  // Refresh Profile
  Future<void> refreshProfile() async {
    await getBusinessProfile();
  }
  
  // Clear Messages
  void clearMessages() {
    _clearMessages();
    notifyListeners();
  }
  
  void _clearMessages() {
    _errorMessage = null;
    _successMessage = null;
  }
  
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  
  void _setSaving(bool saving) {
    _isSaving = saving;
    notifyListeners();
  }
}