import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:salon_app/model/cart_model.dart';
import 'package:salon_app/utils/api_constants.dart';

import 'package:salon_app/services/token_storage.dart';

class CartService {
  Future<String?> _getToken() async {
    final token = await TokenStorage.getToken();
    if (token != null && token.isNotEmpty) return token;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') ?? prefs.getString('auth_token') ?? prefs.getString('admin_token');
  }

  Future<Map<String, String>> _headers() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  /// GET /api/shop/cart
  Future<CartResponseModel> getCart() async {
    try {
      final headers = await _headers();
      final url = ApiConstants.cart;

      print("GET CART URL: $url");
      final response = await http.get(Uri.parse(url), headers: headers);

      print("GET CART RESPONSE STATUS (${response.statusCode}): ${response.body}");

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return CartResponseModel.fromJson(decoded);
        } else if (decoded is List) {
          final items = decoded.map((e) => CartItemModel.fromJson(e as Map<String, dynamic>)).toList();
          final total = items.fold(0.0, (sum, i) => sum + i.totalPrice);
          return CartResponseModel(items: items, totalAmount: total, count: items.length);
        }
        return CartResponseModel();
      } else {
        throw Exception('Failed to fetch cart (${response.statusCode})');
      }
    } catch (e) {
      print("Error in getCart: $e");
      rethrow;
    }
  }

  /// POST /api/shop/cart
  Future<bool> addToCart({
    required String shopItemId,
    int quantity = 1,
    String notes = '',
  }) async {
    try {
      final headers = await _headers();
      final url = ApiConstants.cart;

      final body = {
        'shopItemId': shopItemId,
        'quantity': quantity,
        'notes': notes,
      };

      print("POST ADD TO CART URL: $url BODY: $body");
      final response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );

      print("ADD TO CART RESPONSE STATUS (${response.statusCode}): ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        return true;
      } else {
        final decoded = jsonDecode(response.body);
        final msg = decoded['message'] ?? decoded['error'] ?? 'Failed to add item to cart';
        throw Exception(msg);
      }
    } catch (e) {
      print("Error in addToCart: $e");
      rethrow;
    }
  }

  /// PUT /api/shop/cart/:id
  Future<bool> updateCartItemQuantity({
    required String cartItemId,
    required int quantity,
    String notes = '',
  }) async {
    try {
      final headers = await _headers();
      final url = ApiConstants.updateCartItem(cartItemId);

      final body = {
        'quantity': quantity,
        'notes': notes,
      };

      print("PUT UPDATE CART ITEM URL: $url BODY: $body");
      final response = await http.put(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );

      print("UPDATE CART ITEM RESPONSE STATUS (${response.statusCode}): ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else {
        final decoded = jsonDecode(response.body);
        final msg = decoded['message'] ?? decoded['error'] ?? 'Failed to update cart item';
        throw Exception(msg);
      }
    } catch (e) {
      print("Error in updateCartItemQuantity: $e");
      rethrow;
    }
  }

  /// DELETE /api/shop/cart/:id
  Future<bool> removeCartItem(String cartItemId) async {
    try {
      final headers = await _headers();
      final url = ApiConstants.deleteCartItem(cartItemId);

      print("DELETE CART ITEM URL: $url");
      final response = await http.delete(Uri.parse(url), headers: headers);

      print("REMOVE CART ITEM RESPONSE STATUS (${response.statusCode}): ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else {
        final decoded = jsonDecode(response.body);
        final msg = decoded['message'] ?? decoded['error'] ?? 'Failed to remove cart item';
        throw Exception(msg);
      }
    } catch (e) {
      print("Error in removeCartItem: $e");
      rethrow;
    }
  }
}
