import 'package:flutter/material.dart';
import '../model/admin_user_model.dart';
import '../model/admin_user_action_models.dart';
import '../services/admin_user_service.dart';

class AdminUsersController extends ChangeNotifier {
  final AdminUserService _service;

  AdminUsersController({AdminUserService? service})
      : _service = service ?? AdminUserService();

  List<AdminUserModel> _users = [];
  List<AdminUserModel> _filteredUsers = [];

  bool _isLoading = false;
  String? _error;

  String _searchText = '';
  String _selectedRole = 'All'; // Options: 'All', 'Owner', 'Team'
  String _selectedSort = 'Newest'; // Options: 'Newest', 'Oldest', 'Subscription'
  bool _isGridView = true;

  List<AdminUserModel> get users => _users;
  List<AdminUserModel> get filteredUsers => _filteredUsers;
  bool get isLoading => _isLoading;
  String? get error => _error;

  String get searchText => _searchText;
  String get selectedRole => _selectedRole;
  String get selectedSort => _selectedSort;
  bool get isGridView => _isGridView;

  // Counts for filter bar
  int get totalCount => _users.length;

  static bool _isOwnerRole(String role) {
    final r = role.trim().toLowerCase();
    return r == 'owner' || r == 'salon_owner';
  }

  static bool _isTeamRole(String role) {
    final r = role.trim().toLowerCase();
    if (_isOwnerRole(r)) return false;
    if (r == 'user' ||
        r == 'client' ||
        r == 'customer' ||
        r == 'guest' ||
        r.contains('agent') ||
        r.contains('salesperson')) return false;
    return r == 'team' ||
        r == 'staff' ||
        r == 'manager' ||
        r == 'employee' ||
        r == 'worker' ||
        r == 'barber' ||
        r == 'stylist' ||
        r.contains('staff') ||
        r.contains('team') ||
        r.contains('employee');
  }

  int get ownerCount => _users
      .where((u) => _isOwnerRole(u.role))
      .length;

  int get teamCount => _users
      .where((u) => _isTeamRole(u.role))
      .length;

  int get activeCount => _users.where((u) => u.isActive).length;

  String get activePercentage {
    if (_users.isEmpty) return '0%';
    final pct = (activeCount / _users.length) * 100;
    return '${pct.round()}%';
  }

  void toggleViewMode() {
    _isGridView = !_isGridView;
    notifyListeners();
  }

  Future<void> fetchUsers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final result = await _service.getUsers();
      _users = result;
      _error = null;
      applyFilters();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      print("FETCH USERS ERROR: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchText(String value) {
    _searchText = value;
    applyFilters();
  }

  void setRoleFilter(String role) {
    _selectedRole = role;
    applyFilters();
  }

  void setSortOption(String sort) {
    _selectedSort = sort;
    applyFilters();
  }

  void applyFilters() {
    List<AdminUserModel> result = List.from(_users);

    // Search filter (Name, Email, Phone)
    final search = _searchText.trim().toLowerCase();
    if (search.isNotEmpty) {
      result = result.where((user) {
        return user.name.toLowerCase().contains(search) ||
            user.email.toLowerCase().contains(search) ||
            user.phone.toLowerCase().contains(search);
      }).toList();
    }

    // Role filter
    if (_selectedRole == 'Owner') {
      result = result
          .where((user) => _isOwnerRole(user.role))
          .toList();
    } else if (_selectedRole == 'Team') {
      result = result
          .where((user) => _isTeamRole(user.role))
          .toList();
    }

    // Sort options
    if (_selectedSort == 'Newest') {
      result.sort((a, b) =>
          (b.createdAt ?? DateTime(2000)).compareTo(a.createdAt ?? DateTime(2000)));
    } else if (_selectedSort == 'Oldest') {
      result.sort((a, b) =>
          (a.createdAt ?? DateTime(2000)).compareTo(b.createdAt ?? DateTime(2000)));
    } else if (_selectedSort == 'Subscription') {
      result.sort((a, b) {
        final subA = a.subscription ?? '';
        final subB = b.subscription ?? '';
        return subA.compareTo(subB);
      });
    }

    _filteredUsers = result;
    notifyListeners();
  }

  // Action API Helpers

  // 1. Subscription History
  Future<SubscriptionHistoryResponse> getSubscriptionHistory(String ownerId) {
    return _service.getSubscriptionHistory(ownerId);
  }

  // 2. Payment History
  Future<PaymentHistoryResponse> getPaymentHistory(String ownerId) {
    return _service.getPaymentHistory(ownerId);
  }

  // 3. Get Admin Controls
  Future<AdminControlsModel> getAdminControls(String userId) {
    return _service.getAdminControls(userId);
  }

  // 4. Update Admin Controls
  Future<bool> updateAdminControls(String userId, AdminControlsModel controls) {
    return _service.updateAdminControls(userId, controls);
  }

  // 5. Toggle Status / Deactivate
  Future<bool> toggleUserStatus(String userId) async {
    final newStatus = await _service.toggleUserStatus(userId);
    await fetchUsers();
    return newStatus;
  }

  // 6. Edit User
  Future<bool> updateUser({
    required String userId,
    required String name,
    required String email,
    required String phone,
    String? password,
    bool? isActive,
  }) async {
    await _service.updateUser(
      userId: userId,
      name: name,
      email: email,
      phone: phone,
      password: password,
      isActive: isActive,
    );
    await fetchUsers();
    return true;
  }

  // 7. Delete User
  Future<bool> deleteUser(String userId) async {
    final success = await _service.deleteUser(userId);
    if (success) {
      await fetchUsers();
    }
    return success;
  }
}
