import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/admin_agent_staff_model.dart';
import '../services/admin_agent_staff_service.dart';

class AdminAgentStaffController extends ChangeNotifier {
  final AdminAgentStaffService _service;

  AdminAgentStaffController({AdminAgentStaffService? service})
      : _service = service ?? AdminAgentStaffService();

  List<AgentModel> _agents = [];
  bool _isLoading = false;
  bool _isRegistering = false;
  String? _error;
  String? _successMessage;

  String _searchQuery = '';
  String _roleFilter = 'All';

  List<AgentModel> get agents => _agents;
  bool get isLoading => _isLoading;
  bool get isRegistering => _isRegistering;
  String? get error => _error;
  String? get successMessage => _successMessage;

  String get searchQuery => _searchQuery;
  String get roleFilter => _roleFilter;

  int get totalCount => _agents.length;

  double get totalCollection =>
      _agents.fold(0.0, (sum, item) => sum + item.totalCollection);

  double get totalCommission =>
      _agents.fold(0.0, (sum, item) => sum + item.commission);

  int get activeCount =>
      _agents.where((a) => a.status.toLowerCase() == 'active').length;

  // Filtered List based on Search Query & Role
  List<AgentModel> get filteredAgents {
    return _agents.where((agent) {
      final matchesSearch = _searchQuery.isEmpty ||
          agent.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          agent.email.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          agent.phone.contains(_searchQuery) ||
          (agent.area != null &&
              agent.area!.toLowerCase().contains(_searchQuery.toLowerCase())) ||
          agent.areas.any((a) => a.toLowerCase().contains(_searchQuery.toLowerCase()));

      final matchesRole = _roleFilter == 'All' ||
          agent.role.toLowerCase() == _roleFilter.toLowerCase() ||
          agent.role.replaceAll('_', ' ').toLowerCase() ==
              _roleFilter.toLowerCase();

      return matchesSearch && matchesRole;
    }).toList();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setRoleFilter(String role) {
    _roleFilter = role;
    notifyListeners();
  }

  Future<void> fetchAgents() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // 1. Fetch team performance members (API 1: GET /api/admin/team-performance)
      List<AgentModel> rawAgents = [];
      try {
        final teamMembers = await _service.getTeamPerformance();
        rawAgents = teamMembers.map((m) => AgentModel.fromTeamMember(m)).toList();
      } catch (e) {
        debugPrint('getTeamPerformance failed, fallback to getAgentsStaff: $e');
        rawAgents = await _service.getAgentsStaff();
      }

      // 2. Also fetch getAgentsStaff to merge staff areas if team performance doesn't include area
      List<AgentModel> staffAgents = [];
      try {
        staffAgents = await _service.getAgentsStaff();
      } catch (e) {
        debugPrint('getAgentsStaff for area merge error: $e');
      }

      // 3. Fetch employee commissions (API 2: GET /api/commission-config/employees)
      List<EmployeeCommissionModel> commissions = [];
      try {
        commissions = await _service.getEmployeeCommissions();
      } catch (e) {
        debugPrint('getEmployeeCommissions failed: $e');
      }

      // 4. Fetch agents with areas (GET /api/admin/agents-with-areas)
      Map<String, List<String>> agentsWithAreasMap = {};
      try {
        agentsWithAreasMap = await _service.getAgentsWithAreas();
      } catch (e) {
        debugPrint('getAgentsWithAreas failed: $e');
      }

      // 5. Match maps strictly by _id and fallback by email
      final Map<String, EmployeeCommissionModel> commissionMap = {
        for (final emp in commissions) emp.id: emp,
      };

      final Map<String, AgentModel> staffMapById = {
        for (final s in staffAgents) s.id: s,
      };
      final Map<String, AgentModel> staffMapByEmail = {
        for (final s in staffAgents) s.email.toLowerCase(): s,
      };

      // 6. Enrich agents
      _agents = await _enrichAgentMetrics(
        rawAgents,
        commissionMap,
        staffMapById,
        staffMapByEmail,
        agentsWithAreasMap,
      );
      _error = null;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      debugPrint('FETCH AGENTS ERROR: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<AgentModel>> _enrichAgentMetrics(
    List<AgentModel> rawAgents,
    Map<String, EmployeeCommissionModel> commissionMap,
    Map<String, AgentModel> staffMapById,
    Map<String, AgentModel> staffMapByEmail,
    Map<String, List<String>> agentsWithAreasMap,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      return rawAgents.map((agent) {
        // Commission Data matching by _id strictly
        final commissionData = commissionMap[agent.id];
        double commPercent = commissionData?.commissionPercentage ?? agent.commissionPercentage;

        // Default role fallback if percentage is missing
        if (commPercent <= 0) {
          final roleLower = agent.role.toLowerCase();
          if (roleLower.contains('sales')) {
            commPercent = 15.0;
          } else if (roleLower.contains('company')) {
            commPercent = 10.0;
          }
        }

        // Collection amount (totalCollection): Use backend authoritative value
        double totalColl = agent.totalCollection;
        if (totalColl == 0 && commissionData != null && commissionData.totalCollection > 0) {
          totalColl = commissionData.totalCollection;
        }

        // Commission Amount: Use backend authoritative value
        double calcCommission = agent.commission;
        if (calcCommission == 0 && commissionData != null && commissionData.commission > 0) {
          calcCommission = commissionData.commission;
        }
        if (calcCommission == 0 && totalColl > 0 && commPercent > 0) {
          calcCommission = (totalColl * commPercent) / 100;
        }

        // Area Merging:
        // Source A: rawAgent areas/area
        List<String> areasList = List<String>.from(agent.areas);
        String? displayArea = agent.area;

        // Source B: staffAgent areas/area by _id or email
        if (areasList.isEmpty && (displayArea == null || displayArea.trim().isEmpty)) {
          final staff = staffMapById[agent.id] ?? staffMapByEmail[agent.email.toLowerCase()];
          if (staff != null) {
            if (staff.areas.isNotEmpty) {
              areasList = List<String>.from(staff.areas);
            }
            if (staff.area != null && staff.area!.trim().isNotEmpty) {
              displayArea = staff.area!.trim();
            }
          }
        }

        // Source C: agentsWithAreasMap by _id
        if (areasList.isEmpty && (displayArea == null || displayArea.trim().isEmpty)) {
          final apiAreas = agentsWithAreasMap[agent.id];
          if (apiAreas != null && apiAreas.isNotEmpty) {
            areasList = List<String>.from(apiAreas);
            displayArea = apiAreas.join(', ');
          }
        }

        // Source D: SharedPreferences fallback by _id or email
        if (areasList.isEmpty && (displayArea == null || displayArea.trim().isEmpty)) {
          final emailLower = agent.email.toLowerCase();
          final savedAreaById = prefs.getString('assigned_area_${agent.id}');
          final savedAreaByEmail = prefs.getString('assigned_area_$emailLower');
          final savedArea = (savedAreaById != null && savedAreaById.trim().isNotEmpty)
              ? savedAreaById
              : savedAreaByEmail;

          if (savedArea != null && savedArea.trim().isNotEmpty) {
            displayArea = savedArea.trim();
            areasList = [savedArea.trim()];
          }
        }

        if (displayArea == null && areasList.isNotEmpty) {
          displayArea = areasList.join(', ');
        }

        return agent.copyWith(
          totalCollection: totalColl,
          commission: calcCommission,
          commissionPercentage: commPercent,
          areas: areasList,
          area: displayArea,
        );
      }).toList();
    } catch (e) {
      debugPrint('ENRICH METRICS ERROR: $e');
      return rawAgents;
    }
  }

  Future<bool> registerUser({
    required String name,
    required String email,
    required String password,
    required String phone,
    required String role,
  }) async {
    _isRegistering = true;
    _error = null;
    _successMessage = null;
    notifyListeners();

    try {
      final request = RegisterUserRequest(
        name: name,
        email: email,
        password: password,
        phone: phone,
        role: role,
      );

      final response = await _service.registerAgentStaff(request);
      _successMessage = response.message.isNotEmpty
          ? response.message
          : 'User registered successfully!';

      await fetchAgents();
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      debugPrint('REGISTER ERROR: $e');
      return false;
    } finally {
      _isRegistering = false;
      notifyListeners();
    }
  }

  Future<bool> changePassword(String userId, String newPassword) async {
    _error = null;
    try {
      final success = await _service.changeUserPassword(userId, newPassword);
      if (success) {
        _successMessage = 'Password updated successfully';
        notifyListeners();
      }
      return success;
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      notifyListeners();
      return false;
    }
  }

  Future<bool> assignArea(String userId, String area) async {
    _error = null;
    bool success = false;
    try {
      success = await _service.assignArea(userId: userId, area: area);
      if (success) {
        _successMessage = 'Area assigned successfully';
      }
    } catch (e) {
      debugPrint('ASSIGN AREA API ERROR: $e');
      _error = e.toString().replaceAll('Exception: ', '');
    }

    // Persist locally so area survives refreshes/restarts
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('assigned_area_$userId', area);
    } catch (prefErr) {
      debugPrint('SAVE AREA PREF ERROR: $prefErr');
    }

    // Optimistically update local list state
    _agents = _agents.map((agent) {
      if (agent.id == userId) {
        final updatedAreas = List<String>.from(agent.areas);
        if (!updatedAreas.contains(area)) {
          updatedAreas.add(area);
        }
        return agent.copyWith(
          areas: updatedAreas,
          area: updatedAreas.join(', '),
        );
      }
      return agent;
    }).toList();

    notifyListeners();
    return success;
  }
}
