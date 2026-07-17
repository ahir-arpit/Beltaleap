import 'package:flutter/material.dart';
import 'package:salon_app/model/user_model.dart';
import 'package:salon_app/services/api_services.dart';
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

  // CLEAR ERROR
  void clearError() {

    _error = null;

    notifyListeners();
  }

  // CHECK SESSION
  Future<void> checkSession() async {

    final prefs =
        await SharedPreferences.getInstance();

    final token =
        prefs.getString('token');

    print("STORED TOKEN : $token");

    _isLoggedIn =
        token != null &&
        token.isNotEmpty;

    notifyListeners();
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
      final prefs =
          await SharedPreferences
              .getInstance();

      await prefs.setString(
        'token',
        token,
      );

      print(
        "LOGIN TOKEN SAVED SUCCESS",
      );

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

        final prefs =
            await SharedPreferences
                .getInstance();

        await prefs.setString(
          'token',
          token,
        );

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

    final prefs =
        await SharedPreferences
            .getInstance();

    // CLEAR TOKEN
    await prefs.remove('token');

    _user = null;

    _isLoggedIn = false;

    notifyListeners();

    print("LOGOUT SUCCESS");
  }
}