import 'package:flutter/material.dart';
import 'package:salon_app/model/user_model.dart';
import 'package:salon_app/services/api_services.dart';
import 'package:salon_app/services/token_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthController extends ChangeNotifier {

  UserModel? _user;

  bool _isLoading = false;
  String? _error;
  bool _isLoggedIn = false;

  // GETTERS
  UserModel? get user => _user;

  bool get isLoading => _isLoading;

  String? get error => _error;

  bool get isLoggedIn => _isLoggedIn;

  bool get isOwner => _user?.isOwner ?? false;
  bool get isManager => _user?.isManager ?? false;
  bool get isStaff => _user?.isStaff ?? false;
  bool get isAdmin => _user?.isAdmin ?? false;
  bool get isSalesperson => _user?.isSalesperson ?? false;
  bool get isCompanyAgent => _user?.isCompanyAgent ?? false;
  bool get isSupportTeam => _user?.isSupportTeam ?? false;

  bool hasPermission(String permission) {
    if (_user == null) return false;
    return _user!.hasPermission(permission);
  }

  bool canAccess(String permission, {String? adminControl}) {
    if (_user == null) return false;
    return _user!.canAccess(permission, adminControl: adminControl);
  }

  bool hasAdminControl(String adminControlKey) {
    if (_user == null) return false;
    return _user!.isAdminControlEnabled(adminControlKey);
  }

  // FETCH CURRENT USER (/api/auth/me)
  Future<void> fetchCurrentUser() async {
    try {
      final data = await ApiService.getProfile();
      if (data != null) {
        final userData = data['user'] ?? data['data'] ?? data;
        if (userData is Map<String, dynamic>) {
          _user = UserModel.fromJson(userData);
          _isLoggedIn = true;
          final prefs = await SharedPreferences.getInstance();
          if (_user!.name.isNotEmpty) {
            await prefs.setString('cached_user_name', _user!.name);
          }
          if (_user!.salonName.isNotEmpty) {
            await prefs.setString('cached_salon_name', _user!.salonName);
          }
          notifyListeners();
        }
      }
    } catch (e) {
      print("FETCH CURRENT USER ERROR : $e");
    }
  }

  // CLEAR ERROR
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // CHECK SESSION
  Future<void> checkSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = await TokenStorage.getToken();
    final cachedName = prefs.getString('cached_user_name');
    final cachedSalonName = prefs.getString('cached_salon_name');
    print("STORED TOKEN : $token");

    if (token != null && token.isNotEmpty) {
      _isLoggedIn = true;
      if (cachedName != null && cachedName.isNotEmpty && _user == null) {
        _user = UserModel(
          id: '',
          name: cachedName,
          salonName: cachedSalonName ?? '',
          phone: '',
          email: '',
          language: 'en',
          role: 'owner',
        );
        notifyListeners();
      }
      await fetchCurrentUser();
    } else {
      _isLoggedIn = false;
      _user = null;
      notifyListeners();
    }
  }

  // LOGIN
  Future<bool> login({
    required String email,
    required String password,
  }) async {

    _isLoading = true;

    _error = null;

    notifyListeners();

    try {

      final data =
          await ApiService.login(

        email: email,
        password: password,
      );

      // TOKEN
      String? token;

      token =
          data['token']?.toString();

      token ??=
          data['data']?['token']
              ?.toString();

      token ??=
          data['access_token']
              ?.toString();

      print("API TOKEN : $token");

      if (token == null ||
          token.isEmpty) {

        throw Exception(
          "Token not found in response",
        );
      }

      // SAVE TOKEN
      await TokenStorage.saveToken(token);

      print(
        "LOGIN TOKEN SAVED SUCCESS",
      );

      // USER DATA
      final userData =
          data['user'] ??
          data['data'] ??
          data;

      if (userData is Map<String, dynamic>) {
        _user = UserModel.fromJson(userData);
      }

      _isLoggedIn = true;

      // Fetch fresh /api/auth/me permissions & adminControls
      await fetchCurrentUser();

      return true;

    } catch (e) {

      _error = e.toString();

      print(
        "LOGIN ERROR : $e",
      );

      return false;

    } finally {

      _isLoading = false;

      notifyListeners();
    }
  }

  // SIGNUP
  Future<bool> signup({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String salonName,
  }) async {

    _isLoading = true;

    _error = null;

    notifyListeners();

    try {

      final data =
          await ApiService.signup(

        name: name,
        email: email,
        password: password,
        phone: phone,
        salonName: salonName,
      );

      // TOKEN
      String? token;

      token =
          data['token']?.toString();

      token ??=
          data['data']?['token']
              ?.toString();

      token ??=
          data['access_token']
              ?.toString();

      print(
        "SIGNUP TOKEN : $token",
      );

      // SAVE TOKEN
      if (token != null &&
          token.isNotEmpty) {

        await TokenStorage.saveToken(token);

        print(
          "SIGNUP TOKEN SAVED",
        );
      }

      // USER DATA
      final userData =
          data['user'] ??
          data['data'] ??
          data;

      _user =
          UserModel.fromJson(
            userData,
          );

      _isLoggedIn = true;

      return true;

    } catch (e) {

      _error = e.toString();

      print(
        "SIGNUP ERROR : $e",
      );

      return false;

    } finally {

      _isLoading = false;

      notifyListeners();
    }
  }

  // LOGOUT
  Future<void> logout() async {

    try {

      await ApiService.logout();

    } catch (e) {

      print(e);
    }

    // CLEAR TOKEN
    await TokenStorage.clearToken();
    final prefs =
        await SharedPreferences
            .getInstance();
    await prefs.remove('cached_user_name');

    _user = null;

    _isLoggedIn = false;

    notifyListeners();

    print("LOGOUT SUCCESS");
  }
}