import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../model/employee_commission_model.dart';
import '../utils/api_constants.dart';

class CommissionApiService {
  Future<Map<String, String>> _headers() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token') ?? prefs.getString('auth_token') ?? '';
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  // 1. GET — Employee Commission List (GET /api/commission-config/employees)
  Future<List<EmployeeCommission>> getEmployees() async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.commissionConfigEmployees);

      debugPrint('========== GET EMPLOYEES COMMISSION API ==========');
      debugPrint('URL: $url');
      final response = await http.get(url, headers: headers);
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');
      debugPrint('==================================================');

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          !response.body.trim().startsWith('<')) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return EmployeeCommissionResponse.fromJson(decoded).employees;
        } else if (decoded is List) {
          return decoded
              .whereType<Map<String, dynamic>>()
              .map((e) => EmployeeCommission.fromJson(e))
              .toList();
        }
      }
    } catch (e) {
      debugPrint('GET EMPLOYEES COMMISSION ERROR: $e');
    }
    return [];
  }

  // 2. PUT — Commission Percentage Save (PUT /api/commission-config/employees/:employeeId)
  Future<bool> updateCommission({
    required String employeeId,
    required double commissionPercentage,
  }) async {
    try {
      final headers = await _headers();
      final url = Uri.parse('${ApiConstants.commissionConfigEmployees}/$employeeId');
      final body = jsonEncode({
        'commissionPercentage': commissionPercentage,
      });

      debugPrint('========== UPDATE COMMISSION API ==========');
      debugPrint('URL: $url');
      debugPrint('BODY: $body');
      final response = await http.put(url, headers: headers, body: body);
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');
      debugPrint('===========================================');

      if (response.statusCode >= 200 && response.statusCode < 300) {
        return true;
      }
    } catch (e) {
      debugPrint('UPDATE COMMISSION ERROR: $e');
    }
    return false;
  }

  // 3. GET — Employee Details (GET /api/commission-config/employees/:id)
  Future<EmployeeCommissionDetail?> getEmployeeDetail(
    String employeeId, {
    EmployeeCommission? fallbackEmployee,
  }) async {
    try {
      final headers = await _headers();
      final url = Uri.parse('${ApiConstants.commissionConfigEmployees}/$employeeId');

      debugPrint('========== GET EMPLOYEE DETAIL COMMISSION API ==========');
      debugPrint('URL: $url');
      final response = await http.get(url, headers: headers);
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');
      debugPrint('========================================================');

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          !response.body.trim().startsWith('<')) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return EmployeeCommissionDetail.fromJson(
            decoded,
            fallbackEmployee: fallbackEmployee,
          );
        }
      }
    } catch (e) {
      debugPrint('GET EMPLOYEE DETAIL ERROR: $e');
    }
    if (fallbackEmployee != null) {
      return EmployeeCommissionDetail.fromFallback(fallbackEmployee);
    }
    return null;
  }
}
