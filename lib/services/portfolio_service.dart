import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:salon_app/model/portfolio_model.dart';
import 'package:salon_app/utils/api_constants.dart';
import 'token_storage.dart';

class PortfolioService {
  static MediaType _getMimeType(String path) {
    final ext = path.split('.').last.toLowerCase();
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return MediaType('image', 'jpeg');
      case 'png':
        return MediaType('image', 'png');
      case 'gif':
        return MediaType('image', 'gif');
      case 'webp':
        return MediaType('image', 'webp');
      case 'mp4':
        return MediaType('video', 'mp4');
      case 'mov':
        return MediaType('video', 'quicktime');
      case 'webm':
        return MediaType('video', 'webm');
      case 'avi':
        return MediaType('video', 'x-msvideo');
      case 'mkv':
        return MediaType('video', 'x-matroska');
      default:
        return MediaType('application', 'octet-stream');
    }
  }

  static Future<http.MultipartFile> _filePart(String fieldName, File file) async {
    final mimeType = _getMimeType(file.path);
    final fileName = file.path.split('/').last.split('\\').last;
    return await http.MultipartFile.fromPath(
      fieldName,
      file.path,
      filename: fileName,
      contentType: mimeType,
    );
  }
  static Future<String> _getToken() async {
    final token = await TokenStorage.getToken();
    if (token != null && token.isNotEmpty) return token;

    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') ?? prefs.getString('auth_token') ?? '';
  }

  // 1️⃣ GET all portfolio items (optionally filter by category e.g. "Bridal")
  static Future<List<PortfolioItem>> getPortfolioItems({String? category}) async {
    final token = await _getToken();
    final url = (category != null && category.isNotEmpty && category != 'All')
        ? '${ApiConstants.portfolio}?category=$category'
        : ApiConstants.portfolio;

    final response = await http.get(
      Uri.parse(url),
      headers: {
        'Content-Type': 'application/json',
        if (token.isNotEmpty) 'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final dynamic body = jsonDecode(response.body);
      List<dynamic> list = [];
      if (body is List) {
        list = body;
      } else if (body is Map && body['items'] is List) {
        list = body['items'];
      }
      return list.map((e) => PortfolioItem.fromJson(e as Map<String, dynamic>)).toList();
    }
    throw Exception('Failed to load portfolio items: ${response.body}');
  }

  // Client-side convenient filters
  static Future<List<PortfolioItem>> getBeforeAfterItems() async {
    final all = await getPortfolioItems();
    return all.where((item) => item.type == "before-after").toList();
  }

  static Future<List<PortfolioItem>> getGalleryItems() async {
    final all = await getPortfolioItems();
    return all.where((item) => item.type == "single").toList();
  }

  static Future<List<PortfolioItem>> getReels() async {
    final all = await getPortfolioItems();
    return all.where((item) => item.type == "reel").toList();
  }

  static Future<List<PortfolioItem>> getBridalItems() async {
    return await getPortfolioItems(category: "Bridal");
  }

  // 2️⃣ POST - Create Before-After Item
  static Future<PortfolioItem> createBeforeAfter({
    required String title,
    required String category,
    String? description,
    bool isPublic = true,
    required File beforeImage,
    required File afterImage,
  }) async {
    final token = await _getToken();
    final request = http.MultipartRequest('POST', Uri.parse(ApiConstants.portfolio));
    if (token.isNotEmpty) request.headers['Authorization'] = 'Bearer $token';

    request.fields.addAll({
      'title': title,
      'category': category.toLowerCase(),
      'type': 'before-after',
      'isPublic': isPublic.toString(),
      if (description != null && description.isNotEmpty) 'description': description,
    });

    request.files.add(await _filePart('beforeImage', beforeImage));
    request.files.add(await _filePart('afterImage', afterImage));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return PortfolioItem.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to create before-after item: ${response.body}');
  }

  // 3️⃣ POST - Create Gallery/Single Image Item
  static Future<PortfolioItem> createGalleryItem({
    required String title,
    required String category,
    String? description,
    bool isPublic = true,
    required File singleImage,
  }) async {
    final token = await _getToken();
    final request = http.MultipartRequest('POST', Uri.parse(ApiConstants.portfolio));
    if (token.isNotEmpty) request.headers['Authorization'] = 'Bearer $token';

    request.fields.addAll({
      'title': title,
      'category': category.toLowerCase(),
      'type': 'single',
      'isPublic': isPublic.toString(),
      if (description != null && description.isNotEmpty) 'description': description,
    });

    request.files.add(await _filePart('singleImage', singleImage));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return PortfolioItem.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to create gallery item: ${response.body}');
  }

  // 4️⃣ POST - Create Reel (Video)
  static Future<PortfolioItem> createReel({
    required String title,
    required String category,
    String? description,
    bool isPublic = true,
    required File video,
  }) async {
    final token = await _getToken();
    final request = http.MultipartRequest('POST', Uri.parse(ApiConstants.portfolioReel));
    if (token.isNotEmpty) request.headers['Authorization'] = 'Bearer $token';

    request.fields.addAll({
      'title': title,
      'category': category.toLowerCase(),
      'isPublic': isPublic.toString(),
      if (description != null && description.isNotEmpty) 'description': description,
    });

    request.files.add(await _filePart('video', video));

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200 || response.statusCode == 201) {
      return PortfolioItem.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to upload reel: ${response.body}');
  }

  // 5️⃣ PUT - Update Item (kisi bhi type ka)
  static Future<PortfolioItem> updatePortfolioItem({
    required String id,
    String? title,
    String? category,
    String? description,
    bool? isPublic,
    File? beforeImage,
    File? afterImage,
    File? singleImage,
  }) async {
    final token = await _getToken();
    final request = http.MultipartRequest('PUT', Uri.parse(ApiConstants.portfolioDetail(id)));
    if (token.isNotEmpty) request.headers['Authorization'] = 'Bearer $token';

    if (title != null) request.fields['title'] = title;
    if (category != null) request.fields['category'] = category.toLowerCase();
    if (description != null) request.fields['description'] = description;
    if (isPublic != null) request.fields['isPublic'] = isPublic.toString();

    if (beforeImage != null) {
      request.files.add(await _filePart('beforeImage', beforeImage));
    }
    if (afterImage != null) {
      request.files.add(await _filePart('afterImage', afterImage));
    }
    if (singleImage != null) {
      request.files.add(await _filePart('singleImage', singleImage));
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    if (response.statusCode == 200) {
      return PortfolioItem.fromJson(jsonDecode(response.body));
    }
    throw Exception('Failed to update portfolio item: ${response.body}');
  }

  // 6️⃣ DELETE - Delete Item
  static Future<void> deletePortfolioItem(String id) async {
    final token = await _getToken();
    final response = await http.delete(
      Uri.parse(ApiConstants.portfolioDetail(id)),
      headers: {
        'Content-Type': 'application/json',
        if (token.isNotEmpty) 'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to delete portfolio item: ${response.body}');
    }
  }
}
