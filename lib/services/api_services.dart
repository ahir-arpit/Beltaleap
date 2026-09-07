import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:salon_app/model/booking_model.dart';
import 'package:salon_app/model/business_model.dart';
import 'package:salon_app/model/dashboard_model.dart';
import 'package:salon_app/model/revenue_model.dart';
import 'package:salon_app/model/service_model.dart';
import 'package:salon_app/model/updatepassword_model.dart';
import 'package:salon_app/model/user_edits.dart';
import 'package:salon_app/model/user_model.dart';
import 'package:salon_app/model/working_model.dart';
import 'package:salon_app/model/support_ticket_model.dart';
import 'package:salon_app/model/subscription_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:salon_app/utils/api_constants.dart';

class ApiService {
  // ── Shared token getter ───────────────────────────────────
  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // ── Common headers ────────────────────────────────────────
  static Future<Map<String, String>> _headers() async {
    final token = await _getToken();

    print("TOKEN FROM STORAGE: $token");

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // ────────────────────────────────────────────────────────────
  //  SERVICES
  // ────────────────────────────────────────────────────────────

  Future<List<ServiceProductItem>> getServices() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      final response = await http.get(
        Uri.parse(ApiConstants.services.trim()),
        headers: {
          'Authorization': 'Bearer $token',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);

        return data.map((e) => ServiceProductItem.fromJson(e)).toList();
      } else {
        throw Exception('Failed: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<ServiceProductItem> createService({
    required String name,
    required double price,
    required String type,
    required String category,
    String? badge,
    int? durationMinutes,
    String? description,
    File? image,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      var request = http.MultipartRequest(
        'POST',
        Uri.parse(ApiConstants.services.trim()),
      );

      request.headers['Authorization'] = 'Bearer $token';
      request.headers['Accept'] = 'application/json';

      request.fields['name'] = name;
      request.fields['price'] = price.toString();
      request.fields['type'] = type;
      request.fields['category'] = category;

      if (badge != null) request.fields['badge'] = badge;
      if (durationMinutes != null) {
        request.fields['durationMinutes'] = durationMinutes.toString();
      }
      if (description != null) {
        request.fields['description'] = description;
      }

      if (image != null) {
        request.files.add(
          await http.MultipartFile.fromPath('image', image.path),
        );
      }

      final response = await request.send();
      final responseBody = await response.stream.bytesToString();

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = jsonDecode(responseBody);
        return ServiceProductItem.fromJson(data);
      } else {
        throw Exception('Create failed: $responseBody');
      }
    } catch (e) {
      throw Exception('Create Service error: $e');
    }
  }

  Future<void> deleteService(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    final response = await http.delete(
      Uri.parse('${ApiConstants.services}/$id'),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Delete failed');
    }
  }

  // ── LOGIN ─────────────────────────────────────────────────
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final res = await http.post(
      Uri.parse(ApiConstants.login),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    final data = _handleResponse(res);

    print("FULL LOGIN RESPONSE: $data");

    final prefs = await SharedPreferences.getInstance();
    final token = data['token'];
    if (token != null) {
      await prefs.setString('token', token);
    }
    print("LOGIN TOKEN SAVED: $token");

    return data;
  }

  // signup

  // SIGNUP
  static Future<Map<String, dynamic>> signup({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String salonName,
  }) async {
    final res = await http.post(
      Uri.parse(ApiConstants.register),

      headers: {'Content-Type': 'application/json'},

      body: jsonEncode({
        'name': name,
        'email': email,
        'password': password,
        'phone': phone,
        'salonName': salonName,
      }),
    );

    final data = _handleResponse(res);

    print("FULL SIGNUP RESPONSE: $data");

    final prefs = await SharedPreferences.getInstance();

    final token = data['token'];

    if (token != null) {
      await prefs.setString('token', token);
    }

    print("SIGNUP TOKEN SAVED: $token");

    return data;
  }

  /// POST → ApiConstants.logout
  static Future<void> logout() async {
    final res = await http.post(
      Uri.parse(ApiConstants.logout),
      headers: await _headers(),
    );
    _handleResponse(res);
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  // ────────────────────────────────────────────────────────────
  //  DASHBOARD
  // ────────────────────────────────────────────────────────────

  static Future<DashboardModel> fetchDashboardStats() async {
    final res = await http.get(
      Uri.parse(ApiConstants.dashboardStats),
      headers: await _headers(),
    );
    final data = _handleResponse(res);
    return DashboardModel.fromJson(data);
  }

  static Future<Map<String, dynamic>> fetchRevenueData({
    String filter = 'today',
  }) async {
    final res = await http.get(
      Uri.parse(ApiConstants.dashboardRevenue(filter)),
      headers: await _headers(),
    );
    return _handleResponse(res);
  }

  // updated password

  static Future<dynamic> updatePassword(UpdatePasswordModel model) async {
    print("URL: ${ApiConstants.updatePassword}");
    print("BODY: ${jsonEncode(model.toJson())}");

    final res = await http.post(
      Uri.parse(ApiConstants.updatePassword),
      headers: await _headers(),
      body: jsonEncode(model.toJson()),
    );

    print("STATUS CODE: ${res.statusCode}");
    print("RESPONSE BODY: ${res.body}");

    return _handleResponse(res);
  }

  // profile

  static Future<dynamic> getProfile() async {
    try {
      print("URL: ${ApiConstants.profile}");

      final res = await http.get(
        Uri.parse(ApiConstants.profile),
        headers: await _headers(),
      );

      print("STATUS CODE: ${res.statusCode}");
      print("RESPONSE BODY: ${res.body}");

      if (res.statusCode == 200) {
        return _handleResponse(res);
      }
    } catch (e) {
      print("GET PROFILE ERROR: $e");
    }

    // Fallback to myBusiness
    final fallbackRes = await http.get(
      Uri.parse(ApiConstants.myBusiness),
      headers: await _headers(),
    );
    return _handleResponse(fallbackRes);
  }

  // ────────────────────────────────────────────────────────────
  //  BOOKINGS
  // ────────────────────────────────────────────────────────────

  static Future<List<BookingModel>> fetchTodayBookings() async {
    final res = await http.get(
      Uri.parse(ApiConstants.todayBookings),
      headers: await _headers(),
    );
    final List data = _handleResponse(res);
    final allBookings = data.map((j) => BookingModel.fromJson(j)).toList();

    final now = DateTime.now();
    return allBookings.where((b) {
      return b.date.year == now.year &&
          b.date.month == now.month &&
          b.date.day == now.day;
    }).toList();
  }

  // bussiness info (get business)

  Future<BusinessModel?> getBusinessProfile() async {
    try {
      print("URL: ${ApiConstants.myBusiness}");

      final res = await http.get(
        Uri.parse(ApiConstants.myBusiness),
        headers: await _headers(),
      );

      print("STATUS CODE: ${res.statusCode}");
      print("RESPONSE BODY: ${res.body}");

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return BusinessModel.fromJson(data);
      } else {
        throw Exception("Failed to load business profile");
      }
    } catch (e) {
      print("Business Profile Error: $e");
      return null;
    }
  }

  // get business (update business )

  Future<bool> updateBusinessProfile(BusinessModel business) async {
    try {
      final payload = {
        'businessName': business.businessName ?? '',
        'businessContact': {
          'phone': business.businessContact?.phone ?? '',
          'email': business.businessContact?.email ?? '',
        },
        'businessAddress': {
          'street': business.address?.street ?? '',
          'city': business.address?.city ?? '',
          'state': business.address?.state ?? '',
          'zipCode': business.address?.zipCode ?? '',
        },
        'address': {
          'street': business.address?.street ?? '',
          'city': business.address?.city ?? '',
          'state': business.address?.state ?? '',
          'zipCode': business.address?.zipCode ?? '',
        },
        'businessHours': {
          'monday': '',
          'tuesday': '',
          'wednesday': '',
          'thursday': '',
          'friday': '',
          'saturday': '',
          'sunday': '',
        },
      };

      print("UPDATE BUSINESS SETTINGS URL: ${ApiConstants.businessSettings}");
      print("PAYLOAD: ${jsonEncode(payload)}");

      final res = await http.put(
        Uri.parse(ApiConstants.businessSettings),
        headers: await _headers(),
        body: jsonEncode(payload),
      );

      print("STATUS CODE: ${res.statusCode}");
      print("BODY: ${res.body}");

      if (res.statusCode == 200) return true;

      // Fallback to /api/auth/business if 404
      final fallbackRes = await http.put(
        Uri.parse(ApiConstants.business),
        headers: await _headers(),
        body: jsonEncode(payload),
      );

      return fallbackRes.statusCode == 200;
    } catch (e) {
      print("UPDATE BUSINESS ERROR : $e");
      return false;
    }
  }

  // working hour get

  Future<BusinessResponse> getBusinessDetails() async {
    try {
      final response = await http.get(
        Uri.parse(ApiConstants.myBusiness),
        headers: {'Content-Type': 'application/json'},
      );
      if (response.statusCode == 200) {
        return BusinessResponse.fromJson(json.decode(response.body));
      } else {
        throw Exception('Server Error: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('GET Request failed: $e');
    }
  }

  Future<bool> updateBusinessDetails(
    BusinessResponse businessData,
    String token,
  ) async {
    try {
      String formatHourDay(BusinessHourDay? dh) {
        if (dh == null || dh.closed) return 'closed';
        final open = dh.open.isNotEmpty ? dh.open : '09:00';
        final close = dh.close.isNotEmpty ? dh.close : '18:00';
        return '$open-$close';
      }

      final payload = {
        'businessName': businessData.businessName,
        'businessContact': {
          'phone': businessData.businessContact.phone,
          'email': businessData.businessContact.email,
        },
        'businessAddress': {
          'street': businessData.address.street,
          'city': businessData.address.city,
          'state': businessData.address.state,
          'zipCode': businessData.address.zipCode,
        },
        'address': {
          'street': businessData.address.street,
          'city': businessData.address.city,
          'state': businessData.address.state,
          'zipCode': businessData.address.zipCode,
        },
        'businessHours': {
          'monday': formatHourDay(businessData.businessHours['monday']),
          'tuesday': formatHourDay(businessData.businessHours['tuesday']),
          'wednesday': formatHourDay(businessData.businessHours['wednesday']),
          'thursday': formatHourDay(businessData.businessHours['thursday']),
          'friday': formatHourDay(businessData.businessHours['friday']),
          'saturday': formatHourDay(businessData.businessHours['saturday']),
          'sunday': formatHourDay(businessData.businessHours['sunday']),
        },
      };

      print("PUT WORKING HOURS URL: ${ApiConstants.businessSettings}");
      print("PAYLOAD: ${jsonEncode(payload)}");

      final response = await http.put(
        Uri.parse(ApiConstants.businessSettings),
        headers: await _headers(),
        body: jsonEncode(payload),
      );

      print("STATUS CODE: ${response.statusCode}");
      print("RESPONSE BODY: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      }

      final fallbackRes = await http.put(
        Uri.parse(ApiConstants.business),
        headers: await _headers(),
        body: jsonEncode(payload),
      );

      return fallbackRes.statusCode == 200 || fallbackRes.statusCode == 204;
    } catch (e) {
      print("UPDATE BUSINESS DETAILS ERROR: $e");
      return false;
    }
  }
  //  profile update(save changes)

  Future<bool> saveupdateProfile(UserProfileModel profile) async {
    try {
      print("PROFILE UPDATE URL: ${ApiConstants.userprofile}");

      final res = await http.put(
        Uri.parse(ApiConstants.userprofile),
        headers: await _headers(),
        body: jsonEncode(profile.toJson()),
      );

      print("STATUS CODE: ${res.statusCode}");
      print("BODY: ${res.body}");

      return res.statusCode == 200;
    } catch (e) {
      print("PROFILE UPDATE ERROR: $e");
      return false;
    }
  }

  //  portfoieo
  // Future<bool> updatePortfolio(PortfolioModel portfolio) async {
  //   try {
  //     print("PORTFOLIO UPDATE URL: ${ApiConstants.portfolio}");
  //     final res = await http.put(
  //       Uri.parse(ApiConstants.portfolio),
  //       headers: await _headers(),
  //       body: jsonEncode(portfolio.toJson()),
  //     );
  //     print("STATUS CODE: ${res.statusCode}");
  //     print("BODY: ${res.body}");
  //     return res.statusCode == 200;
  //   } catch (e) {
  //     print("PORTFOLIO UPDATE ERROR: $e");
  //     return false;
  //   }
  // }

  // add client
  static Future<Map<String, dynamic>> addClient(
    Map<String, dynamic> body,
  ) async {
    try {
      final res = await http.post(
        Uri.parse(ApiConstants.addClient),
        headers: await _headers(),
        body: jsonEncode(body),
      );
      print("ADD CLIENT STATUS: ${res.statusCode}");
      print("ADD CLIENT BODY: ${res.body}");
      return _handleResponse(res);
    } catch (e) {
      print("ADD CLIENT ERROR: $e");
      rethrow;
    }
  }

  // update client
  static Future<Map<String, dynamic>> updateClient(
    String id,
    Map<String, dynamic> body,
  ) async {
    try {
      final res = await http.put(
        Uri.parse(ApiConstants.updateClient(id)),
        headers: await _headers(),
        body: jsonEncode(body),
      );
      print("UPDATE CLIENT STATUS: ${res.statusCode}");
      print("UPDATE CLIENT BODY: ${res.body}");
      return _handleResponse(res);
    } catch (e) {
      print("UPDATE CLIENT ERROR: $e");
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> deleteClient(String id) async {
    try {
      final res = await http.delete(
        Uri.parse(ApiConstants.updateClient(id)),
        headers: await _headers(),
      );
      return _handleResponse(res);
    } catch (e) {
      print("DELETE CLIENT ERROR: $e");
      rethrow;
    }
  }

  static Future<Map<String, dynamic>> createBooking(
    Map<String, dynamic> body,
  ) async {
    final res = await http.post(
      Uri.parse(ApiConstants.createBooking),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    return _handleResponse(res);
  }

  static Future<void> cancelBooking(String id) async {
    final res = await http.delete(
      Uri.parse(ApiConstants.cancelBooking(id)),
      headers: await _headers(),
    );
    _handleResponse(res);
  }

  // ────────────────────────────────────────────────────────────
  //  CLIENTS
  // ────────────────────────────────────────────────────────────

  static Future<List<dynamic>> fetchClients({String search = ''}) async {
    final uri = Uri.parse(
      ApiConstants.clients,
    ).replace(queryParameters: search.isNotEmpty ? {'search': search} : {});
    final res = await http.get(uri, headers: await _headers());

    print("CLIENT STATUS: ${res.statusCode}");
    print("CLIENT RESPONSE: ${res.body}");
    final data = _handleResponse(res);

    if (data is List) {
      return data;
    }

    return [];
  }

  // ────────────────────────────────────────────────────────────
  //  EMPLOYEES
  // ────────────────────────────────────────────────────────────

  static Future<List<dynamic>> fetchEmployees() async {
    final res = await http.get(
      Uri.parse(ApiConstants.employees),
      headers: await _headers(),
    );
    final data = _handleResponse(res);
    if (data is List) return data;
    if (data is Map && data['employees'] != null) return data['employees'];
    return [];
  }

  static Future<Map<String, dynamic>> addEmployee(
    Map<String, dynamic> body,
  ) async {
    print("ADD EMPLOYEE BODY => ${jsonEncode(body)}");
    final res = await http.post(
      Uri.parse(ApiConstants.employees),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    print("ADD EMPLOYEE STATUS => ${res.statusCode}");
    print("ADD EMPLOYEE RESPONSE => ${res.body}");
    return _handleResponse(res);
  }

  static Future<Map<String, dynamic>> updateEmployee(
    String id,
    Map<String, dynamic> body,
  ) async {
    print("UPDATE EMPLOYEE ID => $id");
    print("UPDATE EMPLOYEE BODY => ${jsonEncode(body)}");
    final res = await http.put(
      Uri.parse('${ApiConstants.employees}/$id'),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    print("UPDATE EMPLOYEE STATUS => ${res.statusCode}");
    print("UPDATE EMPLOYEE RESPONSE => ${res.body}");
    return _handleResponse(res);
  }

  static Future<Map<String, dynamic>> deleteEmployee(String id) async {
    final res = await http.delete(
      Uri.parse('${ApiConstants.employees}/$id'),
      headers: await _headers(),
    );
    return _handleResponse(res);
  }

  // ────────────────────────────────────────────────────────────
  //  REVENUE
  // ────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> fetchMonthlyRevenue({
    required int month,
    required int year,
  }) async {
    final uri = Uri.parse(
      ApiConstants.monthlyRevenue,
    ).replace(queryParameters: {'month': '$month', 'year': '$year'});
    final res = await http.get(uri, headers: await _headers());
    return _handleResponse(res);
  }

  static Future<Map<String, dynamic>> fetchAllRevenue() async {
    final res = await http.get(
      Uri.parse(ApiConstants.revenue),
      headers: await _headers(),
    );
    return _handleResponse(res);
  }

  // ────────────────────────────────────────────────────────────
  //  INVOICES
  // ────────────────────────────────────────────────────────────

  // ────────────────────────────────────────────────────────────
  //  INVOICES
  // ────────────────────────────────────────────────────────────

  /// ✅ FETCH ALL INVOICES
  /// GET : /invoices

  static Future<List<dynamic>> fetchInvoices() async {
    try {
      final res = await http.get(
        Uri.parse(ApiConstants.invoices),

        headers: await _headers(),
      );

      // ✅ DEBUG
      print("FETCH INVOICE STATUS: ${res.statusCode}");
      print("FETCH INVOICE BODY: ${res.body}");

      // ✅ HANDLE RESPONSE
      final data = _handleResponse(res);

      // ✅ IF API RETURNS DIRECT LIST
      if (data is List) {
        return data;
      }

      // ✅ IF API RETURNS:
      // { "invoices": [] }

      if (data['invoices'] != null) {
        return data['invoices'];
      }

      // ✅ IF API RETURNS:
      // { "data": [] }

      if (data['data'] != null) {
        return data['data'];
      }

      return [];
    } catch (e) {
      print("FETCH INVOICE ERROR: $e");

      rethrow;
    }
  }

  /// ✅ CREATE INVOICE
  /// POST : /invoices

  static Future<Map<String, dynamic>> createInvoice(
    Map<String, dynamic> body,
  ) async {
    try {
      final res = await http.post(
        Uri.parse(ApiConstants.createInvoice),

        headers: await _headers(),

        body: jsonEncode(body),
      );

      print("CREATE INVOICE STATUS: ${res.statusCode}");
      print("CREATE INVOICE BODY: ${res.body}");

      return _handleResponse(res);
    } catch (e) {
      print("CREATE INVOICE ERROR: $e");

      rethrow;
    }
  }

  /// ✅ DELETE INVOICE
  /// DELETE : /invoices/:id

  static Future<void> deleteInvoice(String invoiceId) async {
    try {
      final res = await http.delete(
        Uri.parse("${ApiConstants.invoices}/$invoiceId"),

        headers: await _headers(),
      );

      print("DELETE INVOICE STATUS: ${res.statusCode}");
      print("DELETE INVOICE BODY: ${res.body}");

      _handleResponse(res);
    } catch (e) {
      print("DELETE INVOICE ERROR: $e");

      rethrow;
    }
  }

  /// ✅ UPDATE PAYMENT
  /// PATCH : /invoices/:id/payment

  static Future<Map<String, dynamic>> updateInvoicePayment({
    required String invoiceId,

    required Map<String, dynamic> body,
  }) async {
    try {
      final res = await http.patch(
        Uri.parse("${ApiConstants.invoices}/$invoiceId/payment"),

        headers: await _headers(),

        body: jsonEncode(body),
      );

      print("UPDATE PAYMENT STATUS: ${res.statusCode}");

      print("UPDATE PAYMENT BODY: ${res.body}");

      return _handleResponse(res);
    } catch (e) {
      print("UPDATE PAYMENT ERROR: $e");

      rethrow;
    }
  }

  /// ✅ GET INVOICES BY CLIENT
  /// GET : /invoices/client/:clientId
  static Future<List<dynamic>> fetchInvoicesByClient(String clientId) async {
    try {
      final res = await http.get(
        Uri.parse(ApiConstants.clientInvoices(clientId)),
        headers: await _headers(),
      );

      print("FETCH CLIENT INVOICES STATUS: ${res.statusCode}");
      print("FETCH CLIENT INVOICES BODY: ${res.body}");

      final data = _handleResponse(res);

      if (data is List) {
        return data;
      }
      if (data is Map) {
        final items =
            data['invoices'] ?? data['data'] ?? data['items'] ?? data['docs'];
        if (items is List) return items;
      }
      return [];
    } catch (e) {
      print("FETCH CLIENT INVOICES ERROR: $e");
      rethrow;
    }
  }

  /// ✅ RECORD PARTIAL PAYMENT
  /// POST : /invoices/:id/partial-payment
  static Future<Map<String, dynamic>> recordPartialPayment({
    required String invoiceId,
    required double amount,
    required String paymentMethod,
    String? notes,
  }) async {
    try {
      final body = {
        'amount': amount,
        'paymentMethod': paymentMethod.toLowerCase(),
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      };

      final res = await http.post(
        Uri.parse(ApiConstants.recordPartialPayment(invoiceId)),
        headers: await _headers(),
        body: jsonEncode(body),
      );

      print("RECORD PARTIAL PAYMENT STATUS: ${res.statusCode}");
      print("RECORD PARTIAL PAYMENT BODY: ${res.body}");

      final data = _handleResponse(res);
      if (data is Map<String, dynamic>) {
        return data;
      }
      return {'message': 'Partial payment recorded successfully'};
    } catch (e) {
      print("RECORD PARTIAL PAYMENT ERROR: $e");
      rethrow;
    }
  }

  //  revenue card

  Future<List<PaymentModel>> getPayments() async {
    final uri = Uri.parse(ApiConstants.baseUrl + ApiConstants.revenue);

    final response = await http.get(uri, headers: await _headers());

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => PaymentModel.fromJson(json)).toList();
    } else {
      throw Exception(
        'Failed to load payments (${response.statusCode}): ${response.body}',
      );
    }
  }

  /// ✅ GET SINGLE INVOICE
  /// GET : /invoices/:id

  static Future<Map<String, dynamic>> fetchSingleInvoice(
    String invoiceId,
  ) async {
    try {
      final res = await http.get(
        Uri.parse("${ApiConstants.invoices}/$invoiceId"),

        headers: await _headers(),
      );

      print("SINGLE INVOICE STATUS: ${res.statusCode}");
      print("SINGLE INVOICE BODY: ${res.body}");

      return _handleResponse(res);
    } catch (e) {
      print("FETCH SINGLE INVOICE ERROR: $e");

      rethrow;
    }
  }

  // ────────────────────────────────────────────────────────────
  //  PROFILE
  // ────────────────────────────────────────────────────────────

  static Future<UserModel> fetchProfile() async {
    final res = await http.get(
      Uri.parse(ApiConstants.profile),
      headers: await _headers(),
    );
    final data = _handleResponse(res);

    print("PROFILE RESPONSE: $data");

    if (data is List && data.isNotEmpty) {
      return UserModel.fromJson(data[0]);
    }

    return UserModel.fromJson(data);
  }

  static Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> body,
  ) async {
    final res = await http.put(
      Uri.parse(ApiConstants.userprofile),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    return _handleResponse(res);
  }

  // ────────────────────────────────────────────────────────────
  //  NOTIFICATIONS
  // ────────────────────────────────────────────────────────────

  static Future<List<dynamic>> fetchNotifications() async {
    final res = await http.get(
      Uri.parse(ApiConstants.notifications),
      headers: await _headers(),
    );
    return _handleResponse(res);
  }

  // ────────────────────────────────────────────────────────────
  //  AI CHAT
  // ────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> sendAiChatMessage(String message) async {
    final res = await http.post(
      Uri.parse(ApiConstants.aiChat),
      headers: await _headers(),
      body: jsonEncode({'message': message}),
    );
    return _handleResponse(res);
  }

  static Future<List<dynamic>> fetchAiChatHistory() async {
    try {
      final res = await http.get(
        Uri.parse(ApiConstants.aiChat),
        headers: await _headers(),
      );
      final data = _handleResponse(res);
      if (data is List) return data;
      if (data is Map && data['history'] is List)
        return data['history'] as List;
      if (data is Map && data['messages'] is List)
        return data['messages'] as List;
      if (data is Map && data['data'] is List) return data['data'] as List;
      return [];
    } catch (e) {
      debugPrint("FETCH AI CHAT HISTORY ERROR => $e");
      return [];
    }
  }

  // ────────────────────────────────────────────────────────────
  //  PORTFOLIO
  // ────────────────────────────────────────────────────────────

  static Future<List<dynamic>> fetchPortfolio({String? category}) async {
    final url = category != null && category.isNotEmpty && category != 'All'
        ? '${ApiConstants.portfolio}?category=$category'
        : ApiConstants.portfolio;
    final res = await http.get(Uri.parse(url), headers: await _headers());
    final data = _handleResponse(res);
    if (data is List) return data;
    if (data is Map && data['items'] is List) return data['items'] as List;
    return [];
  }

  // ────────────────────────────────────────────────────────────
  //  REVIEWS API
  // ────────────────────────────────────────────────────────────

  static Future<List<dynamic>> fetchReviews() async {
    final res = await http.get(
      Uri.parse(ApiConstants.reviews),
      headers: await _headers(),
    );
    final data = _handleResponse(res);
    if (data is List) {
      return data;
    } else if (data is Map && data.containsKey('reviews')) {
      return data['reviews'] as List<dynamic>;
    }
    return [];
  }

  static Future<Map<String, dynamic>> updateReview({
    required String reviewId,
    int? rating,
    String? comment,
  }) async {
    final body = <String, dynamic>{};
    if (rating != null) body['rating'] = rating;
    if (comment != null) body['comment'] = comment;

    final res = await http.put(
      Uri.parse(ApiConstants.reviewDetail(reviewId)),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    return _handleResponse(res);
  }

  static Future<void> deleteReview(String reviewId) async {
    final res = await http.delete(
      Uri.parse(ApiConstants.reviewDetail(reviewId)),
      headers: await _headers(),
    );
    _handleResponse(res);
  }

  // ── Support Tickets ──────────────────────────────────────
  Future<List<SupportTicket>> getSupportTickets({String? status}) async {
    try {
      String url = ApiConstants.supportTickets;
      if (status != null &&
          status.isNotEmpty &&
          status.toLowerCase() != 'all') {
        url = '$url?status=${status.toLowerCase()}';
      }
      final res = await http.get(Uri.parse(url), headers: await _headers());
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => SupportTicket.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print("GET SUPPORT TICKETS ERROR: $e");
      return [];
    }
  }

  Future<SupportTicket> createSupportTicket(CreateTicketRequest req) async {
    final res = await http.post(
      Uri.parse(ApiConstants.supportTickets),
      headers: await _headers(),
      body: jsonEncode(req.toJson()),
    );
    final data = _handleResponse(res);
    return SupportTicket.fromJson(data);
  }

  Future<SupportTicket> getSupportTicketById(String id) async {
    final res = await http.get(
      Uri.parse(ApiConstants.supportTicketById(id)),
      headers: await _headers(),
    );
    final data = _handleResponse(res);
    return SupportTicket.fromJson(data);
  }

  Future<SupportTicket> addSupportTicketResponse(
    String id,
    String message,
  ) async {
    final res = await http.post(
      Uri.parse(ApiConstants.supportTicketResponse(id)),
      headers: await _headers(),
      body: jsonEncode({'message': message}),
    );
    final data = _handleResponse(res);
    return SupportTicket.fromJson(data);
  }

  // ── Subscriptions & Coupons ──────────────────────────────
  Future<List<SubscriptionPlan>> getSubscriptionPlans() async {
    try {
      final res = await http.get(
        Uri.parse(ApiConstants.subscriptionPlans),
        headers: await _headers(),
      );
      if (res.statusCode == 200) {
        final List data = jsonDecode(res.body);
        return data.map((e) => SubscriptionPlan.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print("GET SUBSCRIPTION PLANS ERROR: $e");
      return [];
    }
  }

  Future<CurrentSubscription?> getCurrentSubscription() async {
    try {
      final res = await http.get(
        Uri.parse(ApiConstants.subscription),
        headers: await _headers(),
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return CurrentSubscription.fromJson(data);
      }
      return null;
    } catch (e) {
      print("GET CURRENT SUBSCRIPTION ERROR: $e");
      return null;
    }
  }

  Future<CurrentSubscription> createSubscription({
    required String planId,
  }) async {
    final res = await http.post(
      Uri.parse(ApiConstants.subscription),
      headers: await _headers(),
      body: jsonEncode({'plan': planId, 'paymentMethod': 'razorpay'}),
    );
    final data = _handleResponse(res);
    return CurrentSubscription.fromJson(data);
  }

  Future<CouponValidationResponse> validateCoupon({
    required String code,
    String? planId,
  }) async {
    final res = await http.post(
      Uri.parse(ApiConstants.validateCoupon),
      headers: await _headers(),
      body: jsonEncode({'code': code, if (planId != null) 'planId': planId}),
    );
    final data = jsonDecode(res.body);
    return CouponValidationResponse.fromJson(data);
  }

  Future<CurrentSubscription> activateFreeTrial({
    required String couponCode,
  }) async {
    final res = await http.post(
      Uri.parse(ApiConstants.activateFreeTrial),
      headers: await _headers(),
      body: jsonEncode({'couponCode': couponCode}),
    );
    final data = _handleResponse(res);
    final subData = data['subscription'] ?? data;
    return CurrentSubscription.fromJson(subData);
  }

  Future<CurrentSubscription> redeemExtraDays({
    required String couponCode,
  }) async {
    final res = await http.post(
      Uri.parse(ApiConstants.redeemExtraDays),
      headers: await _headers(),
      body: jsonEncode({'couponCode': couponCode}),
    );
    final data = _handleResponse(res);
    final subData = data['subscription'] ?? data;
    return CurrentSubscription.fromJson(subData);
  }

  // ── Response handler ──────────────────────────────────────
  static dynamic _handleResponse(http.Response res) {
    dynamic body;
    try {
      body = jsonDecode(res.body);
    } catch (_) {
      throw Exception(
        res.statusCode == 401
            ? 'Session expired. Please login again.'
            : 'Server error (status ${res.statusCode}). Check API URL.',
      );
    }

    if (res.statusCode >= 200 && res.statusCode < 300) return body;
    throw Exception(body['message'] ?? 'API Error ${res.statusCode}');
  }
}
