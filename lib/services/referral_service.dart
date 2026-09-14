import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../model/my_referrals_model.dart';
import '../model/owner_model.dart';
import '../model/payment_history_model.dart';
import '../utils/api_constants.dart';

import 'token_storage.dart';

class ReferralService {
  static Future<String?> _getToken() async {
    final token = await TokenStorage.getToken();
    if (token != null && token.isNotEmpty) return token;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token') ?? prefs.getString('auth_token') ?? prefs.getString('admin_token');
  }

  Future<OwnerModel> registerOwner({
    required String name,
    required String email,
    required String password,
    required String phone,
    String? salonName,
    String? token,
  }) async {
    try {
      final authToken = token ?? await _getToken();
      final uri = Uri.parse(ApiConstants.registerOwner);

      final Map<String, dynamic> body = {
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
        'phone': phone.trim(),
        if (salonName != null && salonName.trim().isNotEmpty)
          'salonName': salonName.trim(),
      };

      debugPrint('POST REGISTER OWNER URL: $uri');

      final response = await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              if (authToken != null && authToken.isNotEmpty)
                'Authorization': 'Bearer $authToken',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 15));

      debugPrint('POST REGISTER OWNER STATUS: ${response.statusCode}');
      debugPrint('POST REGISTER OWNER RESPONSE: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (data is Map<String, dynamic>) {
          return OwnerModel.fromJson(data);
        } else if (data is Map) {
          return OwnerModel.fromJson(Map<String, dynamic>.from(data));
        } else {
          throw const FormatException('Invalid server response');
        }
      } else {
        final errorMessage = data is Map && data['message'] != null
            ? data['message'].toString()
            : 'Failed to register owner (Status: ${response.statusCode})';
        throw Exception(errorMessage);
      }
    } catch (e) {
      debugPrint('Error registering owner: $e');
      rethrow;
    }
  }

  Future<List<ReferralOwner>> getMyReferrals({String? token}) async {
    try {
      final authToken = token ?? await _getToken();
      final uri = Uri.parse(ApiConstants.myReferrals);

      debugPrint('GET MY REFERRALS URL: $uri');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (authToken != null && authToken.isNotEmpty)
            'Authorization': 'Bearer $authToken',
        },
      ).timeout(const Duration(seconds: 15));

      debugPrint('GET MY REFERRALS STATUS: ${response.statusCode}');
      debugPrint('GET MY REFERRALS RESPONSE: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (data is List) {
          return data
              .map((item) => ReferralOwner.fromJson(
                    Map<String, dynamic>.from(item as Map),
                  ))
              .toList();
        } else if (data is Map) {
          final list = data['referrals'] ?? data['data'] ?? data['items'];
          if (list is List) {
            return list
                .map((item) => ReferralOwner.fromJson(
                      Map<String, dynamic>.from(item as Map),
                    ))
                .toList();
          }
        }
        return [];
      } else {
        final errorMessage = data is Map && data['message'] != null
            ? data['message'].toString()
            : 'Failed to fetch referrals (Status: ${response.statusCode})';
        throw Exception(errorMessage);
      }
    } catch (e) {
      debugPrint('Error getting referrals: $e');
      rethrow;
    }
  }

  static MediaType _getMimeType(String path) {
    final ext = path.split('.').last.toLowerCase();
    switch (ext) {
      case 'jpg':
      case 'jpeg':
        return MediaType('image', 'jpeg');
      case 'png':
        return MediaType('image', 'png');
      case 'pdf':
        return MediaType('application', 'pdf');
      default:
        throw Exception(
            'Only JPG, JPEG, PNG and PDF files are allowed (got .$ext)');
    }
  }

  Future<void> recordPayment({
    required String referralId,
    required double amount,
    required String paymentType,
    String? paymentDetails,
    File? proofImage,
    String? notes,
    String? token,
  }) async {
    try {
      final authToken = token ?? await _getToken();
      final uri = Uri.parse(ApiConstants.paymentCollection);

      debugPrint('POST RECORD PAYMENT URL: $uri');
      debugPrint(
          'Referral ID: $referralId, Amount: $amount, Type: $paymentType');

      final request = http.MultipartRequest('POST', uri);
      if (authToken != null && authToken.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $authToken';
      }

      request.fields['referralId'] = referralId;
      request.fields['amount'] = amount.toString();
      request.fields['paymentType'] = paymentType;
      if (paymentDetails != null && paymentDetails.trim().isNotEmpty) {
        request.fields['paymentDetails'] = paymentDetails.trim();
      }
      if (notes != null && notes.trim().isNotEmpty) {
        request.fields['notes'] = notes.trim();
      }

      if (proofImage != null) {
        final mediaType = _getMimeType(proofImage.path);
        final fileName = proofImage.path.split('/').last.split('\\').last;

        debugPrint('Proof File Path: ${proofImage.path}');
        debugPrint('Proof File Name: $fileName');
        debugPrint('Proof MIME Type: ${mediaType.mimeType}');

        final multipartFile = await http.MultipartFile.fromPath(
          'proofImage',
          proofImage.path,
          filename: fileName,
          contentType: mediaType,
        );
        request.files.add(multipartFile);
      }

      final streamedResponse =
          await request.send().timeout(const Duration(seconds: 25));
      final response = await http.Response.fromStream(streamedResponse);

      debugPrint('POST RECORD PAYMENT STATUS: ${response.statusCode}');
      debugPrint('POST RECORD PAYMENT RESPONSE: ${response.body}');

      dynamic data;
      try {
        data = jsonDecode(response.body);
      } catch (_) {
        data = response.body;
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        return;
      } else {
        final errorMessage = data is Map && data['message'] != null
            ? data['message'].toString()
            : (data is String && data.trim().isNotEmpty
                ? data
                : 'Failed to record payment (Status: ${response.statusCode})');
        throw Exception(errorMessage);
      }
    } catch (e) {
      debugPrint('Error recording payment: $e');
      rethrow;
    }
  }

  Future<List<PaymentCollection>> getPaymentHistory(
    String referralId, {
    String? token,
  }) async {
    try {
      final authToken = token ?? await _getToken();
      final uri = Uri.parse(ApiConstants.referralPaymentHistory(referralId));

      debugPrint('GET PAYMENT HISTORY REFERRAL ID: $referralId');
      debugPrint('GET PAYMENT HISTORY URL: $uri');

      final response = await http.get(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          if (authToken != null && authToken.isNotEmpty)
            'Authorization': 'Bearer $authToken',
        },
      ).timeout(const Duration(seconds: 15));

      debugPrint('GET PAYMENT HISTORY STATUS: ${response.statusCode}');
      debugPrint('GET PAYMENT HISTORY RESPONSE: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        List<dynamic> list = [];
        if (data is List) {
          list = data;
        } else if (data is Map && data['payments'] is List) {
          list = data['payments'];
        } else if (data is Map && data['data'] is List) {
          list = data['data'];
        } else {
          return [];
        }

        return list
            .map((item) => PaymentCollection.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ))
            .toList();
      } else {
        final errorMessage = data is Map && data['message'] != null
            ? data['message'].toString()
            : 'Failed to fetch payment history (Status: ${response.statusCode})';
        throw Exception(errorMessage);
      }
    } catch (e) {
      debugPrint('Error getting payment history: $e');
      rethrow;
    }
  }
}
