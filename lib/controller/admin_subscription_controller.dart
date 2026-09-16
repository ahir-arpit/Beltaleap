import 'package:flutter/material.dart';
import '../model/admin_subscription_model.dart';
import '../model/subscription_plan_model.dart';
import '../services/admin_subscription_service.dart';

class AdminSubscriptionController extends ChangeNotifier {
  final AdminSubscriptionService _service = AdminSubscriptionService();

  List<UserSubscription> _users = [];
  bool _isLoading = false;
  String? _errorMessage;

  String _selectedStatusFilter = 'All'; // All, Active, Expired, Pending, No Sub
  String _searchQuery = '';
  final Set<String> _selectedUserIds = {};

  SubscriptionHistory? _selectedHistory;
  bool _isHistoryLoading = false;

  bool _showAuditLogs = false;
  final List<SubscriptionAuditLog> _auditLogs = [];

  int _currentPage = 1;
  final int _itemsPerPage = 20;

  int get currentPage => _currentPage;
  int get itemsPerPage => _itemsPerPage;
  int get totalPages {
    final count = _filteredUsers().length;
    if (count == 0) return 1;
    return (count / _itemsPerPage).ceil();
  }

  List<UserSubscription> get users => paginatedUsers;
  List<UserSubscription> get allFilteredUsers => _filteredUsers();
  List<UserSubscription> get paginatedUsers {
    final filtered = _filteredUsers();
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    if (startIndex >= filtered.length) return [];
    return filtered.skip(startIndex).take(_itemsPerPage).toList();
  }

  List<UserSubscription> get rawUsers => _users;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  String get selectedStatusFilter => _selectedStatusFilter;
  String get searchQuery => _searchQuery;
  Set<String> get selectedUserIds => _selectedUserIds;

  SubscriptionHistory? get selectedHistory => _selectedHistory;
  bool get isHistoryLoading => _isHistoryLoading;

  bool get showAuditLogs => _showAuditLogs;
  List<SubscriptionAuditLog> get auditLogs => _auditLogs;

  int get totalSubsCount => _users.length;
  int get activeSubsCount =>
      _users.where((u) => u.effectiveStatus == 'active').length;
  int get expiredSubsCount => _users
      .where((u) => u.effectiveStatus == 'expired' || u.daysLeft <= 0)
      .length;
  int get pendingSubsCount =>
      _users.where((u) => u.effectiveStatus == 'pending').length;
  int get noSubCount =>
      _users.where((u) => u.effectiveStatus == 'no_sub' || u.subscription == null).length;
  int get expiringSubsCount =>
      _users.where((u) => u.daysLeft > 0 && u.daysLeft <= 7).length;
  double get totalRevenue =>
      _users.fold(0.0, (prev, u) => prev + (u.subscription?.amount ?? 0.0));

  List<UserSubscription> _filteredUsers() {
    return _users.where((u) {
      final status = u.effectiveStatus;
      bool statusMatches = true;
      if (_selectedStatusFilter == 'Active') {
        statusMatches = status == 'active';
      } else if (_selectedStatusFilter == 'Expired') {
        statusMatches = status == 'expired' || u.daysLeft <= 0;
      } else if (_selectedStatusFilter == 'Pending') {
        statusMatches = status == 'pending';
      } else if (_selectedStatusFilter == 'No Sub') {
        statusMatches = u.subscription == null || status == 'no_sub';
      }

      bool searchMatches = true;
      if (_searchQuery.isNotEmpty) {
        final query = _searchQuery.toLowerCase();
        searchMatches =
            u.name.toLowerCase().contains(query) ||
            u.email.toLowerCase().contains(query) ||
            u.phone.toLowerCase().contains(query) ||
            (u.subscription?.plan.toLowerCase().contains(query) ?? false);
      }

      return statusMatches && searchMatches;
    }).toList();
  }

  void nextPage() {
    if (_currentPage < totalPages) {
      _currentPage++;
      notifyListeners();
    }
  }

  void prevPage() {
    if (_currentPage > 1) {
      _currentPage--;
      notifyListeners();
    }
  }

  void setPage(int page) {
    if (page >= 1 && page <= totalPages) {
      _currentPage = page;
      notifyListeners();
    }
  }

  void setStatusFilter(String filter) {
    _selectedStatusFilter = filter;
    _currentPage = 1;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _currentPage = 1;
    notifyListeners();
  }

  void toggleUserSelection(String userId) {
    if (_selectedUserIds.contains(userId)) {
      _selectedUserIds.remove(userId);
    } else {
      _selectedUserIds.add(userId);
    }
    notifyListeners();
  }

  void selectAllUsers(bool select) {
    if (select) {
      _selectedUserIds.addAll(users.map((u) => u.userId));
    } else {
      _selectedUserIds.clear();
    }
    notifyListeners();
  }

  void toggleAuditLogsView(bool show) {
    _showAuditLogs = show;
    notifyListeners();
  }

  void clearHistory() {
    _selectedHistory = null;
    notifyListeners();
  }

  Future<void> fetchUsers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await _service.getAllUsersWithSubscription(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
      );
      _users = res;
      debugPrint(
        'FETCHED SUBSCRIPTION USERS TOTAL: ${_users.length} | ACTIVE: $activeSubsCount | EXPIRED: $expiredSubsCount',
      );
      for (final user in _users) {
        debugPrint(
          'USER: ${user.name} | STATUS: ${user.effectiveStatus} (raw sub status: ${user.subscription?.status})',
        );
      }
    } catch (e) {
      _errorMessage = 'Failed to load subscription users: $e';
      _users = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> pauseSubscription(String userId, String reason) async {
    final success = await _service.pauseSubscription(
      userId: userId,
      reason: reason,
    );
    if (success) {
      _updateUserStatus(userId, 'paused');
      _addAuditLog(
        action: 'Pause Subscription',
        userId: userId,
        details: 'Reason: $reason',
      );
      await fetchUsers();
    }
    return success;
  }

  Future<bool> resumeSubscription(String userId) async {
    final success = await _service.resumeSubscription(userId);
    if (success) {
      _updateUserStatus(userId, 'active');
      _addAuditLog(
        action: 'Resume Subscription',
        userId: userId,
        details: 'Resumed by admin',
      );
      await fetchUsers();
    }
    return success;
  }

  Future<bool> addExtraDays({
    required String userId,
    required int days,
    required String reason,
  }) async {
    final success = await _service.addExtraDays(
      userId: userId,
      days: days,
      reason: reason,
    );
    if (success) {
      _extendUserDays(userId, days);
      _addAuditLog(
        action: 'Add Extra Days',
        userId: userId,
        details: 'Days: $days\nReason: $reason',
      );
      await fetchUsers();
    }
    return success;
  }

  Future<int> bulkAddExtraDays({
    required int days,
    required String reason,
  }) async {
    int successCount = 0;
    for (final userId in _selectedUserIds) {
      final ok = await addExtraDays(userId: userId, days: days, reason: reason);
      if (ok) successCount++;
    }
    _selectedUserIds.clear();
    notifyListeners();
    return successCount;
  }

  Future<bool> assignSubscriptionPlan({
    required String userId,
    required SubscriptionPlan plan,
  }) async {
    final amount = plan.discountPrice > 0 ? plan.discountPrice : plan.mrp;
    final duration = plan.duration > 0 ? plan.duration : 12;

    final ok = await _service.assignSubscriptionPlan(
      userId: userId,
      planId: plan.id,
      planName: plan.name,
      amount: amount,
      durationMonths: duration,
    );

    if (!ok) return false;

    final index = _users.indexWhere((u) => u.userId == userId);
    if (index != -1) {
      final old = _users[index];
      final startDate = DateTime.now();
      final endDate = startDate.add(
        Duration(days: duration * 30 + plan.bonusDays),
      );

      _users[index] = UserSubscription(
        userId: old.userId,
        name: old.name,
        email: old.email,
        phone: old.phone,
        subscriptionStatus: 'active',
        subscription: SubscriptionInfo(
          id: plan.id,
          plan: plan.name,
          status: 'active',
          amount: amount,
          startDate: startDate,
          endDate: endDate,
        ),
      );
      _addAuditLog(
        action: 'Add Subscription',
        userId: userId,
        details: 'Sub: ${plan.name}',
      );
      notifyListeners();
    }

    await fetchUsers();
    return true;
  }

  Future<void> fetchSubscriptionHistory(String ownerId) async {
    _isHistoryLoading = true;
    _selectedHistory = null;
    notifyListeners();

    try {
      final res = await _service.getSubscriptionHistory(ownerId);
      final userMatch = _users.firstWhere(
        (u) => u.userId == ownerId,
        orElse: () => UserSubscription(
          userId: ownerId,
          name: 'User',
          email: '',
        ),
      );

      if (res != null) {
        _selectedHistory = SubscriptionHistory(
          ownerId: res.ownerId.isNotEmpty ? res.ownerId : ownerId,
          name: res.name != 'User' ? res.name : userMatch.name,
          totalRevenue: res.totalRevenue,
          totalDiscount: res.totalDiscount,
          totalProfit: res.totalProfit,
          subscriptions: res.subscriptions,
        );
      } else {
        _selectedHistory = SubscriptionHistory(
          ownerId: ownerId,
          name: userMatch.name,
          totalRevenue: 0.0,
          totalDiscount: 0.0,
          totalProfit: 0.0,
          subscriptions: [],
        );
      }
    } catch (e) {
      debugPrint('FETCH SUBSCRIPTION HISTORY ERROR: $e');
      _selectedHistory = null;
    } finally {
      _isHistoryLoading = false;
      notifyListeners();
    }
  }

  void _updateUserStatus(String userId, String newStatus) {
    final index = _users.indexWhere((u) => u.userId == userId);
    if (index != -1) {
      final old = _users[index];
      if (old.subscription != null) {
        _users[index] = UserSubscription(
          userId: old.userId,
          name: old.name,
          email: old.email,
          phone: old.phone,
          subscription: SubscriptionInfo(
            id: old.subscription!.id,
            plan: old.subscription!.plan,
            status: newStatus,
            amount: old.subscription!.amount,
            startDate: old.subscription!.startDate,
            endDate: old.subscription!.endDate,
          ),
        );
        notifyListeners();
      }
    }
  }

  void _extendUserDays(String userId, int days) {
    final index = _users.indexWhere((u) => u.userId == userId);
    if (index != -1) {
      final old = _users[index];
      if (old.subscription != null) {
        final currentEnd = old.subscription!.endDate ?? DateTime.now();
        final newEnd = currentEnd.add(Duration(days: days));
        _users[index] = UserSubscription(
          userId: old.userId,
          name: old.name,
          email: old.email,
          phone: old.phone,
          subscription: SubscriptionInfo(
            id: old.subscription!.id,
            plan: old.subscription!.plan,
            status: old.subscription!.status,
            amount: old.subscription!.amount,
            startDate: old.subscription!.startDate,
            endDate: newEnd,
          ),
        );
        notifyListeners();
      }
    }
  }

  void _addAuditLog({
    required String action,
    required String userId,
    required String details,
  }) {
    final user = _users.firstWhere(
      (u) => u.userId == userId,
      orElse: () => _users.first,
    );
    _auditLogs.insert(
      0,
      SubscriptionAuditLog(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        date: _formatCurrentTime(),
        adminName: 'Admin',
        adminEmail: 'ad@gmail.com',
        action: action,
        targetUser: user.name,
        targetEmail: user.email,
        details: details,
        status: 'SUCCESS',
      ),
    );
  }

  String _formatCurrentTime() {
    final now = DateTime.now();
    return '${now.day} Aug ${now.year}, ${now.hour}:${now.minute < 10 ? '0' : ''}${now.minute}';
  }
}
