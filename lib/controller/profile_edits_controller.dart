import 'package:flutter/material.dart';
import 'package:salon_app/model/user_edits.dart';
import 'package:salon_app/services/api_services.dart';

class UserProfileController extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  UserProfileModel? _profile;
  bool _isLoading = false;
  String? _errorMessage;

  UserProfileModel? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // Set profile manually (used from initState with local/mock data)
  void setProfile(UserProfileModel profile) {
    _profile = profile;
    notifyListeners();
  }

  // PUT — update profile on server
  Future<bool> updateProfile(UserProfileModel updatedProfile) async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      // 1. Update profile — PUT /api/profile
      final profileSuccess = await _apiService.saveupdateProfile(updatedProfile);
      if (!profileSuccess) {
        _isLoading = false;
        _errorMessage = 'Failed to update profile';
        notifyListeners();
        return false;
      }

      // 2. Fetch current business data — GET /api/auth/my-business
      final businessData = await _apiService.getBusinessDetails();

      // 3. Update business details — PUT /api/auth/business
      // token is handled internally by _headers() inside ApiService
      await _apiService.updateBusinessDetails(businessData, '');

      // 4. Update local state
      _profile = updatedProfile;
      _isLoading = false;
      notifyListeners();

      return true;
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }
}