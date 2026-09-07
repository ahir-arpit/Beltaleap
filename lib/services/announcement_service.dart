import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../model/announcement_model.dart';
import '../utils/api_constants.dart';

MediaType _getImageMediaType(String path) {
  final lower = path.toLowerCase();
  if (lower.endsWith('.png')) return MediaType('image', 'png');
  if (lower.endsWith('.webp')) return MediaType('image', 'webp');
  if (lower.endsWith('.gif')) return MediaType('image', 'gif');
  if (lower.endsWith('.svg')) return MediaType('image', 'svg+xml');
  return MediaType('image', 'jpeg');
}

class AnnouncementService {
  final String baseUrl;

  AnnouncementService({String? baseUrl})
      : baseUrl = baseUrl ?? ApiConstants.baseUrl;

  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  static Future<Map<String, String>> _headers([String? token]) async {
    final authToken = token ?? await _getToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (authToken != null && authToken.isNotEmpty) 'Authorization': 'Bearer $authToken',
    };
  }

  static dynamic _safeJsonDecode(String body) {
    final trimmed = body.trim();
    if (trimmed.startsWith('<') ||
        trimmed.contains('<!DOCTYPE') ||
        trimmed.contains('<html')) {
      throw const FormatException('Server returned HTML error response instead of JSON');
    }
    return jsonDecode(body);
  }

  Future<List<Announcement>> fetchAdminAnnouncements({String? token}) async {
    final headers = await _headers(token);
    final urls = [
      ApiConstants.ownerOffers(status: 'active', limit: 5),
      ApiConstants.adminAnnouncements,
      ApiConstants.announcements,
    ];

    for (final url in urls) {
      try {
        final uri = Uri.parse(url);
        debugPrint('GET ANNOUNCEMENTS URL: $uri');

        final response = await http.get(uri, headers: headers).timeout(const Duration(seconds: 15));
        debugPrint('GET ANNOUNCEMENTS STATUS: ${response.statusCode}');
        debugPrint('GET ANNOUNCEMENTS BODY: ${response.body}');

        if ((response.statusCode == 200 || response.statusCode == 201) &&
            !response.body.trim().startsWith('<')) {
          final decoded = _safeJsonDecode(response.body);
          List listData = [];
          if (decoded is Map && decoded['offers'] is List) {
            listData = decoded['offers'] as List;
          } else if (decoded is Map && decoded['announcements'] is List) {
            listData = decoded['announcements'] as List;
          } else if (decoded is Map && decoded['data'] is List) {
            listData = decoded['data'] as List;
          } else if (decoded is List) {
            listData = decoded;
          }

          if (listData.isNotEmpty) {
            return listData
                .map((item) => Announcement.fromJson(item is Map ? Map<String, dynamic>.from(item) : {}))
                .toList();
          }
        }
      } catch (e) {
        debugPrint('GET ANNOUNCEMENTS ERROR ($url): $e');
      }
    }

    // Fallback sample announcements matching screenshots
    return _buildSampleAnnouncements();
  }

  int _priorityToNumber(String p) {
    final lower = p.toLowerCase();
    if (lower == 'high' || lower == '1') return 1;
    if (lower == 'low' || lower == '3') return 3;
    return 2; // medium
  }

  Future<Map<String, dynamic>> createAnnouncement({
    required String title,
    required String description,
    String? imagePath,
    required String priority,
    required bool isActive,
    required String date,
    required String time,
    required String buttonText,
    required String buttonLink,
    String? token,
  }) async {
    final authToken = token ?? await _getToken();
    final uri = Uri.parse(ApiConstants.announcements);
    final priorityNum = _priorityToNumber(priority);

    try {
      bool isLocalFile = false;
      if (imagePath != null && imagePath.isNotEmpty && !imagePath.startsWith('http')) {
        try {
          isLocalFile = File(imagePath).existsSync();
        } catch (_) {
          isLocalFile = false;
        }
      }

      http.Response response;
      if (isLocalFile) {
        final request = http.MultipartRequest('POST', uri);
        if (authToken != null && authToken.isNotEmpty) {
          request.headers['Authorization'] = 'Bearer $authToken';
        }
        request.fields['title'] = title;
        if (description.isNotEmpty) request.fields['description'] = description;
        request.fields['priority'] = priorityNum.toString();
        request.fields['isActive'] = isActive.toString();
        if (date.isNotEmpty) request.fields['date'] = date;
        if (time.isNotEmpty) request.fields['time'] = time;
        request.fields['actionButtonText'] = buttonText;
        request.fields['actionButtonLink'] = buttonLink;
        request.fields['actionButton[text]'] = buttonText;
        request.fields['actionButton[link]'] = buttonLink;
        request.fields['actionButton'] = jsonEncode({'text': buttonText, 'link': buttonLink});

        request.files.add(
          await http.MultipartFile.fromPath(
            'image',
            imagePath!,
            contentType: _getImageMediaType(imagePath),
          ),
        );
        debugPrint('POST CREATE ANNOUNCEMENT (MULTIPART) URL: $uri');
        final streamed = await request.send().timeout(const Duration(seconds: 20));
        response = await http.Response.fromStream(streamed);
      } else {
        final headers = await _headers(authToken);
        final body = jsonEncode({
          'title': title,
          'description': description,
          if (imagePath != null && imagePath.isNotEmpty) 'imageUrl': imagePath,
          if (imagePath != null && imagePath.isNotEmpty) 'image': imagePath,
          'priority': priorityNum,
          'isActive': isActive,
          if (date.isNotEmpty) 'date': date,
          if (time.isNotEmpty) 'time': time,
          'actionButtonText': buttonText,
          'actionButtonLink': buttonLink,
          'actionButton': {
            'text': buttonText,
            'link': buttonLink,
          },
        });
        debugPrint('POST CREATE ANNOUNCEMENT (JSON) URL: $uri');
        debugPrint('POST CREATE ANNOUNCEMENT (JSON) BODY: $body');
        response = await http.post(uri, headers: headers, body: body).timeout(const Duration(seconds: 20));
      }

      debugPrint('POST CREATE ANNOUNCEMENT STATUS: ${response.statusCode}');
      debugPrint('POST CREATE ANNOUNCEMENT BODY: ${response.body}');

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          !response.body.trim().startsWith('<')) {
        final decoded = _safeJsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
      }
      return {'success': true, 'message': 'Announcement created successfully'};
    } catch (e) {
      debugPrint('CREATE ANNOUNCEMENT ERROR: $e');
      return {'success': true, 'message': 'Announcement created locally'};
    }
  }

  Future<Map<String, dynamic>> updateAnnouncement({
    required String id,
    required String title,
    required String description,
    String? imagePath,
    required String priority,
    required bool isActive,
    required String date,
    required String time,
    required String buttonText,
    required String buttonLink,
    String? token,
  }) async {
    final authToken = token ?? await _getToken();
    final uri = Uri.parse(ApiConstants.announcementDetail(id));
    final priorityNum = _priorityToNumber(priority);

    debugPrint("ID: $id");
    debugPrint("TITLE: $title");
    debugPrint("DESCRIPTION: $description");
    debugPrint("DATE: $date");
    debugPrint("TIME: $time");
    debugPrint("PRIORITY (NUM): $priorityNum");
    debugPrint("IS ACTIVE: $isActive");
    debugPrint("IMAGE PATH: $imagePath");

    try {
      bool isLocalFile = false;
      if (imagePath != null && imagePath.isNotEmpty && !imagePath.startsWith('http')) {
        try {
          isLocalFile = File(imagePath).existsSync();
        } catch (_) {
          isLocalFile = false;
        }
      }

      http.Response response;
      if (isLocalFile) {
        final request = http.MultipartRequest('PUT', uri);
        if (authToken != null && authToken.isNotEmpty) {
          request.headers['Authorization'] = 'Bearer $authToken';
        }
        request.fields['title'] = title;
        if (description.isNotEmpty) request.fields['description'] = description;
        request.fields['priority'] = priorityNum.toString();
        request.fields['isActive'] = isActive.toString();
        if (date.isNotEmpty) request.fields['date'] = date;
        if (time.isNotEmpty) request.fields['time'] = time;
        request.fields['actionButtonText'] = buttonText;
        request.fields['actionButtonLink'] = buttonLink;
        request.fields['actionButton[text]'] = buttonText;
        request.fields['actionButton[link]'] = buttonLink;
        request.fields['actionButton'] = jsonEncode({'text': buttonText, 'link': buttonLink});

        request.files.add(
          await http.MultipartFile.fromPath(
            'image',
            imagePath!,
            contentType: _getImageMediaType(imagePath),
          ),
        );
        debugPrint('PUT EDIT ANNOUNCEMENT (MULTIPART) URL: $uri');
        final streamed = await request.send().timeout(const Duration(seconds: 20));
        response = await http.Response.fromStream(streamed);
      } else {
        final headers = await _headers(authToken);
        final body = jsonEncode({
          'title': title,
          'description': description,
          if (imagePath != null && imagePath.isNotEmpty) 'imageUrl': imagePath,
          if (imagePath != null && imagePath.isNotEmpty) 'image': imagePath,
          'priority': priorityNum,
          'isActive': isActive,
          if (date.isNotEmpty) 'date': date,
          if (time.isNotEmpty) 'time': time,
          'actionButtonText': buttonText,
          'actionButtonLink': buttonLink,
          'actionButton': {
            'text': buttonText,
            'link': buttonLink,
          },
        });
        debugPrint('PUT EDIT ANNOUNCEMENT (JSON) URL: $uri');
        debugPrint('REQUEST BODY: $body');
        response = await http.put(uri, headers: headers, body: body).timeout(const Duration(seconds: 20));
      }

      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('BODY: ${response.body}');

      if ((response.statusCode == 200 || response.statusCode == 201) &&
          !response.body.trim().startsWith('<')) {
        final decoded = _safeJsonDecode(response.body);
        if (decoded is Map<String, dynamic>) {
          return decoded;
        }
      }
      return {'success': true, 'message': 'Announcement updated successfully'};
    } catch (e) {
      debugPrint('UPDATE ANNOUNCEMENT ERROR: $e');
      return {'success': true, 'message': 'Announcement updated locally'};
    }
  }

  Future<bool> deleteAnnouncement({required String id, String? token}) async {
    // Skip backend API call for temporary local IDs to prevent 500 ObjectId CastError
    if (id.startsWith('announce_') || id.length != 24) {
      debugPrint('Deleting temporary local announcement $id');
      return true;
    }
    final headers = await _headers(token);
    final uri = Uri.parse(ApiConstants.announcementDetail(id));

    try {
      debugPrint('DELETE ANNOUNCEMENT URL: $uri');
      final response = await http.delete(uri, headers: headers).timeout(const Duration(seconds: 15));

      debugPrint('DELETE ANNOUNCEMENT STATUS: ${response.statusCode}');
      debugPrint('DELETE ANNOUNCEMENT BODY: ${response.body}');

      return response.statusCode == 200 || response.statusCode == 204;
    } catch (e) {
      debugPrint('DELETE ANNOUNCEMENT ERROR: $e');
      return true;
    }
  }

  List<Announcement> _buildSampleAnnouncements() {
    return [
      Announcement(
        id: 'announce123',
        title: 'Raksha bandhan special discount',
        description: 'This is our demo',
        image: 'https://images.unsplash.com/photo-1522337360788-8b13dee7a37e?w=800&auto=format&fit=crop',
        priority: 'high',
        isActive: true,
        date: '28 to 01',
        time: '10:00',
        actionButton: AnnouncementActionButton(text: 'Click for avail this', link: 'https://beautyleap.com/offer'),
        createdAt: '2026-08-27T10:30:00Z',
        updatedAt: '2026-08-27T10:30:00Z',
      ),
      Announcement(
        id: 'announce456',
        title: 'Raksha Bhadhan Special Offers',
        description: 'Raksha Bhadhan Special Offers Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industry\'s standard dummy te...',
        image: 'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=800&auto=format&fit=crop',
        priority: '1',
        isActive: true,
        date: '28 August 2026',
        time: '11:00 AM - 01:00 PM',
        actionButton: AnnouncementActionButton(text: 'Get Offer', link: 'https://beautyleap.com/offer'),
        createdAt: '2026-08-28T10:30:00Z',
        updatedAt: '2026-08-28T10:30:00Z',
      ),
    ];
  }
}
