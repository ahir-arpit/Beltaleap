import 'package:flutter/material.dart';
import '../model/subscription_audit_log_model.dart';
import '../services/subscription_audit_service.dart';

class SubscriptionAuditController with ChangeNotifier {
  final SubscriptionAuditService _service = SubscriptionAuditService();

  List<SubscriptionAuditLog> _logs = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Selected Action filter (e.g. 'all', 'add_days', 'pause', 'resume', 'activate')
  String _selectedActionFilter = 'all';

  List<SubscriptionAuditLog> get logs => _logs;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get selectedActionFilter => _selectedActionFilter;

  List<SubscriptionAuditLog> get filteredLogs {
    if (_selectedActionFilter == 'all') {
      return _logs;
    }

    final target = _selectedActionFilter
        .toLowerCase()
        .trim()
        .replaceAll(' ', '_')
        .replaceAll('-', '_');

    return _logs.where((log) {
      final act = log.actionType
          .toLowerCase()
          .trim()
          .replaceAll(' ', '_')
          .replaceAll('-', '_');
      return act == target || act.contains(target);
    }).toList();
  }

  void setSelectedActionFilter(String filter) {
    _selectedActionFilter = filter;
    notifyListeners();
    // Also re-fetch if actionType filter is passed via API
    fetchAuditLogs(actionType: filter);
  }

  Future<void> fetchAuditLogs({String? actionType}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final typeToPass = (actionType ?? _selectedActionFilter) == 'all'
          ? null
          : (actionType ?? _selectedActionFilter);
      _logs = await _service.getAuditLogs(actionType: typeToPass);
    } catch (e) {
      _errorMessage = 'Failed to fetch audit logs: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
