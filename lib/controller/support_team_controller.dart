import 'package:flutter/foundation.dart';
import '../model/support_team_model.dart';
import '../services/support_team_service.dart';

class SupportTeamController extends ChangeNotifier {
  final SupportTeamService _service = SupportTeamService();

  SupportTeamStats? _stats;
  List<SupportTicket> _tickets = [];
  bool _isLoading = false;
  String? _error;

  String _statusFilter = 'all';
  String _priorityFilter = 'all';

  SupportTeamStats? get stats => _stats;
  List<SupportTicket> get tickets => _tickets;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get statusFilter => _statusFilter;
  String get priorityFilter => _priorityFilter;

  List<SupportTicket> get filteredTickets {
    return _tickets.where((ticket) {
      if (_statusFilter != 'all') {
        final st = ticket.status.toLowerCase().replaceAll(' ', '_');
        final target = _statusFilter.toLowerCase().replaceAll(' ', '_');
        if (st != target) return false;
      }
      if (_priorityFilter != 'all') {
        if (ticket.priority.toLowerCase() != _priorityFilter.toLowerCase()) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  Future<void> fetchDashboard() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final results = await Future.wait([
        _service.getSupportTeamStats(),
        _service.getSupportTickets(),
      ]);

      _stats = results[0] as SupportTeamStats;
      _tickets = results[1] as List<SupportTicket>;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setStatusFilter(String status) async {
    _statusFilter = status;
    notifyListeners();
    // Also fetch from API if specific status is selected
    if (status != 'all') {
      try {
        final fetched = await _service.getSupportTickets(status: status);
        _tickets = fetched;
        notifyListeners();
      } catch (_) {}
    }
  }

  void setPriorityFilter(String priority) {
    _priorityFilter = priority;
    notifyListeners();
  }

  Future<void> refresh() async {
    await fetchDashboard();
  }

  Future<bool> lockTicket(String ticketId) async {
    try {
      await _service.lockTicket(ticketId);
      await fetchDashboard();
      return true;
    } catch (e) {
      debugPrint('Error locking ticket: $e');
      return false;
    }
  }

  Future<bool> unlockTicket(String ticketId) async {
    try {
      await _service.unlockTicket(ticketId);
      await fetchDashboard();
      return true;
    } catch (e) {
      debugPrint('Error unlocking ticket: $e');
      return false;
    }
  }

  Future<bool> updateStatus(String ticketId, String newStatus) async {
    try {
      await _service.updateTicketStatus(ticketId, newStatus);
      await fetchDashboard();
      return true;
    } catch (e) {
      debugPrint('Error updating ticket status: $e');
      return false;
    }
  }

  Future<SupportTicket?> fetchTicketDetail(String ticketId) async {
    try {
      final detail = await _service.getTicketDetail(ticketId);
      final index = _tickets.indexWhere((t) => t.id == ticketId);
      if (index != -1) {
        _tickets[index] = detail;
        notifyListeners();
      }
      return detail;
    } catch (e) {
      debugPrint('Error fetching ticket detail: $e');
      return null;
    }
  }

  Future<SupportTicket?> sendResponse(String ticketId, String message) async {
    try {
      await _service.sendTicketResponse(ticketId, message);
      final updatedTicket = await fetchTicketDetail(ticketId);
      await fetchDashboard();
      return updatedTicket ??
          _tickets.firstWhere(
            (t) => t.id == ticketId,
            orElse: () => _tickets.first,
          );
    } catch (e) {
      debugPrint('Error sending ticket response: $e');
      return null;
    }
  }
}
