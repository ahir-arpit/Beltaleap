import 'package:flutter/material.dart';
import 'package:salon_app/model/support_ticket_model.dart';
import 'package:salon_app/services/api_services.dart';

class SupportController extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<SupportTicket> _tickets = [];
  SupportTicket? _selectedTicket;
  bool _isLoading = false;
  bool _isCreating = false;
  bool _isReplying = false;
  String? _errorMessage;
  String? _successMessage;
  String _selectedStatusFilter = 'all';

  // Getters
  List<SupportTicket> get tickets => _tickets;
  SupportTicket? get selectedTicket => _selectedTicket;
  bool get isLoading => _isLoading;
  bool get isCreating => _isCreating;
  bool get isReplying => _isReplying;
  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;
  String get selectedStatusFilter => _selectedStatusFilter;

  Future<void> fetchTickets({String? status}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final filter = status ?? _selectedStatusFilter;
      _tickets = await _apiService.getSupportTickets(status: filter);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setStatusFilter(String status) {
    _selectedStatusFilter = status;
    fetchTickets(status: status);
  }

  Future<bool> createTicket({
    required String subject,
    required String description,
    String category = 'general',
    String priority = 'medium',
  }) async {
    _isCreating = true;
    _errorMessage = null;
    _successMessage = null;
    notifyListeners();

    try {
      final req = CreateTicketRequest(
        subject: subject,
        description: description,
        category: category,
        priority: priority,
      );
      final newTicket = await _apiService.createSupportTicket(req);
      _tickets.insert(0, newTicket);
      _successMessage = 'Support ticket created successfully';
      _isCreating = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isCreating = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> fetchTicketDetail(String ticketId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _selectedTicket = await _apiService.getSupportTicketById(ticketId);
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> sendResponse(String ticketId, String message) async {
    if (message.trim().isEmpty) return false;
    _isReplying = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final updatedTicket = await _apiService.addSupportTicketResponse(ticketId, message.trim());
      _selectedTicket = updatedTicket;

      final index = _tickets.indexWhere((t) => t.id == ticketId);
      if (index != -1) {
        _tickets[index] = updatedTicket;
      }

      _isReplying = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isReplying = false;
      notifyListeners();
      return false;
    }
  }
}
