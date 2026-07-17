import 'package:flutter/material.dart';
import 'package:salon_app/model/profile_model.dart';
import 'package:salon_app/services/api_services.dart';

class ProfileController extends ChangeNotifier { 
  bool isLoading = false;
  String? errorMessage;
  ProfileModel? profileModel; // Fixed: Changed from profileModell to profileModel

Future<void> getProfile() async {
  try {
    isLoading = true;
    notifyListeners();

    final response = await ApiService.getProfile();

    print("PROFILE RESPONSE => $response");

    profileModel = ProfileModel.fromJson(response);

    print("NAME : ${profileModel?.name}");
    print("EMAIL : ${profileModel?.email}");
    print("PHONE : ${profileModel?.phone}");
    print("LOCATION : ${profileModel?.location}");

    errorMessage = null;
  } catch (e) {
    errorMessage = e.toString();
  } finally {
    isLoading = false;
    notifyListeners();
  }
}
}