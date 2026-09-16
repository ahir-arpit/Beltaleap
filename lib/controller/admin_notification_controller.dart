import 'package:flutter/foundation.dart';
import '../model/admin_notification_model.dart';
import '../services/admin_notification_service.dart';

class AdminNotificationController extends ChangeNotifier {
  final AdminNotificationService _service = AdminNotificationService();

  List<AdminNotification> _notifications = [];
  bool _isLoading = false;
  String _errorMessage = '';
  String _filterType = 'all'; // 'all', 'user', 'ticket'

  List<AdminNotification> get notifications {
    if (_filterType == 'all') return _notifications;
    return _notifications
        .where((n) => n.type.toLowerCase() == _filterType.toLowerCase())
        .toList();
  }

  List<AdminNotification> get rawNotifications => _notifications;
  bool get isLoading => _isLoading;
  String get errorMessage => _errorMessage;
  String get filterType => _filterType;
  int get userCount => _notifications.where((n) => n.type == 'user').length;
  int get ticketCount => _notifications.where((n) => n.type == 'ticket').length;

  void setFilterType(String type) {
    _filterType = type;
    notifyListeners();
  }

  Future<void> loadNotifications() async {
    _isLoading = true;
    _errorMessage = '';
    notifyListeners();

    try {
      final results = await _service.fetchNotifications();
      _notifications = results;
    } catch (e) {
      _errorMessage = 'Failed to load notifications: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await loadNotifications();
  }
}
