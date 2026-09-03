import 'package:flutter/material.dart';
import 'package:salon_app/model/updatepassword_model.dart';
import 'package:salon_app/services/api_services.dart';

class UpdatePasswordController extends ChangeNotifier {
  bool isLoading = false;
  String? successMessage;
  String? errorMessage;

  Future<void> updatePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    isLoading = true;
    errorMessage = null;
    successMessage = null;
    notifyListeners();

    try {
      if (currentPassword.isEmpty) {
        throw Exception("Please enter your current password");
      }
      if (newPassword.isEmpty) {
        throw Exception("Please enter a new password");
      }
      if (newPassword.length < 6) {
        throw Exception("Password must be at least 6 characters");
      }
      if (newPassword == currentPassword) {
        throw Exception("New password must be different from current password");
      }
      if (newPassword != confirmPassword) {
        throw Exception("Passwords do not match");
      }

      final model = UpdatePasswordModel(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );

      final response = await ApiService.updatePassword(model);

      if (response != null && response["message"] != null) {
        successMessage = response["message"];
      } else {
        successMessage = "Password updated successfully";
      }
    } catch (e) {
      errorMessage = e.toString().replaceAll("Exception: ", "");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}