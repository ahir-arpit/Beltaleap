import 'package:flutter/material.dart';
import 'package:salon_app/services/api_services.dart';
import '../model/working_model.dart';

class WorkingHoursController extends ChangeNotifier {
  BusinessResponse? businessData;
  bool isLoading = true;
  bool isSaving = false;
  String? errorMessage;

  // 1. GET Request
  Future<void> fetchBusinessData() async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final data = await ApiService.getBusinessDetails();
      businessData = data;
      isLoading = false;
    } catch (e) {
      businessData = null;
      errorMessage = e.toString().replaceFirst('Exception: ', '');
      isLoading = false;
    }
    notifyListeners();
  }

  void toggleClosed(String dayKey) {
    if (businessData == null) return;
    final dayData = businessData!.businessHours[dayKey.toLowerCase()];
    if (dayData != null) {
      dayData.closed = !dayData.closed;
      if (!dayData.closed) {
        if (dayData.open.trim().isEmpty) dayData.open = '09:00';
        if (dayData.close.trim().isEmpty) dayData.close = '18:00';
      }
      notifyListeners();
    }
  }

  void updateTimes(String dayKey, {String? open, String? close}) {
    if (businessData == null) return;
    final dayData = businessData!.businessHours[dayKey.toLowerCase()];
    if (dayData != null) {
      if (open != null) dayData.open = open;
      if (close != null) dayData.close = close;
      notifyListeners();
    }
  }

  // 2. PUT Request
  Future<bool> saveBusinessData() async {
    if (businessData == null) return false;

    isSaving = true;
    notifyListeners();

    final success = await ApiService.updateBusinessDetails(businessData!);
    await fetchBusinessData();

    isSaving = false;
    notifyListeners();
    return success;
  }
}
