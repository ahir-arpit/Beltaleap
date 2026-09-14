import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:salon_app/model/shop_model.dart';
import 'package:salon_app/utils/api_constants.dart';

import 'package:salon_app/services/token_storage.dart';

class ShopService {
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

  /// GET /api/shop/explore/all?type=...
  Future<List<ShopItemModel>> getExploreItems({
    String type = 'all',
    String? token,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final authToken = (token != null && token.isNotEmpty) ? token : (await _getToken());
    String? currentUserId = prefs.getString('userId');

    if ((currentUserId == null || currentUserId.isEmpty) && authToken != null) {
      try {
        final parts = authToken.split('.');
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

    final uri = Uri.parse(ApiConstants.exploreShopItems(type: type));
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (authToken != null && authToken.isNotEmpty) 'Authorization': 'Bearer $authToken',
    };

    final response = await http.get(uri, headers: headers);

    print('========== EXPLORE SHOP API ==========');
    print('URL => $uri');
    print('STATUS => ${response.statusCode}');
    print('BODY => ${response.body}');
    print('======================================');

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      final List data = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic> ? (decoded['data'] ?? decoded['items'] ?? []) : []);

      final items = data
          .map((e) => ShopItemModel.fromJson(Map<String, dynamic>.from(e), currentUserId: currentUserId))
          .toList();

      print('========== EXPLORE DEBUG ==========');
      print('EXPLORE API COUNT => ${items.length}');
      for (final item in items) {
        final ownerIdStr = item.owner is ShopOwnerModel
            ? (item.owner as ShopOwnerModel).id
            : item.owner?.toString();
        print(
          'ITEM => ${item.title} | '
          'OWNER => $ownerIdStr | '
          'IS OWN => ${item.isOwn} | '
          'TYPE => ${item.type} | '
          'VISIBILITY => ${item.visibility} | '
          'ACTIVE => ${item.isActive}',
        );
      }
      print('===================================');

      return items;
    }

    throw Exception('Failed to load explore items: ${response.statusCode}');
  }

  /// GET /api/shop (My Shop)
  Future<List<ShopItemModel>> getMyShopItems({String? type, bool? isActive}) async {
    final prefs = await SharedPreferences.getInstance();
    final authToken = await _getToken();
    String? currentUserId = prefs.getString('userId');

    if ((currentUserId == null || currentUserId.isEmpty) && authToken != null) {
      try {
        final parts = authToken.split('.');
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

    final uri = Uri.parse(ApiConstants.myShopItems(type: type, isActive: isActive));
    final headers = await _headers();

    final response = await http.get(uri, headers: headers);

    print('========== MY SHOP API ==========');
    print('URL => $uri');
    print('STATUS => ${response.statusCode}');
    print('BODY => ${response.body}');
    print('=================================');

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);

      final List data = decoded is List
          ? decoded
          : (decoded is Map<String, dynamic> ? (decoded['data'] ?? decoded['items'] ?? []) : []);

      return data
          .map((e) => ShopItemModel.fromJson(Map<String, dynamic>.from(e), currentUserId: currentUserId))
          .toList();
    }

    throw Exception('Failed to load my shop items: ${response.statusCode}');
  }

  /// GET /api/shop or /api/shop/explore/all (Fallback method)
  Future<List<ShopItemModel>> getShopItems({String? type, bool? isActive, String? ownerId}) async {
    if (ownerId == null || ownerId.isEmpty) {
      return getExploreItems(type: type ?? 'all');
    }
    return getMyShopItems(type: type, isActive: isActive);
  }

  /// POST /api/shop
  Future<ShopItemModel> createShopItem(Map<String, dynamic> bodyData) async {
    try {
      final headers = await _headers();
      final type = bodyData['type']?.toString().toLowerCase() ?? 'product';

      // Primary endpoint: POST /api/shop
      // Admin fallback endpoints: /api/shop/products, /api/shop/classes, /api/shop/sessions, /api/shop/posts
      final typePlural = type == 'class' ? 'classes' : '${type}s';
      final endpoints = [
        ApiConstants.createShopItem, // POST /api/shop
        '${ApiConstants.baseUrl}/shop/$typePlural', // POST /api/shop/products, etc.
        '${ApiConstants.baseUrl}/shop/$type',
      ];

      for (int i = 0; i < endpoints.length; i++) {
        final url = endpoints[i];
        print("POST CREATE SHOP ITEM URL ($url) BODY: ${jsonEncode(bodyData)}");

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
        }

        if (response.statusCode == 404 && i < endpoints.length - 1) {
          continue; // Try fallback route if 404
        }

        final body = jsonDecode(response.body);
        throw Exception(body['message'] ?? body['error'] ?? 'Failed to create shop item (${response.statusCode})');
      }

      throw Exception('Failed to create shop item');
    } catch (e) {
      print("Error in createShopItem: $e");
      rethrow;
    }
  }

  /// PUT /api/shop/:id
  Future<ShopItemModel> updateShopItem(String id, Map<String, dynamic> bodyData) async {
    try {
      final headers = await _headers();
      final type = bodyData['type']?.toString().toLowerCase() ?? 'product';
      final typePlural = type == 'class' ? 'classes' : '${type}s';

      final endpoints = [
        ApiConstants.updateShopItem(id), // PUT /api/shop/:id
        '${ApiConstants.baseUrl}/shop/$typePlural/$id',
        '${ApiConstants.baseUrl}/shop/$type/$id',
      ];

      for (int i = 0; i < endpoints.length; i++) {
        final url = endpoints[i];
        print("PUT UPDATE SHOP ITEM URL ($url)");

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
        }

        if (response.statusCode == 404 && i < endpoints.length - 1) {
          continue;
        }

        final body = jsonDecode(response.body);
        throw Exception(body['message'] ?? body['error'] ?? 'Failed to update shop item (${response.statusCode})');
      }

      throw Exception('Failed to update shop item');
    } catch (e) {
      print("Error in updateShopItem: $e");
      rethrow;
    }
  }

  /// DELETE /api/shop/:id
  Future<bool> deleteShopItem(String id, {String? type}) async {
    try {
      final headers = await _headers();
      final typeStr = type?.toLowerCase() ?? 'product';
      final typePlural = typeStr == 'class' ? 'classes' : '${typeStr}s';

      final endpoints = [
        ApiConstants.deleteShopItem(id), // DELETE /api/shop/:id
        '${ApiConstants.baseUrl}/shop/$typePlural/$id',
        '${ApiConstants.baseUrl}/shop/$typeStr/$id',
      ];

      for (int i = 0; i < endpoints.length; i++) {
        final url = endpoints[i];
        print("DELETE SHOP ITEM URL ($url)");

        final response = await http.delete(Uri.parse(url), headers: headers);
        print("DELETE SHOP ITEM STATUS (${response.statusCode}): ${response.body}");

        if (response.statusCode == 200 || response.statusCode == 204) {
          return true;
        }

        if (response.statusCode == 404 && i < endpoints.length - 1) {
          continue;
        }

        final body = jsonDecode(response.body);
        throw Exception(body['message'] ?? body['error'] ?? 'Failed to delete shop item (${response.statusCode})');
      }

      return false;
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
