import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:salon_app/model/shop_model.dart';
import 'package:salon_app/utils/api_constants.dart';

class ShopService {
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  Future<Map<String, String>> _headers() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  /// GET /api/shop
  Future<List<ShopItemModel>> getShopItems({String? type, bool? isActive}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');
      String? currentUserId = prefs.getString('userId');

      if ((currentUserId == null || currentUserId.isEmpty) && token != null) {
        try {
          final parts = token.split('.');
          if (parts.length == 3) {
            final normalized = base64Url.normalize(parts[1]);
            final payload = jsonDecode(utf8.decode(base64Url.decode(normalized)));
            currentUserId = payload['id']?.toString() ?? payload['_id']?.toString();
            if (currentUserId != null) {
              await prefs.setString('userId', currentUserId);
            }
          }
        } catch (_) {}
      }

      List<String> queryParams = [];
      if (type != null && type.isNotEmpty) {
        queryParams.add('type=${type.toLowerCase()}');
      }
      if (isActive != null) {
        queryParams.add('isActive=$isActive');
      }

      String url = '${ApiConstants.baseUrl}/shop';
      if (queryParams.isNotEmpty) {
        url += '?${queryParams.join('&')}';
      }

      print("GET SHOP ITEMS URL: $url");

      // 1. Try public unauthenticated request to GET /api/shop first (returns all 13 items)
      var response = await http.get(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      );
      print("PUBLIC SHOP API STATUS: ${response.statusCode}");
      print("PUBLIC SHOP API DATA: ${response.body}");

      // 2. Fallback to auth headers if 401
      if (response.statusCode == 401) {
        final authHeaders = await _headers();
        response = await http.get(Uri.parse(url), headers: authHeaders);
        print("AUTH SHOP API STATUS: ${response.statusCode}");
        print("AUTH SHOP API DATA: ${response.body}");
      }

      if (response.statusCode == 200) {
        final dynamic decoded = jsonDecode(response.body);
        List<dynamic> list = [];
        if (decoded is List) {
          list = decoded;
        } else if (decoded is Map<String, dynamic> && decoded['items'] is List) {
          list = decoded['items'];
        } else if (decoded is Map<String, dynamic> && decoded['data'] is List) {
          list = decoded['data'];
        }

        print("SHOP ITEM COUNT RETURNED BY API: ${list.length}");

        return list.map((item) => ShopItemModel.fromJson(item as Map<String, dynamic>, currentUserId: currentUserId)).toList();
      } else {
        throw Exception('Failed to fetch shop items (${response.statusCode})');
      }
    } catch (e) {
      print("Error in getShopItems: $e");
      rethrow;
    }
  }

  /// POST /api/shop
  Future<ShopItemModel> createShopItem(Map<String, dynamic> bodyData) async {
    try {
      final headers = await _headers();
      final url = ApiConstants.createShopItem;

      print("POST CREATE SHOP ITEM URL: $url BODY: ${jsonEncode(bodyData)}");
      final response = await http.post(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(bodyData),
      );

      print("CREATE SHOP ITEM STATUS (${response.statusCode}): ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 201) {
        final dynamic decoded = jsonDecode(response.body);
        final itemJson = (decoded is Map<String, dynamic> && decoded.containsKey('item'))
            ? decoded['item']
            : (decoded is Map<String, dynamic> && decoded.containsKey('data'))
                ? decoded['data']
                : decoded;
        return ShopItemModel.fromJson(itemJson as Map<String, dynamic>);
      } else {
        final body = jsonDecode(response.body);
        throw Exception(body['message'] ?? body['error'] ?? 'Failed to create shop item');
      }
    } catch (e) {
      print("Error in createShopItem: $e");
      rethrow;
    }
  }

  /// PUT /api/shop/:id
  Future<ShopItemModel> updateShopItem(String id, Map<String, dynamic> bodyData) async {
    try {
      final headers = await _headers();
      final url = ApiConstants.updateShopItem(id);

      print("PUT UPDATE SHOP ITEM URL: $url");
      final response = await http.put(
        Uri.parse(url),
        headers: headers,
        body: jsonEncode(bodyData),
      );

      print("UPDATE SHOP ITEM STATUS (${response.statusCode}): ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 204) {
        final dynamic decoded = jsonDecode(response.body);
        final itemJson = (decoded is Map<String, dynamic> && decoded.containsKey('item'))
            ? decoded['item']
            : (decoded is Map<String, dynamic> && decoded.containsKey('data'))
                ? decoded['data']
                : decoded;
        return ShopItemModel.fromJson(itemJson as Map<String, dynamic>);
      } else {
        final body = jsonDecode(response.body);
        throw Exception(body['message'] ?? body['error'] ?? 'Failed to update shop item');
      }
    } catch (e) {
      print("Error in updateShopItem: $e");
      rethrow;
    }
  }

  /// DELETE /api/shop/:id
  Future<bool> deleteShopItem(String id) async {
    try {
      final headers = await _headers();
      final url = ApiConstants.deleteShopItem(id);

      print("DELETE SHOP ITEM URL: $url");
      final response = await http.delete(Uri.parse(url), headers: headers);

      print("DELETE SHOP ITEM STATUS (${response.statusCode}): ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else {
        final body = jsonDecode(response.body);
        throw Exception(body['message'] ?? body['error'] ?? 'Failed to delete shop item');
      }
    } catch (e) {
      print("Error in deleteShopItem: $e");
      rethrow;
    }
  }

  /// PATCH /api/shop/:id/toggle
  Future<bool> toggleShopItemStatus(String id) async {
    try {
      final headers = await _headers();
      final url = ApiConstants.toggleShopItemStatus(id);

      print("PATCH TOGGLE SHOP ITEM URL: $url");
      final response = await http.patch(Uri.parse(url), headers: headers);

      print("TOGGLE SHOP ITEM STATUS (${response.statusCode}): ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else {
        final body = jsonDecode(response.body);
        throw Exception(body['message'] ?? body['error'] ?? 'Failed to toggle shop item status');
      }
    } catch (e) {
      print("Error in toggleShopItemStatus: $e");
      rethrow;
    }
  }

  /// POST /api/profile/upload-image or /api/shop/upload
  Future<String?> uploadImage(File imageFile) async {
    try {
      final token = await _getToken();

      // Try /api/shop/upload-image first, then /api/shop/upload, then /api/profile/upload-image
      final endpoints = [
        '${ApiConstants.baseUrl}/shop/upload-image',
        '${ApiConstants.baseUrl}/shop/upload',
        '${ApiConstants.baseUrl}/profile/upload-image',
      ];

      for (final url in endpoints) {
        try {
          final request = http.MultipartRequest('POST', Uri.parse(url));
          if (token != null && token.isNotEmpty) {
            request.headers['Authorization'] = 'Bearer $token';
          }
          request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));

          final streamedResponse = await request.send();
          final response = await http.Response.fromStream(streamedResponse);

          print("UPLOAD SHOP IMAGE ($url) STATUS: ${response.statusCode} BODY: ${response.body}");

          if (response.statusCode == 200 || response.statusCode == 201) {
            final decoded = jsonDecode(response.body);
            if (decoded is Map<String, dynamic>) {
              for (final key in ['url', 'image', 'path', 'imageUrl', 'filePath']) {
                if (decoded[key] is String && (decoded[key] as String).isNotEmpty) {
                  return decoded[key];
                }
              }
              final found = decoded.values.firstWhere(
                (v) => v is String && (v.startsWith('/uploads') || v.startsWith('http')),
                orElse: () => null,
              );
              if (found != null) return found as String;
            }
          }
        } catch (e) {
          print("Error uploading to $url: $e");
        }
      }
    } catch (e) {
      print("Error in uploadImage: $e");
    }
    return null;
  }
}
