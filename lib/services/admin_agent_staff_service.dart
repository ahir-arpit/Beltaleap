import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'api_client.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/admin_agent_staff_model.dart';
import '../model/member_performance_model.dart';
import '../utils/api_constants.dart';
import 'admin_user_service.dart';
import 'token_storage.dart';

class AdminAgentStaffService {
  static Future<String?> _getToken() async {
    final token = await TokenStorage.getToken();
    if (token != null && token.isNotEmpty) return token;

    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') ?? prefs.getString('auth_token');
  }

  static Future<Map<String, String>> _headers() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  static dynamic _safeJsonDecode(String body) {
    final trimmed = body.trim();
    if (trimmed.startsWith('<') ||
        trimmed.contains('<!DOCTYPE') ||
        trimmed.contains('<html')) {
      throw const FormatException(
        'Server returned HTML error response instead of JSON',
      );
    }
    return jsonDecode(body);
  }

  // 1. REGISTER USER (Single Endpoint - No Fallbacks)
  Future<RegisterUserResponse> registerAgentStaff(
    RegisterUserRequest request,
  ) async {
    final headers = await _headers();
    final bodyJson = jsonEncode(request.toJson());

    try {
      final primaryUrl = Uri.parse(ApiConstants.adminRegisterAgentStaff);
      if (kDebugMode) {
        debugPrint('REGISTER URL: $primaryUrl');
      }

      final response = await ApiClient.post(
        primaryUrl,
        headers: headers,
        body: bodyJson,
      );
      if (kDebugMode) {
        debugPrint('REGISTER STATUS: ${response.statusCode}');
      }

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          !response.body.trim().startsWith('<')) {
        final decoded = _safeJsonDecode(response.body);
        return RegisterUserResponse.fromJson(decoded);
      } else {
        throw Exception(
          'Registration failed (${response.statusCode}): ${response.body}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('REGISTER AGENT STAFF ERROR: $e');
      }
      rethrow;
    }
  }

  // 2. GET REGISTERED USERS (AGENTS/STAFF) (Single Endpoint - No Fallbacks)
  Future<List<AgentModel>> getAgentsStaff() async {
    final headers = await _headers();
    final url = Uri.parse(ApiConstants.adminAgentsStaff);

    final response = await ApiClient.get(url, headers: headers);

    if (kDebugMode) {
      debugPrint('========== AGENT API ==========');
      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('================================');
    }

    if ((response.statusCode == 200 || response.statusCode == 201) &&
        !response.body.trim().startsWith('<')) {
      final decoded = _safeJsonDecode(response.body);
      return AgentsResponse.fromDynamic(decoded).agents;
    } else {
      throw Exception(
        'Failed to load agents/staff (${response.statusCode}): ${response.body}',
      );
    }
  }

  // 3. CHANGE USER PASSWORD
  Future<bool> changeUserPassword(String userId, String newPassword) async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.adminChangeUserPassword(userId));

      final response = await ApiClient.put(
        url,
        headers: headers,
        body: jsonEncode({'password': newPassword}),
      );

      if (kDebugMode) {
        debugPrint('CHANGE PASSWORD STATUS: ${response.statusCode}');
      }

      if (response.body.trim().startsWith('<')) {
        throw Exception(
          'API route not found on server (${response.statusCode})',
        );
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        final decoded = _safeJsonDecode(response.body);
        final msg = decoded is Map && decoded['message'] != null
            ? decoded['message'].toString()
            : 'Failed to change password (${response.statusCode})';
        throw Exception(msg);
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('CHANGE PASSWORD ERROR: $e');
      }
      rethrow;
    }
  }

  // 4. ASSIGN AREA TO AGENT/STAFF (POST /api/admin/assign-area)
  Future<bool> assignArea({
    required String userId,
    required String area,
  }) async {
    final headers = await _headers();
    final bodyJson = jsonEncode({'userId': userId, 'area': area});

    try {
      final primaryUrl = Uri.parse(ApiConstants.assignArea);
      if (kDebugMode) {
        debugPrint('ASSIGN AREA URL: $primaryUrl');
        debugPrint('ASSIGN AREA STATUS CHECK');
      }

      final response = await ApiClient.post(
        primaryUrl,
        headers: headers,
        body: bodyJson,
      );

      if (kDebugMode) {
        debugPrint('ASSIGN AREA STATUS: ${response.statusCode}');
      }

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          !response.body.trim().startsWith('<')) {
        return true;
      } else {
        throw Exception(
          'Failed to assign area (${response.statusCode}): ${response.body}',
        );
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('ASSIGN AREA ERROR: $e');
      }
      rethrow;
    }
  }

  // 5. GET TEAM PERFORMANCE API (GET /api/admin/team-performance)
  Future<List<TeamMemberModel>> getTeamPerformance() async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.teamPerformance);

      final response = await ApiClient.get(url, headers: headers);

      if (kDebugMode) {
        debugPrint('========== TEAM PERFORMANCE API ==========');
        debugPrint('STATUS: ${response.statusCode}');
        debugPrint('==========================================');
      }

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          !response.body.trim().startsWith('<')) {
        final decoded = _safeJsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return TeamPerformanceResponse.fromJson(decoded).team;
        } else if (decoded is List) {
          return decoded
              .map(
                (e) => TeamMemberModel.fromJson(Map<String, dynamic>.from(e)),
              )
              .toList();
        }
      }
      throw Exception(
        'Failed to fetch team performance (${response.statusCode})',
      );
    } catch (e) {
      if (kDebugMode) {
        debugPrint('GET TEAM PERFORMANCE ERROR: $e');
      }
      rethrow;
    }
  }

  // 6. GET COMMISSION CONFIG EMPLOYEES API (GET /api/commission-config/employees)
  Future<List<EmployeeCommissionModel>> getEmployeeCommissions() async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.commissionConfigEmployees);

      final response = await ApiClient.get(url, headers: headers);

      if (kDebugMode) {
        debugPrint('========== COMMISSION CONFIG API ==========');
        debugPrint('STATUS: ${response.statusCode}');
        debugPrint('===========================================');
      }

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          !response.body.trim().startsWith('<')) {
        final decoded = _safeJsonDecode(response.body);
        final rawList = decoded is Map
            ? (decoded['employees'] ?? decoded['data'] ?? decoded['users'])
            : decoded;
        if (rawList is List) {
          return rawList
              .whereType<Map<String, dynamic>>()
              .map((e) => EmployeeCommissionModel.fromJson(e))
              .toList();
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('GET COMMISSION CONFIG ERROR: $e');
      }
    }
    return [];
  }

  // 7. GET AGENTS WITH AREAS API (GET /api/admin/agents-with-areas)
  Future<Map<String, List<String>>> getAgentsWithAreas() async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.agentsWithAreas);

      final response = await ApiClient.get(url, headers: headers);

      if (kDebugMode) {
        debugPrint('========== AGENTS WITH AREAS API ==========');
        debugPrint('STATUS: ${response.statusCode}');
        debugPrint('============================================');
      }

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          !response.body.trim().startsWith('<')) {
        final decoded = _safeJsonDecode(response.body);
        final rawList = decoded is Map
            ? (decoded['agents'] ??
                  decoded['data'] ??
                  decoded['users'] ??
                  decoded['staff'])
            : decoded;
        if (rawList is List) {
          final Map<String, List<String>> areaMap = {};
          for (final item in rawList) {
            if (item is Map<String, dynamic>) {
              final id =
                  item['_id']?.toString() ?? item['id']?.toString() ?? '';
              final areas = AgentModel.parseAreasFromDynamic(item);
              final single = AgentModel.getAreaFromDynamic(item);
              final combined = List<String>.from(areas);
              if (single != null &&
                  single.isNotEmpty &&
                  !combined.contains(single)) {
                combined.add(single);
              }
              if (id.isNotEmpty && combined.isNotEmpty) {
                areaMap[id] = combined;
              }
            }
          }
          return areaMap;
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('GET AGENTS WITH AREAS ERROR: $e');
      }
    }
    return {};
  }

  Future<MemberPerformanceModel?> _fetchFullPerformance(
    String userId,
  ) async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.memberPerformanceFull(userId));

      final response = await ApiClient.get(url, headers: headers);

      if (kDebugMode) {
        debugPrint('========== MEMBER PERFORMANCE FULL API ==========');
        debugPrint('STATUS: ${response.statusCode}');
        debugPrint('=================================================');
      }

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          !response.body.trim().startsWith('<')) {
        final decoded = _safeJsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return MemberPerformanceModel.fromJson(decoded);
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('GET MEMBER PERFORMANCE FULL API ERROR: $e');
      }
    }
    return null;
  }

  Future<MemberPerformanceModel?> _fetchPrimaryPerformance(
    String userId,
  ) async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.memberPerformance(userId));

      final response = await ApiClient.get(url, headers: headers);

      if (kDebugMode) {
        debugPrint('========== MEMBER PERFORMANCE API ==========');
        debugPrint('STATUS: ${response.statusCode}');
        debugPrint('============================================');
      }

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          !response.body.trim().startsWith('<')) {
        final decoded = _safeJsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return MemberPerformanceModel.fromJson(decoded);
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('GET MEMBER PERFORMANCE PRIMARY API ERROR: $e');
      }
    }
    return null;
  }

  Future<List<TeamMemberModel>> _safeGetTeamPerformance() async {
    try {
      return await getTeamPerformance();
    } catch (e) {
      if (kDebugMode) {
        debugPrint('GET TEAM PERFORMANCE (for enrichment) ERROR: $e');
      }
      return [];
    }
  }

  // 8. GET MEMBER PERFORMANCE API (GET /api/admin/team-performance/:id)
  Future<MemberPerformanceModel> getMemberPerformance(String userId) async {
    // 1. Try single enriched endpoint first (GET /api/admin/team-performance/:id/full)
    final fullResult = await _fetchFullPerformance(userId);
    if (fullResult != null && (fullResult.name.isNotEmpty || fullResult.referrals.isNotEmpty)) {
      return fullResult;
    }

    MemberPerformanceModel? result;
    List<TeamMemberModel> team = [];

    // 2. Parallelize Call 1 (Primary member performance) & Call 2 (Team performance list) if /full is unavailable
    final results = await Future.wait([
      _fetchPrimaryPerformance(userId),
      _safeGetTeamPerformance(),
    ]);

    result = results[0] as MemberPerformanceModel?;
    team = results[1] as List<TeamMemberModel>;

    final memberFromTeam = team.firstWhere(
      (m) => m.id == userId,
      orElse: () => TeamMemberModel(
        id: '',
        name: '',
        email: '',
        role: '',
        referralCount: 0,
        collectionCount: 0,
        totalCollection: 0,
        commission: 0,
        areas: [],
      ),
    );

    if (memberFromTeam.id.isNotEmpty) {
      if (result == null) {
        result = MemberPerformanceModel.fromTeamMember(memberFromTeam);
      } else {
        // Fill in referralCount, collectionCount, totalCollection, commission if result had 0
        final newRefs = result.referralCount > 0
            ? result.referralCount
            : memberFromTeam.referralCount;
        final newCollCount = result.collectionCount > 0
            ? result.collectionCount
            : memberFromTeam.collectionCount;
        final newTotalColl = result.totalCollection > 0
            ? result.totalCollection
            : memberFromTeam.totalCollection;
        final newComm = result.commission > 0
            ? result.commission
            : memberFromTeam.commission;

        Map<String, int> paymentMap = Map<String, int>.from(
          result.paymentTypes,
        );
        if ((paymentMap.isEmpty ||
                (paymentMap['cash'] == 0 && paymentMap['online'] == 0)) &&
            newCollCount > 0) {
          paymentMap = {'cash': newCollCount, 'online': 0};
        }

        List<MonthlyCommission> monthlyList = List<MonthlyCommission>.from(
          result.monthlyCommission,
        );
        if (monthlyList.isEmpty && newComm > 0) {
          monthlyList = [
            MonthlyCommission(month: 'Sep 26', commission: newComm),
          ];
        }

        result = result.copyWith(
          name: result.name.isNotEmpty ? result.name : memberFromTeam.name,
          email: result.email.isNotEmpty ? result.email : memberFromTeam.email,
          role: result.role.isNotEmpty ? result.role : memberFromTeam.role,
          referralCount: newRefs,
          collectionCount: newCollCount,
          totalCollection: newTotalColl,
          commission: newComm,
          paymentTypes: paymentMap,
          monthlyCommission: monthlyList,
        );
      }
    }

    if (result != null) {
      List<ReferredUserModel> builtReferrals = List<ReferredUserModel>.from(
        result.referrals,
      );
      List<CollectedPayment> builtPayments = List<CollectedPayment>.from(
        result.collectedPayments,
      );

      // 1. Enrich Referrals only if referrals list is empty
      if (builtReferrals.isEmpty) {
        try {
          final allUsers = await AdminUserService().getUsers();
          final matchingUsers = allUsers.where((u) {
            final refBy = u.referredBy?.trim().toLowerCase() ?? '';
            final uId = userId.trim().toLowerCase();
            final code = result!.referralCode.trim().toLowerCase();
            return refBy.isNotEmpty &&
                (refBy == uId || (code.isNotEmpty && refBy == code));
          }).toList();

          if (matchingUsers.isNotEmpty) {
            builtReferrals = matchingUsers
                .map(
                  (u) => ReferredUserModel(
                    id: u.id,
                    name: u.name,
                    email: u.email,
                    referralCode: u.referredBy ?? result!.referralCode,
                    status: u.isActive ? 'active' : 'inactive',
                    createdAt: u.createdAt,
                  ),
                )
                .toList();
          }
        } catch (e) {
          if (kDebugMode) {
            debugPrint('ENRICH REFERRALS FROM USERS API ERROR: $e');
          }
        }
      }

      int cashCount = 0;
      int onlineCount = 0;
      for (final p in builtPayments) {
        if (p.paymentMethod.toLowerCase().contains('cash')) {
          cashCount++;
        } else {
          onlineCount++;
        }
      }

      final newPaymentTypes = builtPayments.isNotEmpty
          ? {'cash': cashCount, 'online': onlineCount}
          : result.paymentTypes;

      final finalRefsCount = result.referralCount > 0
          ? result.referralCount
          : builtReferrals.length;
      final finalCollCount = result.collectionCount > 0
          ? result.collectionCount
          : builtPayments.length;

      return result.copyWith(
        referralCount: finalRefsCount,
        collectionCount: finalCollCount,
        collectedPayments: builtPayments,
        referrals: builtReferrals,
        paymentTypes: newPaymentTypes,
      );
    }

    throw Exception('Failed to load member performance');
  }

  // 9. GET AREA HISTORY API (GET /api/admin/area-history/:userId)
  Future<List<Map<String, dynamic>>> getAreaHistory(String userId) async {
    try {
      final headers = await _headers();
      final url = Uri.parse(ApiConstants.areaHistory(userId));

      final response = await ApiClient.get(url, headers: headers);

      if (kDebugMode) {
        debugPrint('AREA HISTORY STATUS: ${response.statusCode}');
      }

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          !response.body.trim().startsWith('<')) {
        final decoded = _safeJsonDecode(response.body);
        final rawList = decoded is Map
            ? (decoded['history'] ?? decoded['data'])
            : decoded;
        if (rawList is List) {
          return rawList.whereType<Map<String, dynamic>>().toList();
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('GET AREA HISTORY ERROR: $e');
      }
    }
    return [];
  }
}
