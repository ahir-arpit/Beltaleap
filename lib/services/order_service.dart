import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:salon_app/model/order_model.dart';
import 'package:salon_app/utils/api_constants.dart';

import 'package:salon_app/services/token_storage.dart';

class OrderService {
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

  /// Get Received Orders for Seller
  /// Endpoint: GET /api/shop/orders/received?status=...
  Future<List<ShopOrderModel>> getReceivedOrders({String status = 'all'}) async {
    try {
      final headers = await _headers();
      final url = ApiConstants.receivedOrders(status);

      print("GET RECEIVED ORDERS URL: $url");
      final response = await http.get(Uri.parse(url), headers: headers);

      print("GET ORDERS RESPONSE STATUS: ${response.statusCode}");
      print("GET ORDERS RESPONSE BODY: ${response.body}");

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);
        List<dynamic> list = [];
        if (decoded is List) {
          list = decoded;
        } else if (decoded is Map<String, dynamic> && decoded['orders'] is List) {
          list = decoded['orders'];
        } else if (decoded is Map<String, dynamic> && decoded['data'] is List) {
          list = decoded['data'];
        }

        return list.map((item) => ShopOrderModel.fromJson(item as Map<String, dynamic>)).toList();
      } else {
        throw Exception('Failed to fetch orders (${response.statusCode})');
      }
    } catch (e) {
      print("Error in getReceivedOrders: $e");
      rethrow;
    }
  }

  /// Update Order Status
  /// Endpoint: PATCH /api/shop/orders/:id/status
  /// Body: { "status": "pending" | "confirmed" | "shipped" | "delivered" | "cancelled" }
  Future<bool> updateOrderStatus(String orderId, String newStatus) async {
    try {
      final headers = await _headers();
      final url = ApiConstants.updateOrderStatus(orderId);

      print("PATCH UPDATE ORDER STATUS URL: $url STATUS: $newStatus");
      final response = await http.patch(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode({'status': newStatus.toLowerCase()}),
      );

      print("UPDATE ORDER STATUS RESPONSE (${response.statusCode}): ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else {
        final body = jsonDecode(response.body);
        final message = body['message'] ?? body['error'] ?? 'Failed to update order status';
        throw Exception(message);
      }
    } catch (e) {
      print("Error in updateOrderStatus: $e");
      rethrow;
    }
  }

  /// Get Buyer Order History
  /// Endpoint: GET /api/shop/orders?status=...
  Future<List<ShopOrderModel>> getMyOrders({String status = 'all'}) async {
    try {
      final headers = await _headers();
      final url = ApiConstants.myOrders(status);

      print("GET MY ORDERS URL: $url");
      final response = await http.get(Uri.parse(url), headers: headers);

      print("GET MY ORDERS RESPONSE STATUS (${response.statusCode}): ${response.body}");

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);
        List<dynamic> list = [];
        if (decoded is List) {
          list = decoded;
        } else if (decoded is Map<String, dynamic> && decoded['orders'] is List) {
          list = decoded['orders'];
        } else if (decoded is Map<String, dynamic> && decoded['data'] is List) {
          list = decoded['data'];
        }

        return list.map((item) => ShopOrderModel.fromJson(item as Map<String, dynamic>)).toList();
      } else {
        throw Exception('Failed to fetch orders (${response.statusCode})');
      }
    } catch (e) {
      print("Error in getMyOrders: $e");
      rethrow;
    }
  }

  /// Place Order from Cart
  /// Endpoint: POST /api/shop/orders
  Future<Map<String, dynamic>> createOrder({
    required List<String> cartItemIds,
    required String fullName,
    required String phone,
    required String address,
    required String city,
    required String pincode,
    String notes = '',
  }) async {
    try {
      final headers = await _headers();
      final url = '${ApiConstants.baseUrl}/shop/orders';

      final body = {
        'cartItemIds': cartItemIds,
        'address': {
          'fullName': fullName,
          'phone': phone,
          'address': address,
          'city': city,
          'pincode': pincode,
        },
        'notes': notes,
      };

      print("CREATE ORDER URL: $url");
      print("CREATE ORDER BODY: ${jsonEncode(body)}");

      final response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(body),
      );

      print("CREATE ORDER RESPONSE STATUS (${response.statusCode}): ${response.body}");

      final decoded = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': decoded['message'] ?? 'Order placed successfully',
          'orders': decoded['orders'] ?? [],
        };
      } else {
        final isSubscriptionError = decoded['requiresSubscription'] == true;
        final msg = decoded['message'] ?? decoded['error'] ?? 'Failed to place order';
        throw OrderException(
          message: msg,
          requiresSubscription: isSubscriptionError,
          expiryDate: decoded['expiryDate']?.toString(),
        );
      }
    } catch (e) {
      print("Error in createOrder: $e");
      rethrow;
    }
  }
}

class OrderException implements Exception {
  final String message;
  final bool requiresSubscription;
  final String? expiryDate;

  OrderException({
    required this.message,
    this.requiresSubscription = false,
    this.expiryDate,
  });

  @override
  String toString() => message;
}
