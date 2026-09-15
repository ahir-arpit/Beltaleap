import 'package:flutter/material.dart';
import '../model/support_ticket_model.dart';
import '../services/support_api.dart';

class SupportController extends ChangeNotifier {
  final SupportApi _api;

  SupportController({SupportApi? api}) : _api = api ?? SupportApi();

  List<SupportTicket> _tickets = [];
  SupportTicket? _selectedTicket;
  SupportPagination? _pagination;

  bool _isLoading = false;
  bool _isCreating = false;
  bool _isReplying = false;
  bool _isUpdatingStatus = false;

  String? _errorMessage;
  String? _successMessage;

  final TextEditingController searchController = TextEditingController();
  String _selectedStatus = 'All Status';
  String _selectedCategory = 'All Categories';
  String _selectedPriority = 'All Priorities';

  int _currentPage = 1;
  final int _itemsPerPage = 10;

  // Getters
  int get currentPage => _currentPage;
  int get itemsPerPage => _itemsPerPage;
  int get totalPages {
    if (_tickets.isEmpty) return 1;
    return (_tickets.length / _itemsPerPage).ceil();
  }
  int get totalItems => _tickets.length;

  List<SupportTicket> get tickets {
    final startIndex = (_currentPage - 1) * _itemsPerPage;
    if (startIndex >= _tickets.length) return [];
    return _tickets.skip(startIndex).take(_itemsPerPage).toList();
  }
  List<SupportTicket> get allTickets => _tickets;
  SupportTicket? get selectedTicket => _selectedTicket;
  SupportPagination? get pagination => _pagination;

  bool get isLoading => _isLoading;
  bool get isCreating => _isCreating;
  bool get isReplying => _isReplying;
  bool get isUpdatingStatus => _isUpdatingStatus;

  String? get errorMessage => _errorMessage;
  String? get successMessage => _successMessage;

  String get selectedStatus => _selectedStatus;
  String get selectedCategory => _selectedCategory;
  String get selectedPriority => _selectedPriority;

  void setSelectedStatus(String val) {
    _selectedStatus = val;
    _currentPage = 1;
    fetchTickets();
  }

  void setSelectedCategory(String val) {
    _selectedCategory = val;
    _currentPage = 1;
    fetchTickets();
  }

  void setSelectedPriority(String val) {
    _selectedPriority = val;
    _currentPage = 1;
    fetchTickets();
  }

  void resetFilters() {
    searchController.clear();
    _selectedStatus = 'All Status';
    _selectedCategory = 'All Categories';
    _selectedPriority = 'All Priorities';
    _currentPage = 1;
    fetchTickets();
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

  Future<void> fetchTickets({int page = 1, String? token}) async {
    _isLoading = true;
    _errorMessage = null;
    _currentPage = 1;
    notifyListeners();

    try {
      final responseMap = await _api.getTickets(
        token: token,
        search: searchController.text.trim(),
        status: _selectedStatus,
        category: _selectedCategory,
        priority: _selectedPriority,
        page: page,
      );

      final res = SupportTicketResponse.fromJson(responseMap);
      _tickets = res.data;
      _pagination = res.pagination;

      debugPrint('========== PARSED TICKETS ==========');
      for (final item in _tickets) {
        debugPrint(
          'Ticket: ${item.id} | '
          'Status: ${item.status} | '
          'Priority: ${item.priority}',
        );
      }
      debugPrint('====================================');
    } catch (e) {
      debugPrint('Error fetching support tickets: $e');
      _errorMessage = 'Failed to load support tickets';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> fetchTicketDetail(String ticketId, {String? token}) async {
    final index = _tickets.indexWhere((t) => t.id == ticketId);
    if (index != -1) {
      _selectedTicket = _tickets[index];
    } else if (_selectedTicket?.id != ticketId) {
      _selectedTicket = null;
    }

    _isLoading = _selectedTicket == null;
    _errorMessage = null;
    notifyListeners();

    try {
      final detail = await _api.getTicketById(ticketId, token: token);
      if (detail != null) {
        _selectedTicket = detail;
        if (index != -1) {
          _tickets[index] = detail;
        }
      }
    } catch (e) {
      debugPrint('Error fetching ticket detail: $e');
      if (_selectedTicket == null) {
        _errorMessage = 'Failed to load ticket details';
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createTicket({
    required String subject,
    required String description,
    String category = 'account',
    String priority = 'medium',
    String? token,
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
      final newTicket = await _api.createTicket(req, token: token);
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

  Future<bool> updateTicketStatus(String ticketId, String newStatus, {String? token}) async {
    _isUpdatingStatus = true;
    notifyListeners();

    final cleanStatus = newStatus.trim().toLowerCase();

    try {
      await _api.updateStatus(ticketId, cleanStatus, token: token);
    } catch (e) {
      debugPrint('Error updating ticket status: $e');
    }

    final now = DateTime.now();
    final index = _tickets.indexWhere((t) => t.id == ticketId);
    if (index != -1) {
      final old = _tickets[index];
      _tickets[index] = SupportTicket(
        id: old.id,
        ticketId: old.ticketId,
        subject: old.subject,
        description: old.description,
        category: old.category,
        priority: old.priority,
        status: cleanStatus,
        user: old.user,
        business: old.business,
        assignedTo: old.assignedTo,
        createdAt: old.createdAt,
        updatedAt: now,
        resolvedAt: cleanStatus == 'resolved' ? (old.resolvedAt ?? now) : old.resolvedAt,
        lockedAt: old.lockedAt,
        responses: old.responses,
      );
    }

    if (_selectedTicket != null && _selectedTicket!.id == ticketId) {
      _selectedTicket = SupportTicket(
        id: _selectedTicket!.id,
        ticketId: _selectedTicket!.ticketId,
        subject: _selectedTicket!.subject,
        description: _selectedTicket!.description,
        category: _selectedTicket!.category,
        priority: _selectedTicket!.priority,
        status: cleanStatus,
        user: _selectedTicket!.user,
        business: _selectedTicket!.business,
        assignedTo: _selectedTicket!.assignedTo,
        createdAt: _selectedTicket!.createdAt,
        updatedAt: now,
        resolvedAt: cleanStatus == 'resolved' ? (_selectedTicket!.resolvedAt ?? now) : _selectedTicket!.resolvedAt,
        lockedAt: _selectedTicket!.lockedAt,
        responses: _selectedTicket!.responses,
      );
    }

    _isUpdatingStatus = false;
    notifyListeners();
    return true;
  }

  Future<bool> sendResponse(String ticketId, String message, {String? token}) async {
    if (message.trim().isEmpty) return false;
    _isReplying = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final newResp = TicketResponse(
        id: 'resp_${DateTime.now().millisecondsSinceEpoch}',
        message: message.trim(),
        sender: SupportUser(id: 'admin_me', name: 'You (Admin)', email: 'admin@example.com', role: 'admin'),
        senderRole: 'admin',
        createdAt: DateTime.now(),
      );

      final apiResult = await _api.sendReply(ticketId, message.trim(), token: token);

      if (_selectedTicket != null && _selectedTicket!.id == ticketId) {
        final currentResponses = List<TicketResponse>.from(_selectedTicket!.responses);
        final TicketResponse addedResponse = (apiResult != null && apiResult.responses.isNotEmpty)
            ? apiResult.responses.last
            : newResp;
        currentResponses.add(addedResponse);

        final newStatus = _selectedTicket!.status.toLowerCase() == 'open'
            ? 'in_progress'
            : _selectedTicket!.status;

        _selectedTicket = SupportTicket(
          id: _selectedTicket!.id,
          ticketId: _selectedTicket!.ticketId,
          subject: _selectedTicket!.subject,
          description: _selectedTicket!.description,
          category: _selectedTicket!.category,
          priority: _selectedTicket!.priority,
          status: newStatus,
          createdAt: _selectedTicket!.createdAt,
          updatedAt: DateTime.now(),
          resolvedAt: _selectedTicket!.resolvedAt,
          lockedAt: _selectedTicket!.lockedAt,
          user: _selectedTicket!.user,
          business: _selectedTicket!.business,
          assignedTo: _selectedTicket!.assignedTo,
          responses: currentResponses,
        );

        final index = _tickets.indexWhere((t) => t.id == ticketId);
        if (index != -1) {
          _tickets[index] = _selectedTicket!;
        }
      }

      _isReplying = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error sending reply: $e');
      _isReplying = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTicket(String ticketId, {String? token}) async {
    try {
      final success = await _api.deleteTicket(ticketId, token: token);
      if (success) {
        _tickets.removeWhere((t) => t.id == ticketId);
        notifyListeners();
      }
      return success;
    } catch (e) {
      debugPrint('Error deleting ticket: $e');
      return false;
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
