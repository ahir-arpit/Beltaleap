import 'package:flutter/foundation.dart';
import 'package:salon_app/model/cart_model.dart';
import 'package:salon_app/services/cart_service.dart';

class CartController extends ChangeNotifier {
  final CartService _service = CartService();

  CartResponseModel _cart = CartResponseModel();
  bool _isLoading = false;
  String? _error;

  CartResponseModel get cart => _cart;
  List<CartItemModel> get items => _cart.items;
  double get totalAmount => _cart.totalAmount;
  int get itemCount => _cart.count > 0 ? _cart.count : _cart.items.length;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchCart() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _cart = await _service.getCart();
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> addToCart(String shopItemId, {int quantity = 1, String notes = ''}) async {
    try {
      final success = await _service.addToCart(
        shopItemId: shopItemId,
        quantity: quantity,
        notes: notes,
      );
      if (success) {
        await fetchCart();
      }
      return success;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  Future<bool> updateQuantity(String cartItemId, int newQuantity, {String notes = ''}) async {
    if (newQuantity <= 0) {
      return removeItem(cartItemId);
    }
    try {
      final success = await _service.updateCartItemQuantity(
        cartItemId: cartItemId,
        quantity: newQuantity,
        notes: notes,
      );
      if (success) {
        await fetchCart();
      }
      return success;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  Future<bool> removeItem(String cartItemId) async {
    try {
      final success = await _service.removeCartItem(cartItemId);
      if (success) {
        await fetchCart();
      }
      return success;
    } catch (e) {
      _error = e.toString().replaceFirst('Exception: ', '');
      notifyListeners();
      rethrow;
    }
  }

  Future<void> refresh() async => fetchCart();
}
