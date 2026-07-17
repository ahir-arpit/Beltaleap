import 'package:flutter/material.dart';
import 'package:salon_app/services/api_services.dart';
import '../model/working_model.dart';


class WorkingHoursController extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  
  BusinessResponse? businessData;
  bool isLoading = true;
  bool isSaving = false;

  // 1. GET Request
  Future<void> fetchBusinessData() async {
    isLoading = true;
    notifyListeners(); // UI को लोडिंग दिखाने के लिए
    
    try {
      final data = await _apiService.getBusinessDetails();
      businessData = data;
      isLoading = false;
    } catch (e) {
      _loadMockDataFallback();
    }
    notifyListeners(); // डेटा लोड होने के बाद UI अपडेट करने के लिए
  }

  // 2. PUT Request
  Future<bool> saveBusinessData() async {
    if (businessData == null) return false;

    isSaving = true;
    notifyListeners();

    final token = "YOUR_TOKEN";

final success = await _apiService.updateBusinessDetails(
  businessData!,
  token,
);
    
    isSaving = false;
    notifyListeners();
    return success;
  }

  // Fallback Mock Data (अगर API फेल हो तो स्क्रीन खाली न रहे)
  void _loadMockDataFallback() {
    final Map<String, BusinessHourDay> mockHours = {
      "monday": BusinessHourDay(closed: false, open: "09:00", close: "17:00"),
      "tuesday": BusinessHourDay(closed: false, open: "09:00", close: "17:00"),
      "wednesday": BusinessHourDay(closed: false, open: "09:00", close: "17:00"),
      "thursday": BusinessHourDay(closed: false, open: "09:00", close: "17:00"),
      "friday": BusinessHourDay(closed: false, open: "09:00", close: "17:00"),
      "saturday": BusinessHourDay(closed: false, open: "03:14", close: "08:00"),
      "sunday": BusinessHourDay(closed: true, open: "09:00", close: "17:00"),
    };

    businessData = BusinessResponse(
      id: "6a2a98d4e4860f2fa87c9cd8",
      businessName: "np",
      businessContact: BusinessContact(phone: "9080607030", email: "np@gmail.com", website: ""),
      address: Address(street: "", city: "", state: "", zipCode: "", country: "India"),
      businessHours: mockHours,
      socialMedia: SocialMedia(facebook: "", instagram: "", twitter: "", linkedin: ""),
      owner: Owner(id: "6a2a98d3e4860f2fa87c9cd7", name: "narsiha", email: "np@gmail.com", phone: "9080607030"),
      isActive: true,
      createdAt: "2026-06-11T11:15:32.510Z",
      updatedAt: "2026-06-12T12:48:25.829Z",
      v: 0,
    );
    isLoading = false;
  }
}