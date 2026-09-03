import 'package:flutter/foundation.dart';
import 'package:salon_app/model/order_model.dart';
import 'package:salon_app/services/order_service.dart';

class OrderController extends ChangeNotifier {
  final OrderService _service = OrderService();

  List<ShopOrderModel> _orders = [];
  bool _isLoading = false;
  String? _error;
  String _selectedStatus = 'all';

  List<ShopOrderModel> get orders => _orders;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedStatus => _selectedStatus;

  int get totalOrdersCount => _orders.length;

  Future<void> fetchOrders({String? status}) async {
    if (status != null) {
      _selectedStatus = status;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _orders = await _service.getReceivedOrders(status: _selectedStatus);
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setStatusFilter(String status) {
    if (_selectedStatus == status.toLowerCase()) return;
    _selectedStatus = status.toLowerCase();
    fetchOrders(status: _selectedStatus);
  }

  Future<bool> updateStatus(String orderId, String newStatus) async {
    try {
      final success = await _service.updateOrderStatus(orderId, newStatus);
      if (success) {
        final index = _orders.indexWhere((o) => o.id == orderId);
        if (index != -1) {
          final old = _orders[index];
          _orders[index] = ShopOrderModel(
            id: old.id,
            buyer: old.buyer,
            seller: old.seller,
            items: old.items,
            address: old.address,
            totalAmount: old.totalAmount,
            status: newStatus.toLowerCase(),
            notes: old.notes,
            createdAt: old.createdAt,
          );
        }
        notifyListeners();
      }
      return success;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  Future<void> refresh() async => fetchOrders(status: _selectedStatus);
}
