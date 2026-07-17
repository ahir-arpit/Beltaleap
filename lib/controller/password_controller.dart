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

    try {

      print("Inside Controller");

      isLoading = true;
      errorMessage = null;

      notifyListeners();

      final model = UpdatePasswordModel(
        currentPassword: currentPassword,
        newPassword: newPassword,
        confirmPassword: confirmPassword,
      );

      final response = await ApiService.updatePassword(model);

      print("Response: $response");

      successMessage = response["message"];

    } catch (e) {

      print("ERROR: $e");

      errorMessage = e.toString();

    } finally {

      isLoading = false;
      notifyListeners();
    }
  }
}