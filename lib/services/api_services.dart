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
import 'package:salon_app/utils/api_constants.dart';
import 'package:salon_app/services/api_client.dart';
import 'package:salon_app/services/token_storage.dart';

class ApiService {
  // ── Shared token getter ───────────────────────────────────
  static Future<String?> _getToken() async {
    return TokenStorage.getToken();
  }

  // ── Common headers ────────────────────────────────────────
  static Future<Map<String, String>> _headers() async {
    final token = await _getToken();

    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // ────────────────────────────────────────────────────────────
  //  SERVICES
  // ────────────────────────────────────────────────────────────

  static Future<List<ServiceProductItem>> getServices() async {
    try {
      final token = await _getToken();

      final response = await ApiClient.get(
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

  static Future<ServiceProductItem> createService({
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
      final token = await _getToken();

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

      final response = await request.send().timeout(
        const Duration(seconds: 25),
      );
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

  static Future<ServiceProductItem> updateService({
    required String serviceId,
    required String name,
    required double price,
    required String type,
    required String category,
    String? badge,
    int? durationMinutes,
    String? description,
    String? image,
    bool isActive = true,
  }) async {
    try {
      final token = await _getToken();

      final Map<String, dynamic> body = {
        'name': name,
        'category': category,
        'price': price,
        'duration': durationMinutes ?? 0,
        'type': type,
        'badge': badge ?? '',
        if (image != null && image.isNotEmpty) 'image': image,
        if (description != null && description.isNotEmpty)
          'description': description,
        'isActive': isActive,
      };

      final response = await ApiClient.put(
        Uri.parse(ApiConstants.updateService(serviceId)),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(body),
      );

      debugPrint('UPDATE SERVICE STATUS => ${response.statusCode}');
      debugPrint('UPDATE SERVICE RESPONSE => ${response.body}');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final decoded = jsonDecode(response.body);
        final Map<String, dynamic> jsonMap = decoded is Map<String, dynamic>
            ? (decoded['service'] ?? decoded['data'] ?? decoded)
            : {};
        return ServiceProductItem.fromJson(jsonMap);
      }

      throw Exception(
        decodedMessage(response) ??
            'Failed to update service (${response.statusCode})',
      );
    } catch (e) {
      throw Exception('Update Service error: $e');
    }
  }

  static String? decodedMessage(http.Response response) {
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map && decoded['message'] != null) {
        return decoded['message'].toString();
      }
    } catch (_) {}
    return null;
  }

  static Future<void> deleteService(String id) async {
    final token = await _getToken();

    final response = await ApiClient.delete(
      Uri.parse(ApiConstants.deleteService(id)),
      headers: {'Authorization': 'Bearer $token', 'Accept': 'application/json'},
    );

    debugPrint('DELETE SERVICE STATUS => ${response.statusCode}');
    debugPrint('DELETE SERVICE RESPONSE => ${response.body}');

    if ((response.statusCode >= 200 && response.statusCode < 300) ||
        response.statusCode == 404) {
      return;
    }

    throw Exception(
      decodedMessage(response) ??
          'Failed to delete service (${response.statusCode})',
    );
  }

  // ── LOGIN ─────────────────────────────────────────────────
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final res = await ApiClient.post(
      Uri.parse(ApiConstants.login),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    final data = _handleResponse(res);

    print("FULL LOGIN RESPONSE: $data");

    final token = data['token'];
    if (token != null) {
      await TokenStorage.saveToken(token.toString());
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
    final res = await ApiClient.post(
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

    final token = data['token'];

    if (token != null) {
      await TokenStorage.saveToken(token.toString());
    }

    print("SIGNUP TOKEN SAVED: $token");

    return data;
  }

  /// POST → ApiConstants.logout
  static Future<void> logout() async {
    final res = await ApiClient.post(
      Uri.parse(ApiConstants.logout),
      headers: await _headers(),
    );
    _handleResponse(res);
    await TokenStorage.clearToken();
  }

  // ────────────────────────────────────────────────────────────
  //  DASHBOARD
  // ────────────────────────────────────────────────────────────

  static Future<DashboardModel> fetchDashboardStats() async {
    final res = await ApiClient.get(
      Uri.parse(ApiConstants.dashboardStats),
      headers: await _headers(),
    );
    final data = _handleResponse(res);
    return DashboardModel.fromJson(data);
  }

  static Future<Map<String, dynamic>> fetchRevenueData({
    String filter = 'today',
    String? date,
  }) async {
    var url = ApiConstants.dashboardRevenue(filter);
    if (date != null && date.isNotEmpty) {
      url += '&date=$date';
    }
    final res = await ApiClient.get(
      Uri.parse(url),
      headers: await _headers(),
    );
    debugPrint('========== REVENUE API ==========');
    debugPrint('URL => $url');
    debugPrint('STATUS => ${res.statusCode}');
    debugPrint('BODY => ${res.body}');
    debugPrint('=================================');
    return _handleResponse(res);
  }


  // updated password

  static Future<dynamic> updatePassword(UpdatePasswordModel model) async {
    print("URL: ${ApiConstants.updatePassword}");
    print("BODY: ${jsonEncode(model.toJson())}");

    final res = await ApiClient.post(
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
      final res = await ApiClient.get(
        Uri.parse(ApiConstants.profile),
        headers: await _headers(),
      );

      if (res.statusCode == 200) {
        return _handleResponse(res);
      }
    } catch (e) {
      if (kDebugMode) debugPrint("GET PROFILE PRIMARY ENDPOINT ERROR => $e");
    }

    // Fallback to myBusiness in a graceful try-catch block
    try {
      final fallbackRes = await ApiClient.get(
        Uri.parse(ApiConstants.myBusiness),
        headers: await _headers(),
      );
      return _handleResponse(fallbackRes);
    } catch (e) {
      if (kDebugMode) debugPrint("GET PROFILE FALLBACK ENDPOINT ERROR => $e");
      throw Exception(
        "Failed to load profile details. Please check your connection.",
      );
    }
  }

  // ────────────────────────────────────────────────────────────
  //  BOOKINGS
  // ────────────────────────────────────────────────────────────

  static Future<List<BookingModel>> fetchTodayBookings() async {
    final res = await ApiClient.get(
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

  static Future<BusinessModel?> getBusinessProfile() async {
    try {
      print("URL: ${ApiConstants.myBusiness}");

      final res = await ApiClient.get(
        Uri.parse(ApiConstants.myBusiness),
        headers: await _headers(),
      );

      print("STATUS CODE: ${res.statusCode}");
      print("RESPONSE BODY: ${res.body}");

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        return BusinessModel.fromJson(data);
      } else {
        throw Exception("Failed to load business profile (${res.statusCode})");
      }
    } catch (e) {
      if (kDebugMode) debugPrint("Business Profile Error: $e");
      rethrow;
    }
  }

  // get business (update business )

  static Future<bool> updateBusinessProfile(BusinessModel business) async {
    try {
      final payload = {
        'businessName': business.businessName ?? '',
        'businessContact': {
          'phone': business.businessContact?.phone ?? '',
          'email': business.businessContact?.email ?? '',
          'website': business.businessContact?.website ?? '',
        },
        'street': business.address?.street ?? '',
        'city': business.address?.city ?? '',
        'state': business.address?.state ?? '',
        'zipCode': business.address?.zipCode ?? '',
        'location': business.address?.city ?? business.address?.street ?? '',
        'area': business.address?.street ?? business.address?.city ?? '',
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
        'businessHours': business.businessHours != null
            ? business.businessHours!.toJson()
            : {
                'monday': '09:00-18:00',
                'tuesday': '09:00-18:00',
                'wednesday': '09:00-18:00',
                'thursday': '09:00-18:00',
                'friday': '09:00-18:00',
                'saturday': '10:00-16:00',
                'sunday': 'closed',
              },
      };

      print("UPDATE BUSINESS SETTINGS URL: ${ApiConstants.businessSettings}");
      print("PAYLOAD: ${jsonEncode(payload)}");

      final res = await ApiClient.put(
        Uri.parse(ApiConstants.businessSettings),
        headers: await _headers(),
        body: jsonEncode(payload),
      );

      print("STATUS CODE: ${res.statusCode}");
      print("BODY: ${res.body}");

      if (res.statusCode == 200) return true;

      // Fallback to /api/auth/business if 404
      final fallbackRes = await ApiClient.put(
        Uri.parse(ApiConstants.business),
        headers: await _headers(),
        body: jsonEncode(payload),
      );

      if (fallbackRes.statusCode == 200) return true;

      throw Exception(
        'Failed to update business profile (${fallbackRes.statusCode})',
      );
    } catch (e) {
      if (kDebugMode) debugPrint("UPDATE BUSINESS ERROR : $e");
      rethrow;
    }
  }

  // working hour get

  static Future<BusinessResponse> getBusinessDetails() async {
    try {
      final headers = await _headers();
      http.Response response = await ApiClient.get(
        Uri.parse(ApiConstants.myBusiness),
        headers: headers,
      );
      print("GET BUSINESS DETAILS URL: ${ApiConstants.myBusiness}");
      print("GET BUSINESS DETAILS STATUS CODE: ${response.statusCode}");
      print("GET BUSINESS DETAILS RESPONSE BODY: ${response.body}");

      Map<String, dynamic>? decoded;
      if (response.statusCode == 200) {
        try {
          decoded = json.decode(response.body) as Map<String, dynamic>;
        } catch (_) {}
      }

      if (decoded == null || !BusinessResponse.hasHours(decoded)) {
        print(
          "Fallback to GET ${ApiConstants.profile} for business details...",
        );
        final profileRes = await ApiClient.get(
          Uri.parse(ApiConstants.profile),
          headers: headers,
        );
        print("GET PROFILE STATUS CODE: ${profileRes.statusCode}");
        print("GET PROFILE RESPONSE BODY: ${profileRes.body}");
        if (profileRes.statusCode == 200) {
          try {
            decoded = json.decode(profileRes.body) as Map<String, dynamic>;
          } catch (_) {}
        }
      }

      if (decoded != null) {
        return BusinessResponse.fromJson(decoded);
      } else {
        throw Exception('Server Error: ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) debugPrint("GET BUSINESS DETAILS ERROR: $e");
      rethrow;
    }
  }

  static Future<bool> updateBusinessDetails(BusinessResponse businessData) async {
    try {
      Map<String, dynamic> formatHourDay(BusinessHourDay? dh) {
        if (dh == null || dh.closed) {
          return {'open': '', 'close': '', 'closed': true};
        }
        final openTime = dh.open.trim().isNotEmpty ? dh.open.trim() : '09:00';
        final closeTime = dh.close.trim().isNotEmpty
            ? dh.close.trim()
            : '18:00';
        return {'open': openTime, 'close': closeTime, 'closed': false};
      }

      final payload = {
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

      print("PUT WORKING HOURS URL: ${ApiConstants.business}");
      print("PAYLOAD: ${jsonEncode(payload)}");

      final response = await ApiClient.put(
        Uri.parse(ApiConstants.business),
        headers: await _headers(),
        body: jsonEncode(payload),
      );

      print("STATUS CODE: ${response.statusCode}");
      print("RESPONSE BODY: ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      }
      throw Exception(
        'Failed to update business hours (${response.statusCode}): ${response.body}',
      );
    } catch (e) {
      if (kDebugMode) debugPrint("UPDATE BUSINESS DETAILS ERROR: $e");
      rethrow;
    }
  }
  //  profile update(save changes)

  static Future<bool> saveupdateProfile(UserProfileModel profile) async {
    try {
      print("PROFILE UPDATE URL: ${ApiConstants.userprofile}");

      final res = await ApiClient.put(
        Uri.parse(ApiConstants.userprofile),
        headers: await _headers(),
        body: jsonEncode(profile.toJson()),
      );

      print("STATUS CODE: ${res.statusCode}");
      print("BODY: ${res.body}");

      if (res.statusCode == 200) return true;
      throw Exception("Failed to update profile (${res.statusCode})");
    } catch (e) {
      if (kDebugMode) debugPrint("PROFILE UPDATE ERROR: $e");
      rethrow;
    }
  }

  // add client
  static Future<Map<String, dynamic>> addClient(
    Map<String, dynamic> body,
  ) async {
    try {
      final res = await ApiClient.post(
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
      final res = await ApiClient.put(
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
      final res = await ApiClient.delete(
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
    final res = await ApiClient.post(
      Uri.parse(ApiConstants.createBooking),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    return _handleResponse(res);
  }

  static Future<void> cancelBooking(String id) async {
    final res = await ApiClient.delete(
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
    final res = await ApiClient.get(uri, headers: await _headers());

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
    final res = await ApiClient.get(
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
    final res = await ApiClient.post(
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
    final res = await ApiClient.put(
      Uri.parse('${ApiConstants.employees}/$id'),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    print("UPDATE EMPLOYEE STATUS => ${res.statusCode}");
    print("UPDATE EMPLOYEE RESPONSE => ${res.body}");
    return _handleResponse(res);
  }

  static Future<Map<String, dynamic>> deleteEmployee(String id) async {
    final res = await ApiClient.delete(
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
    final res = await ApiClient.get(uri, headers: await _headers());
    return _handleResponse(res);
  }

  static Future<Map<String, dynamic>> fetchAllRevenue() async {
    final res = await ApiClient.get(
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
      final res = await ApiClient.get(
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
      final res = await ApiClient.post(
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
      final res = await ApiClient.delete(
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
      final res = await ApiClient.patch(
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
      final res = await ApiClient.get(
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

      final res = await ApiClient.post(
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

  static Future<List<PaymentModel>> getPayments() async {
    final uri = Uri.parse(ApiConstants.baseUrl + ApiConstants.revenue);

    final response = await ApiClient.get(uri, headers: await _headers());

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
      final res = await ApiClient.get(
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
    final res = await ApiClient.get(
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
    final res = await ApiClient.put(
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
    final res = await ApiClient.get(
      Uri.parse(ApiConstants.notifications),
      headers: await _headers(),
    );
    return _handleResponse(res);
  }

  // ────────────────────────────────────────────────────────────
  //  AI CHAT
  // ────────────────────────────────────────────────────────────

  static Future<Map<String, dynamic>> sendAiChatMessage(String message) async {
    final res = await ApiClient.post(
      Uri.parse(ApiConstants.aiChat),
      headers: await _headers(),
      body: jsonEncode({'message': message}),
    );
    return _handleResponse(res);
  }

  static Future<List<dynamic>> fetchAiChatHistory() async {
    try {
      final res = await ApiClient.get(
        Uri.parse(ApiConstants.aiChatHistory),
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
    final res = await ApiClient.get(Uri.parse(url), headers: await _headers());
    final data = _handleResponse(res);
    if (data is List) return data;
    if (data is Map && data['items'] is List) return data['items'] as List;
    return [];
  }

  // ────────────────────────────────────────────────────────────
  //  REVIEWS API
  // ────────────────────────────────────────────────────────────

  static Future<List<dynamic>> fetchReviews() async {
    final res = await ApiClient.get(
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

    final res = await ApiClient.put(
      Uri.parse(ApiConstants.reviewDetail(reviewId)),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    return _handleResponse(res);
  }

  static Future<void> deleteReview(String reviewId) async {
    final res = await ApiClient.delete(
      Uri.parse(ApiConstants.reviewDetail(reviewId)),
      headers: await _headers(),
    );
    _handleResponse(res);
  }

  // ── Support Tickets ──────────────────────────────────────
  static Future<List<SupportTicket>> getSupportTickets({String? status}) async {
    try {
      String url = ApiConstants.supportTickets;
      if (status != null &&
          status.isNotEmpty &&
          status.toLowerCase() != 'all') {
        url = '$url?status=${status.toLowerCase()}';
      }
      final res = await ApiClient.get(
        Uri.parse(url),
        headers: await _headers(),
      );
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

  static Future<SupportTicket> createSupportTicket(CreateTicketRequest req) async {
    final res = await ApiClient.post(
      Uri.parse(ApiConstants.supportTickets),
      headers: await _headers(),
      body: jsonEncode(req.toJson()),
    );
    final data = _handleResponse(res);
    return SupportTicket.fromJson(data);
  }

  static Future<SupportTicket> getSupportTicketById(String id) async {
    final res = await ApiClient.get(
      Uri.parse(ApiConstants.supportTicketById(id)),
      headers: await _headers(),
    );
    final data = _handleResponse(res);
    return SupportTicket.fromJson(data);
  }

  static Future<SupportTicket> addSupportTicketResponse(
    String id,
    String message,
  ) async {
    final res = await ApiClient.post(
      Uri.parse(ApiConstants.supportTicketResponse(id)),
      headers: await _headers(),
      body: jsonEncode({'message': message}),
    );
    final data = _handleResponse(res);
    return SupportTicket.fromJson(data);
  }

  // ── Subscriptions & Coupons ──────────────────────────────
  static Future<List<SubscriptionPlan>> getSubscriptionPlans() async {
    try {
      final res = await ApiClient.get(
        Uri.parse(ApiConstants.subscriptionPlans),
        headers: await _headers(),
      );

      print('========== PLANS API ==========');
      print('URL => ${ApiConstants.subscriptionPlans}');
      print('STATUS => ${res.statusCode}');
      print('BODY => ${res.body}');
      print('======================================');

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        List<dynamic> rawList = [];
        if (decoded is List) {
          rawList = decoded;
        } else if (decoded is Map<String, dynamic>) {
          rawList = decoded['plans'] ?? decoded['data'] ?? [];
        }

        final plans = rawList
            .whereType<Map<String, dynamic>>()
            .map((e) => SubscriptionPlan.fromJson(e))
            .toList();

        for (final plan in plans) {
          print(
            'PLAN => ${plan.name} | ID => ${plan.id} | PRICE => ${plan.price}',
          );
        }
        return plans;
      }
      return [];
    } catch (e) {
      print("GET SUBSCRIPTION PLANS ERROR: $e");
      return [];
    }
  }

  static Future<CurrentSubscription?> getCurrentSubscription() async {
    try {
      final res = await ApiClient.get(
        Uri.parse(ApiConstants.subscription),
        headers: await _headers(),
      );

      print('========== CURRENT SUBSCRIPTION ==========');
      print('URL => ${ApiConstants.subscription}');
      print('STATUS => ${res.statusCode}');
      print('BODY => ${res.body}');
      print('======================================');

      if (res.statusCode == 200) {
        final decoded = jsonDecode(res.body);
        if (decoded is Map<String, dynamic>) {
          if (decoded['hasSubscription'] == false) return null;
          final subData = decoded['subscription'] ?? decoded['data'] ?? decoded;
          if (subData is Map<String, dynamic> && subData.isNotEmpty) {
            return CurrentSubscription.fromJson(subData);
          }
        }
      } else if (res.statusCode == 404) {
        print('NO ACTIVE SUBSCRIPTION (404)');
        return null;
      }
      return null;
    } catch (e) {
      print("GET CURRENT SUBSCRIPTION ERROR: $e");
      return null;
    }
  }

  static Future<Map<String, dynamic>> createSubscriptionOrder({
    required String planId,
    String? couponCode,
  }) async {
    final endpoints = [
      '${ApiConstants.baseUrl}/subscriptions/create', // POST /api/subscriptions/create
      ApiConstants.subscription, // POST /api/subscription
      '${ApiConstants.baseUrl}/subscriptions/create-order',
      '${ApiConstants.baseUrl}/subscription/create-order',
    ];

    final Map<String, dynamic> body = {
      'planId': planId,
      'plan': planId,
      'paymentMethod': 'razorpay',
      if (couponCode != null && couponCode.trim().isNotEmpty)
        'couponCode': couponCode.trim(),
    };

    http.Response? lastResponse;

    for (final url in endpoints) {
      try {
        final res = await ApiClient.post(
          Uri.parse(url),
          headers: await _headers(),
          body: jsonEncode(body),
        );

        print('========== CREATE SUBSCRIPTION ORDER API ==========');
        print('URL => $url');
        print('STATUS => ${res.statusCode}');
        print('BODY => ${res.body}');
        print('==================================================');

        lastResponse = res;

        if (res.statusCode >= 200 && res.statusCode < 300) {
          final decoded = jsonDecode(res.body);
          if (decoded is Map<String, dynamic>) {
            return decoded['data'] is Map<String, dynamic>
                ? decoded['data']
                : decoded;
          }
        }
      } catch (_) {}
    }

    throw Exception(
      lastResponse != null
          ? (decodedMessage(lastResponse) ??
                'Backend route not found on server (${lastResponse.statusCode})')
          : 'Failed to create subscription order',
    );
  }

  static Future<CurrentSubscription> verifySubscriptionPayment({
    required String paymentId,
    required String orderId,
    required String signature,
    String? subscriptionId,
  }) async {
    final endpoints = [
      '${ApiConstants.baseUrl}/subscription/verify', // POST /api/subscription/verify
      '${ApiConstants.baseUrl}/subscriptions/verify',
      '${ApiConstants.baseUrl}/subscription/verify-payment',
    ];

    final payloadVariations = [
      // Exact documented structure with subscriptionId
      {
        'razorpayOrderId': orderId,
        'razorpayPaymentId': paymentId,
        'razorpaySignature': signature,
        if (subscriptionId != null && subscriptionId.isNotEmpty)
          'subscriptionId': subscriptionId,
      },
      // Standard Razorpay format with subscriptionId
      {
        'razorpay_order_id': orderId,
        'razorpay_payment_id': paymentId,
        'razorpay_signature': signature,
        if (subscriptionId != null && subscriptionId.isNotEmpty)
          'subscriptionId': subscriptionId,
      },
      // Full merged format
      {
        'razorpayOrderId': orderId,
        'razorpayPaymentId': paymentId,
        'razorpaySignature': signature,
        'razorpay_order_id': orderId,
        'razorpay_payment_id': paymentId,
        'razorpay_signature': signature,
        if (subscriptionId != null && subscriptionId.isNotEmpty)
          'subscriptionId': subscriptionId,
      },
    ];

    http.Response? lastResponse;

    for (final url in endpoints) {
      for (final body in payloadVariations) {
        try {
          final res = await ApiClient.post(
            Uri.parse(url),
            headers: await _headers(),
            body: jsonEncode(body),
          );

          print('========== VERIFY SUBSCRIPTION PAYMENT API ==========');
          print('URL => $url');
          print('BODY PAYLOAD => ${jsonEncode(body)}');
          print('STATUS => ${res.statusCode}');
          print('BODY => ${res.body}');
          print('======================================================');

          lastResponse = res;

          if (res.statusCode >= 200 && res.statusCode < 300) {
            final decoded = jsonDecode(res.body);
            final subData = (decoded is Map<String, dynamic>)
                ? (decoded['subscription'] ?? decoded['data'] ?? decoded)
                : decoded;
            if (subData is Map<String, dynamic>) {
              return CurrentSubscription.fromJson(subData);
            }
          }
        } catch (_) {}
      }
    }

    throw Exception(
      lastResponse != null
          ? (decodedMessage(lastResponse) ??
                'Payment verification failed (${lastResponse.statusCode})')
          : 'Payment verification failed',
    );
  }

  static Future<CouponValidationResponse> validateCoupon({
    required String code,
    String? planId,
  }) async {
    final endpoints = [
      '${ApiConstants.baseUrl}/subscriptions/coupon/validate',
      ApiConstants.validateCoupon,
    ];

    for (final url in endpoints) {
      try {
        final res = await ApiClient.post(
          Uri.parse(url),
          headers: await _headers(),
          body: jsonEncode({
            'couponCode': code,
            'code': code,
            if (planId != null) 'planId': planId,
          }),
        );
        print(
          'COUPON VALIDATE API ($url) STATUS: ${res.statusCode} BODY: ${res.body}',
        );
        if (res.statusCode >= 200 && res.statusCode < 300) {
          final data = jsonDecode(res.body);
          if (data is Map<String, dynamic>) {
            return CouponValidationResponse.fromJson(data);
          }
        }
      } catch (_) {}
    }
    return CouponValidationResponse(valid: false, message: 'Invalid coupon');
  }

  static Future<CurrentSubscription> activateFreeTrial({
    required String couponCode,
  }) async {
    final endpoints = [
      '${ApiConstants.baseUrl}/subscriptions/free-trial',
      ApiConstants.activateFreeTrial,
    ];

    for (final url in endpoints) {
      try {
        final res = await ApiClient.post(
          Uri.parse(url),
          headers: await _headers(),
          body: jsonEncode({'couponCode': couponCode, 'code': couponCode}),
        );
        print(
          'FREE TRIAL API ($url) STATUS: ${res.statusCode} BODY: ${res.body}',
        );
        if (res.statusCode >= 200 && res.statusCode < 300) {
          final data = jsonDecode(res.body);
          final subData = (data is Map<String, dynamic>)
              ? (data['subscription'] ?? data['data'] ?? data)
              : data;
          if (subData is Map<String, dynamic>) {
            return CurrentSubscription.fromJson(subData);
          }
        }
      } catch (_) {}
    }
    throw Exception('Failed to activate free trial');
  }

  static Future<CurrentSubscription> redeemExtraDays({
    required String couponCode,
  }) async {
    final endpoints = [
      '${ApiConstants.baseUrl}/subscriptions/extra-days',
      ApiConstants.redeemExtraDays,
    ];

    for (final url in endpoints) {
      try {
        final res = await ApiClient.post(
          Uri.parse(url),
          headers: await _headers(),
          body: jsonEncode({
            'couponCode': couponCode,
            'code': couponCode,
            'days': 10,
          }),
        );
        print(
          'REDEEM EXTRA DAYS API ($url) STATUS: ${res.statusCode} BODY: ${res.body}',
        );
        if (res.statusCode >= 200 && res.statusCode < 300) {
          final data = jsonDecode(res.body);
          final subData = (data is Map<String, dynamic>)
              ? (data['subscription'] ?? data['data'] ?? data)
              : data;
          if (subData is Map<String, dynamic>) {
            return CurrentSubscription.fromJson(subData);
          }
        }
      } catch (_) {}
    }
    throw Exception('Failed to redeem extra days');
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
