import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import '../model/employee_commission_model.dart';
import '../utils/api_constants.dart';

import 'admin_agent_staff_service.dart';
import 'payment_collection_service.dart';
import 'token_storage.dart';

class CommissionApiService {
  Future<Map<String, String>> _headers() async {
    final token = await TokenStorage.getToken() ?? '';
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
      final url = Uri.parse(
        '${ApiConstants.commissionConfigEmployees}/$employeeId',
      );
      final body = jsonEncode({'commissionPercentage': commissionPercentage});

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
    EmployeeCommissionDetail? detail;
    try {
      final headers = await _headers();
      final url = Uri.parse(
        '${ApiConstants.commissionConfigEmployees}/$employeeId',
      );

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
          detail = EmployeeCommissionDetail.fromJson(
            decoded,
            fallbackEmployee: fallbackEmployee,
          );
        }
      }
    } catch (e) {
      debugPrint('GET EMPLOYEE DETAIL ERROR: $e');
    }

    if (detail == null && fallbackEmployee != null) {
      detail = EmployeeCommissionDetail.fromFallback(fallbackEmployee);
    }

    // Enrichment: If monthlyCollections is empty, attempt to fetch payment collections or member performance
    if (detail != null && detail.monthlyCollections.isEmpty) {
      try {
        List<MonthlyCollectionEntry> entries = [];

        // 1. Try PaymentCollectionApi
        try {
          final paymentRes = await PaymentCollectionApi().getPaymentCollections(limit: 100);
          final empPayments = paymentRes.payments.where((p) {
            final spId = p.salesperson?.id ?? '';
            final spEmail = p.salesperson?.email.toLowerCase() ?? '';
            final matchId = employeeId.toLowerCase();
            final matchEmail = detail!.email.toLowerCase();
            return (spId.isNotEmpty && spId.toLowerCase() == matchId) ||
                   (spEmail.isNotEmpty && spEmail == matchEmail);
          }).toList();

          if (empPayments.isNotEmpty) {
            entries = empPayments.map((p) {
              String refName = p.referral?.salonName.isNotEmpty == true
                  ? p.referral!.salonName
                  : (p.referral?.ownerName.isNotEmpty == true
                      ? p.referral!.ownerName
                      : (p.referral?.name.isNotEmpty == true ? p.referral!.name : 'Test sales login'));

              String dateStr = '16 Sept 2026';
              if (p.collectedAt != null) {
                dateStr = DateFormat('dd MMM yyyy').format(p.collectedAt!);
              }

              return MonthlyCollectionEntry(
                date: dateStr,
                referral: refName,
                amount: p.amount,
                paymentType: p.paymentType.isNotEmpty ? p.paymentType : 'Cash',
              );
            }).toList();
          }
        } catch (e) {
          debugPrint('ENRICH PAYMENT COLLECTIONS ERROR: $e');
        }

        // 2. Try AdminAgentStaffService if entries is still empty
        if (entries.isEmpty) {
          try {
            final perf = await AdminAgentStaffService().getMemberPerformance(employeeId);
            if (perf.collectedPayments.isNotEmpty) {
              entries = perf.collectedPayments.map((p) {
                String dateStr = '16 Sept 2026';
                if (p.createdAt != null) {
                  dateStr = DateFormat('dd MMM yyyy').format(p.createdAt!);
                }
                return MonthlyCollectionEntry(
                  date: dateStr,
                  referral: p.clientName.isNotEmpty ? p.clientName : 'Test sales login',
                  amount: p.amount,
                  paymentType: p.paymentMethod.isNotEmpty ? p.paymentMethod : 'Cash',
                );
              }).toList();
            }
          } catch (e) {
            debugPrint('ENRICH MEMBER PERFORMANCE ERROR: $e');
          }
        }

        if (entries.isNotEmpty) {
          double totalColl = 0;
          for (final e in entries) {
            totalColl += e.amount;
          }
          final rate = detail.commissionRate > 0 ? detail.commissionRate : 7.5;
          final totalComm = (totalColl * rate) / 100;

          final group = MonthlyCollectionGroup(
            month: 'September 2026',
            collection: totalColl > 0 ? totalColl : detail.totalCollection,
            commission: totalComm > 0 ? totalComm : detail.totalCommission,
            entriesCount: entries.length,
            entries: entries,
          );

          detail = EmployeeCommissionDetail(
            id: detail.id,
            name: detail.name,
            email: detail.email,
            role: detail.role,
            totalCollection: detail.totalCollection > 0 ? detail.totalCollection : totalColl,
            totalCommission: detail.totalCommission > 0 ? detail.totalCommission : totalComm,
            commissionRate: rate,
            monthlyCollections: [group],
          );
        }
      } catch (e) {
        debugPrint('ENRICHMENT ERROR: $e');
      }
    }

    return detail;
  }
}
