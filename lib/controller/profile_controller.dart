import 'package:flutter/material.dart';
import 'package:salon_app/model/portfolio_model.dart';
import 'package:salon_app/model/profile_model.dart';
import 'package:salon_app/services/api_services.dart';

class ProfileController extends ChangeNotifier { 
  bool isLoading = false;
  String? errorMessage;
  ProfileModel? profileModel;

  List<PortfolioItem> portfolioItems = [];
  bool isPortfolioLoading = false;

  Future<void> getProfile() async {
    try {
      isLoading = true;
      notifyListeners();

      final response = await ApiService.getProfile();
      print("PROFILE RESPONSE => $response");
      profileModel = ProfileModel.fromJson(response);

      errorMessage = null;
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      isLoading = false;
      notifyListeners();
    }

    // Fetch portfolio items concurrently
    fetchPortfolio();
  }

  void updateProfileFromMap(Map<String, dynamic> json) {
    if (profileModel != null) {
      final updatedName = json['name']?.toString() ?? profileModel!.name;
      final updatedPhone = json['phone']?.toString() ?? profileModel!.phone;
      final updatedEmail = json['email']?.toString() ?? profileModel!.email;

      final addressVal = json['address'];
      final addressMap = addressVal is Map<String, dynamic> ? addressVal : null;
      final addressStr = addressVal is String && addressVal.trim().isNotEmpty ? addressVal.trim() : null;

      final updatedCity = addressMap?['city']?.toString() ??
          json['city']?.toString() ??
          json['location']?.toString() ??
          addressStr ??
          profileModel!.city;

      profileModel = ProfileModel(
        id: profileModel!.id,
        name: updatedName,
        email: updatedEmail,
        phone: updatedPhone,
        role: profileModel!.role,
        profileImage: json['profileImage']?.toString() ?? profileModel!.profileImage,
        bannerImage: json['bannerImage']?.toString() ?? profileModel!.bannerImage,
        businessImage: json['businessImage']?.toString() ?? profileModel!.businessImage,
        dateOfBirth: json['dateOfBirth']?.toString() ?? profileModel!.dateOfBirth,
        businessName: json['businessName']?.toString() ?? profileModel!.businessName,
        street: addressMap?['street']?.toString() ?? json['street']?.toString() ?? profileModel!.street,
        city: updatedCity,
        state: addressMap?['state']?.toString() ?? json['state']?.toString() ?? profileModel!.state,
        zipCode: addressMap?['zipCode']?.toString() ?? json['zipCode']?.toString() ?? profileModel!.zipCode,
      );
    } else {
      profileModel = ProfileModel.fromJson(json);
    }
    notifyListeners();
  }

  Future<void> fetchPortfolio({String? category}) async {
    try {
      isPortfolioLoading = true;
      notifyListeners();

      final data = await ApiService.fetchPortfolio(category: category);
      print("PORTFOLIO ITEMS FETCHED => ${data.length}");
      portfolioItems = data
          .map((x) => PortfolioItem.fromJson(Map<String, dynamic>.from(x)))
          .toList();
    } catch (e) {
      print("PORTFOLIO FETCH ERR => $e");
    } finally {
      isPortfolioLoading = false;
      notifyListeners();
    }
  }
}