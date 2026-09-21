import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:salon_app/controller/auth_controller.dart';
import 'package:salon_app/utils/permission_guard.dart';
import 'package:salon_app/widgets/permission_dialogs.dart';

// ---------------------------------------------------------------------------
// MODELS
// ---------------------------------------------------------------------------

class DayHours {
  bool isOpen;
  String open; // "HH:MM"
  String close; // "HH:MM"

  DayHours({this.isOpen = true, this.open = '', this.close = ''});

  factory DayHours.fromJson(dynamic json) {
    if (json == null) return DayHours(isOpen: true, open: '', close: '');
    if (json is String) {
      final str = json.trim().toLowerCase();
      if (str == 'closed' || str == 'true') {
        return DayHours(isOpen: false, open: '', close: '');
      }
      final parts = str.split('-');
      if (parts.length == 2) {
        return DayHours(
          isOpen: true,
          open: parts[0].trim(),
          close: parts[1].trim(),
        );
      }
      return DayHours(isOpen: true, open: '', close: '');
    } else if (json is Map) {
      final map = Map<String, dynamic>.from(json);
      final closedRaw = map['closed'] ?? map['isClosed'];
      final bool isClosed =
          (closedRaw == true) ||
          (closedRaw?.toString().toLowerCase() == 'true') ||
          (closedRaw?.toString().toLowerCase() == 'closed');
      final openVal = (map['open'] ?? map['openTime'])?.toString().trim() ?? '';
      final closeVal =
          (map['close'] ?? map['closeTime'])?.toString().trim() ?? '';
      return DayHours(
        isOpen: !isClosed,
        open: isClosed ? '' : (openVal.isNotEmpty ? openVal : '09:00'),
        close: isClosed ? '' : (closeVal.isNotEmpty ? closeVal : '18:00'),
      );
    }
    return DayHours(isOpen: true, open: '09:00', close: '18:00');
  }

  dynamic toApi() {
    if (!isOpen) return 'closed';
    final o = open.trim();
    final c = close.trim();
    return {'closed': false, 'open': o, 'close': c};
  }

  Map<String, dynamic> toJson() => {
    'isOpen': isOpen,
    'open': open,
    'close': close,
  };
}

class WorkingHours {
  Map<String, DayHours> days;

  WorkingHours({Map<String, DayHours>? days})
    : days =
          days ??
          {
            'monday': DayHours(isOpen: true, open: '09:00', close: '18:00'),
            'tuesday': DayHours(isOpen: true, open: '09:00', close: '18:00'),
            'wednesday': DayHours(isOpen: true, open: '09:00', close: '18:00'),
            'thursday': DayHours(isOpen: true, open: '09:00', close: '18:00'),
            'friday': DayHours(isOpen: true, open: '09:00', close: '18:00'),
            'saturday': DayHours(isOpen: true, open: '09:00', close: '18:00'),
            'sunday': DayHours(isOpen: true, open: '09:00', close: '18:00'),
          };

  factory WorkingHours.fromJson(Map<String, dynamic>? json) {
    if (json == null) return WorkingHours();
    final map = <String, DayHours>{};
    final daysList = [
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
      'sunday',
    ];
    for (final day in daysList) {
      final val =
          json[day] ??
          json[day[0].toUpperCase() + day.substring(1)] ??
          json[day.substring(0, 3)] ??
          json[day[0].toUpperCase() + day.substring(1, 3)];
      map[day] = val != null
          ? DayHours.fromJson(val)
          : DayHours(isOpen: true, open: '09:00', close: '18:00');
    }
    return WorkingHours(days: map);
  }

  Map<String, dynamic> toApi() => days.map((k, v) => MapEntry(k, v.toApi()));
  Map<String, dynamic> toJson() => toApi();
}

// ---------------------------------------------------------------------------
// SCREEN
// ---------------------------------------------------------------------------

class EditProfileScreen extends StatefulWidget {
  final String apiBaseUrl; // e.g. "https://beautyleap.onrender.com"
  final String authToken;
  final Map<String, dynamic>?
  existingProfile; // pass current GET /api/profile response

  const EditProfileScreen({
    super.key,
    required this.apiBaseUrl,
    required this.authToken,
    this.existingProfile,
  });

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _picker = ImagePicker();
  bool _saving = false;

  // ---- text controllers ----
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController(); // read-only
  final _businessNameCtrl = TextEditingController();
  final _businessPhoneCtrl = TextEditingController();
  final _businessEmailCtrl = TextEditingController();
  final _websiteCtrl = TextEditingController();
  final _businessDescCtrl = TextEditingController();
  final _streetCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _stateCtrl = TextEditingController();
  final _zipCtrl = TextEditingController();

  DateTime? _dateOfBirth;
  DateTime? _foundedDate;

  // ---- images ----
  File? _profileImageFile;
  File? _bannerImageFile;
  File? _businessImageFile;
  String? _existingProfileImageUrl;
  String? _existingBannerImageUrl;
  String? _existingBusinessImageUrl;
  bool _removeBanner = false;

  // ---- working hours ----
  late WorkingHours _workingHours;

  final _days = const [
    ['monday', 'Mon'],
    ['tuesday', 'Tue'],
    ['wednesday', 'Wed'],
    ['thursday', 'Thu'],
    ['friday', 'Fri'],
    ['saturday', 'Sat'],
    ['sunday', 'Sun'],
  ];

  @override
  void initState() {
    super.initState();
    _workingHours = WorkingHours();
    _prefillFromExisting();
  }

  void _prefillFromExisting() {
    final p = widget.existingProfile;
    if (p == null) return;

    final phoneVal =
        p['phone']?.toString() ??
        p['owner']?['phone']?.toString() ??
        p['user']?['phone']?.toString() ??
        '';
    final emailVal =
        p['email']?.toString() ??
        p['owner']?['email']?.toString() ??
        p['user']?['email']?.toString() ??
        '';

    _nameCtrl.text =
        p['name']?.toString() ?? p['owner']?['name']?.toString() ?? '';
    _phoneCtrl.text = phoneVal;
    _emailCtrl.text = emailVal;
    _businessNameCtrl.text =
        p['businessName']?.toString() ??
        p['business']?['businessName']?.toString() ??
        '';
    _businessPhoneCtrl.text =
        p['businessContact']?['phone']?.toString() ??
        p['businessPhone']?.toString() ??
        phoneVal;
    _businessEmailCtrl.text =
        p['businessContact']?['email']?.toString() ??
        p['businessEmail']?.toString() ??
        emailVal;
    _websiteCtrl.text =
        (p['businessContact'] is Map ? p['businessContact']['website'] : null)
            ?.toString() ??
        (p['business'] is Map ? p['business']['website'] : null)?.toString() ??
        p['website']?.toString() ??
        '';

    _businessDescCtrl.text =
        (p['business'] is Map
                ? (p['business']['description'] ??
                      p['business']['businessDescription'])
                : null)
            ?.toString() ??
        p['businessDescription']?.toString() ??
        p['description']?.toString() ??
        '';
    final streetVal =
        (p['businessAddress'] is Map ? p['businessAddress']['street'] : null)
            ?.toString() ??
        (p['address'] is Map ? p['address']['street'] : null)?.toString() ??
        (p['business'] is Map && p['business']['address'] is Map
                ? p['business']['address']['street']
                : null)
            ?.toString() ??
        (p['owner'] is Map && p['owner']['address'] is Map
                ? p['owner']['address']['street']
                : null)
            ?.toString() ??
        p['street']?.toString() ??
        p['streetAddress']?.toString() ??
        p['area']?.toString() ??
        (p['address'] is String ? p['address'] : null)?.toString() ??
        '';

    final cityVal =
        (p['businessAddress'] is Map ? p['businessAddress']['city'] : null)
            ?.toString() ??
        (p['address'] is Map ? p['address']['city'] : null)?.toString() ??
        (p['business'] is Map && p['business']['address'] is Map
                ? p['business']['address']['city']
                : null)
            ?.toString() ??
        (p['owner'] is Map && p['owner']['address'] is Map
                ? p['owner']['address']['city']
                : null)
            ?.toString() ??
        p['city']?.toString() ??
        p['location']?.toString() ??
        p['currentArea']?.toString() ??
        p['area']?.toString() ??
        (p['business'] is Map ? p['business']['city']?.toString() : null) ??
        (p['owner'] is Map ? p['owner']['city']?.toString() : null) ??
        (p['address'] is String ? p['address'] : null)?.toString() ??
        '';

    final stateVal =
        (p['businessAddress'] is Map ? p['businessAddress']['state'] : null)
            ?.toString() ??
        (p['address'] is Map ? p['address']['state'] : null)?.toString() ??
        (p['business'] is Map && p['business']['address'] is Map
                ? p['business']['address']['state']
                : null)
            ?.toString() ??
        (p['owner'] is Map && p['owner']['address'] is Map
                ? p['owner']['address']['state']
                : null)
            ?.toString() ??
        p['state']?.toString() ??
        (p['business'] is Map ? p['business']['state']?.toString() : null) ??
        (p['owner'] is Map ? p['owner']['state']?.toString() : null) ??
        '';

    final zipVal =
        (p['businessAddress'] is Map
                ? (p['businessAddress']['zipCode'] ??
                      p['businessAddress']['zip'] ??
                      p['businessAddress']['pincode'])
                : null)
            ?.toString() ??
        (p['address'] is Map
                ? (p['address']['zipCode'] ??
                      p['address']['zip'] ??
                      p['address']['pincode'])
                : null)
            ?.toString() ??
        (p['business'] is Map && p['business']['address'] is Map
                ? (p['business']['address']['zipCode'] ??
                      p['business']['address']['zip'])
                : null)
            ?.toString() ??
        p['zipCode']?.toString() ??
        p['zip']?.toString() ??
        p['pincode']?.toString() ??
        '';

    _streetCtrl.text = streetVal;
    _cityCtrl.text = cityVal;
    _stateCtrl.text = stateVal;
    _zipCtrl.text = zipVal;

    if (p['dateOfBirth'] != null)
      _dateOfBirth = DateTime.tryParse(p['dateOfBirth']);
    if (p['foundedDate'] != null)
      _foundedDate = DateTime.tryParse(p['foundedDate']);

    _existingProfileImageUrl =
        p['profileImage']?.toString() ??
        p['avatar']?.toString() ??
        p['image']?.toString() ??
        p['owner']?['profileImage']?.toString();
    _existingBannerImageUrl =
        p['bannerImage']?.toString() ?? p['banner']?.toString();
    _existingBusinessImageUrl =
        p['businessImage']?.toString() ??
        p['businessPicture']?.toString() ??
        p['logo']?.toString() ??
        p['businessLogo']?.toString();

    final hoursRaw =
        p['businessHours'] ??
        (p['business'] is Map ? p['business']['businessHours'] : null) ??
        (p['data'] is Map
            ? (p['data']['businessHours'] ??
                  (p['data']['business'] is Map
                      ? p['data']['business']['businessHours']
                      : null))
            : null);
    if (hoursRaw != null && hoursRaw is Map) {
      _workingHours = WorkingHours.fromJson(
        Map<String, dynamic>.from(hoursRaw),
      );
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _businessNameCtrl.dispose();
    _businessPhoneCtrl.dispose();
    _businessEmailCtrl.dispose();
    _websiteCtrl.dispose();
    _businessDescCtrl.dispose();
    _streetCtrl.dispose();
    _cityCtrl.dispose();
    _stateCtrl.dispose();
    _zipCtrl.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------------
  // IMAGE PICKING
  // ---------------------------------------------------------------------

  Future<void> _pickImage(String target) async {
    final user = context.read<AuthController>().user;
    if (user != null && target == 'profile') {
      final allowed = checkPermission(
        context: context,
        user: user,
        permission: AppPermissions.canEditProfilePhoto,
        deniedMessage: 'You do not have permission to edit profile photo',
        disabledMessage: 'Profile photo editing has been disabled',
      );
      if (!allowed) return;
    }
    final picked = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    setState(() {
      switch (target) {
        case 'profile':
          _profileImageFile = File(picked.path);
          break;
        case 'banner':
          _bannerImageFile = File(picked.path);
          _removeBanner = false;
          break;
        case 'business':
          _businessImageFile = File(picked.path);
          break;
      }
    });
  }

  // ---------------------------------------------------------------------
  // DATE PICKING
  // ---------------------------------------------------------------------

  Future<void> _pickDate({required bool isFounded}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate:
          (isFounded ? _foundedDate : _dateOfBirth) ?? DateTime(now.year - 20),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isFounded) {
        _foundedDate = picked;
      } else {
        _dateOfBirth = picked;
      }
    });
  }

  Future<void> _pickTime(String day, {required bool isOpenTime}) async {
    final dh = _workingHours.days[day]!;
    final current = isOpenTime ? dh.open : dh.close;
    int hour = isOpenTime ? 9 : 18;
    int minute = 0;

    if (current.contains(':')) {
      final parts = current.split(':');
      if (parts.length == 2) {
        hour = int.tryParse(parts[0].trim()) ?? (isOpenTime ? 9 : 18);
        minute = int.tryParse(parts[1].trim()) ?? 0;
      }
    }

    final initial = TimeOfDay(hour: hour, minute: minute);
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null || !mounted) return;
    final formatted =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    setState(() {
      if (isOpenTime) {
        dh.open = formatted;
      } else {
        dh.close = formatted;
      }
    });
  }

  // ---------------------------------------------------------------------
  // SUBMIT (MULTI-ENDPOINT PATTERN)
  // ---------------------------------------------------------------------

  Future<String?> _uploadSingleImage({
    required String endpointPath,
    required File file,
    String fieldName = 'image',
  }) async {
    try {
      final uri = Uri.parse('${widget.apiBaseUrl}$endpointPath');
      final request = http.MultipartRequest('POST', uri)
        ..headers['Authorization'] = 'Bearer ${widget.authToken}';

      final String ext = file.path.split('.').last.toLowerCase();
      final MediaType contentType = (ext == 'png')
          ? MediaType('image', 'png')
          : (ext == 'webp')
              ? MediaType('image', 'webp')
              : MediaType('image', 'jpeg');

      request.files.add(
        await http.MultipartFile.fromPath(
          fieldName,
          file.path,
          contentType: contentType,
        ),
      );

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);

      // ignore: avoid_print
      print(
        '[POST $endpointPath] STATUS: ${response.statusCode} BODY: ${response.body}',
      );

      if (response.statusCode >= 200 && response.statusCode < 300) {
        try {
          final body = jsonDecode(response.body);
          if (body is Map) {
            final url = body['imageUrl']?.toString() ??
                body['url']?.toString() ??
                body['bannerImage']?.toString() ??
                body['businessImage']?.toString() ??
                body['profileImage']?.toString() ??
                body['image']?.toString() ??
                body.values.firstWhere(
                  (v) =>
                      v is String &&
                      (v.startsWith('/uploads') || v.startsWith('http')),
                  orElse: () => null,
                )?.toString();
            return url;
          }
        } catch (_) {}
        return null;
      } else {
        _showError('Upload failed ($endpointPath): Status ${response.statusCode}');
      }
    } catch (e) {
      _showError('Upload error ($endpointPath): $e');
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final user = context.read<AuthController>().user;
    if (user != null) {
      final allowedProfile = checkPermission(
        context: context,
        user: user,
        permission: AppPermissions.canEditProfile,
        deniedMessage: 'You do not have permission to edit profile',
        disabledMessage: 'Profile editing has been disabled',
      );
      if (!allowedProfile) return;

      final initialPhone =
          widget.existingProfile?['phone']?.toString() ??
          widget.existingProfile?['owner']?['phone']?.toString() ??
          widget.existingProfile?['user']?['phone']?.toString() ??
          '';
      if (_phoneCtrl.text.trim() != initialPhone.trim()) {
        final allowedContact = checkPermission(
          context: context,
          user: user,
          permission: AppPermissions.canEditContactNumber,
          deniedMessage: 'You do not have permission to edit contact number',
          disabledMessage: 'Editing contact number has been disabled',
        );
        if (!allowedContact) return;
      }

      if (_profileImageFile != null) {
        final allowedPhoto = checkPermission(
          context: context,
          user: user,
          permission: AppPermissions.canEditProfilePhoto,
          deniedMessage: 'You do not have permission to edit profile photo',
          disabledMessage: 'Editing profile photo has been disabled',
        );
        if (!allowedPhoto) return;
      }
    }

    setState(() => _saving = true);

    try {
      // 1) text fields via PUT /api/profile
      final profileUri = Uri.parse('${widget.apiBaseUrl}/api/profile');
      final textBody = {
        'name': _nameCtrl.text,
        'phone': _phoneCtrl.text,
        if (_dateOfBirth != null)
          'dateOfBirth': DateFormat('yyyy-MM-dd').format(_dateOfBirth!),
        if (_foundedDate != null)
          'foundedDate': DateFormat('yyyy-MM-dd').format(_foundedDate!),
        'businessName': _businessNameCtrl.text,
        'website': _websiteCtrl.text.trim(),
        'description': _businessDescCtrl.text.trim(),
        'businessDescription': _businessDescCtrl.text.trim(),
        'businessContact': {
          'phone': _businessPhoneCtrl.text.trim(),
          'email': _businessEmailCtrl.text.trim(),
          'website': _websiteCtrl.text.trim(),
        },
        'business': {
          'businessName': _businessNameCtrl.text.trim(),
          'name': _businessNameCtrl.text.trim(),
          'phone': _businessPhoneCtrl.text.trim(),
          'email': _businessEmailCtrl.text.trim(),
          'website': _websiteCtrl.text.trim(),
          'description': _businessDescCtrl.text.trim(),
          'businessDescription': _businessDescCtrl.text.trim(),
        },
        'street': _streetCtrl.text.trim(),
        'city': _cityCtrl.text.trim(),
        'state': _stateCtrl.text.trim(),
        'zipCode': _zipCtrl.text.trim(),
        'location': _cityCtrl.text.trim().isNotEmpty
            ? _cityCtrl.text.trim()
            : _streetCtrl.text.trim(),
        'area': _streetCtrl.text.trim().isNotEmpty
            ? _streetCtrl.text.trim()
            : _cityCtrl.text.trim(),
        'currentArea': _cityCtrl.text.trim(),
        'address': {
          'street': _streetCtrl.text.trim(),
          'city': _cityCtrl.text.trim(),
          'state': _stateCtrl.text.trim(),
          'zipCode': _zipCtrl.text.trim(),
        },
        'businessAddress': {
          'street': _streetCtrl.text.trim(),
          'city': _cityCtrl.text.trim(),
          'state': _stateCtrl.text.trim(),
          'zipCode': _zipCtrl.text.trim(),
        },
        'businessHours': _workingHours.toJson(),
      };

      final response = await http.put(
        profileUri,
        headers: {
          'Authorization': 'Bearer ${widget.authToken}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode(textBody),
      );

      // ignore: avoid_print
      print(
        '[PUT /api/profile] STATUS: ${response.statusCode} BODY: ${response.body}',
      );

      // Also update business details & hours directly via PUT /api/auth/business
      try {
        final Map<String, dynamic> formattedHours = {};
        _workingHours.days.forEach((key, dayHours) {
          if (!dayHours.isOpen) {
            formattedHours[key] = {'open': '', 'close': '', 'closed': true};
          } else {
            final o = dayHours.open.trim().isNotEmpty
                ? dayHours.open.trim()
                : '09:00';
            final c = dayHours.close.trim().isNotEmpty
                ? dayHours.close.trim()
                : '18:00';
            formattedHours[key] = {'open': o, 'close': c, 'closed': false};
          }
        });

        final businessPayload = {
          'businessName': _businessNameCtrl.text.trim(),
          'businessContact': {
            'phone': _businessPhoneCtrl.text.trim(),
            'email': _businessEmailCtrl.text.trim(),
            'website': _websiteCtrl.text.trim(),
          },
          'address': {
            'street': _streetCtrl.text.trim(),
            'city': _cityCtrl.text.trim(),
            'state': _stateCtrl.text.trim(),
            'zipCode': _zipCtrl.text.trim(),
            'country': 'India',
          },
          'description': _businessDescCtrl.text.trim(),
          'businessHours': formattedHours,
        };

        final bRes = await http.put(
          Uri.parse('${widget.apiBaseUrl}/api/auth/business'),
          headers: {
            'Authorization': 'Bearer ${widget.authToken}',
            'Content-Type': 'application/json',
          },
          body: jsonEncode(businessPayload),
        );
        // ignore: avoid_print
        print(
          '[PUT /api/auth/business] STATUS: ${bRes.statusCode} BODY: ${bRes.body}',
        );
      } catch (_) {}

      String? uploadedProfileUrl;
      String? uploadedBannerUrl;
      String? uploadedBusinessUrl;

      // 2) images — each via its own upload endpoint & field name
      if (_profileImageFile != null) {
        uploadedProfileUrl = await _uploadSingleImage(
          endpointPath: '/api/profile/upload-image',
          file: _profileImageFile!,
          fieldName: 'profileImage',
        );
      }
      if (_bannerImageFile != null) {
        uploadedBannerUrl = await _uploadSingleImage(
          endpointPath: '/api/auth/business/upload-banner',
          file: _bannerImageFile!,
          fieldName: 'bannerImage',
        );
      }
      if (_businessImageFile != null) {
        uploadedBusinessUrl = await _uploadSingleImage(
          endpointPath: '/api/auth/business/upload-image',
          file: _businessImageFile!,
          fieldName: 'businessImage',
        );
      }
      if (_removeBanner) {
        try {
          await http.delete(
            Uri.parse('${widget.apiBaseUrl}/api/profile/banner'),
            headers: {'Authorization': 'Bearer ${widget.authToken}'},
          );
        } catch (_) {}
      }

      if (response.statusCode >= 200 && response.statusCode < 300) {
        // Step 3: re-fetch fresh profile so caller can refresh the UI
        final freshRes = await http.get(
          Uri.parse('${widget.apiBaseUrl}/api/profile'),
          headers: {'Authorization': 'Bearer ${widget.authToken}'},
        );
        dynamic freshProfile;
        try {
          freshProfile = jsonDecode(freshRes.body);
        } catch (_) {
          try {
            freshProfile = jsonDecode(response.body);
          } catch (_) {
            freshProfile = {'success': true};
          }
        }

        if (freshProfile is Map<String, dynamic>) {
          if (uploadedProfileUrl != null) freshProfile['profileImage'] = uploadedProfileUrl;
          if (uploadedBannerUrl != null) freshProfile['bannerImage'] = uploadedBannerUrl;
          if (uploadedBusinessUrl != null) freshProfile['businessImage'] = uploadedBusinessUrl;
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Profile updated successfully')),
          );
          Navigator.pop(context, freshProfile);
        }
      } else {
        dynamic body;
        try {
          body = jsonDecode(response.body);
        } catch (_) {}
        _showError(body?['message'] ?? 'Failed to update profile');
      }
    } catch (e) {
      _showError('Something went wrong: $e');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showError(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  // ---------------------------------------------------------------------
  // UI
  // ---------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFA467DC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFA467DC),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Edit Profile',
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Cancel',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 40),
          children: [
            _cardContainer([
              _sectionTitle('Profile Image'),
              _imagePickerTile(
                label: 'Change Profile Picture',
                subtitle: 'Upload a new profile image',
                file: _profileImageFile,
                existingUrl: _existingProfileImageUrl,
                onPick: () => _pickImage('profile'),
              ),
              const SizedBox(height: 16),

              _sectionTitle('Banner Image'),
              _imagePickerTile(
                label: 'Change Banner Image',
                subtitle: 'Recommended size: 1200×400px',
                file: _bannerImageFile,
                existingUrl: _removeBanner ? null : _existingBannerImageUrl,
                onPick: () => _pickImage('banner'),
                isRectangle: true,
                onRemove:
                    (_existingBannerImageUrl != null ||
                        _bannerImageFile != null)
                    ? () => setState(() {
                        _bannerImageFile = null;
                        _removeBanner = true;
                      })
                    : null,
              ),
              const SizedBox(height: 16),

              _sectionTitle('Business Image'),
              _imagePickerTile(
                label: 'Change Business Picture',
                subtitle: 'Upload a new business profile image',
                file: _businessImageFile,
                existingUrl: _existingBusinessImageUrl,
                onPick: () => _pickImage('business'),
              ),
            ]),
            const SizedBox(height: 16),

            _cardContainer([
              _sectionTitle('Personal Information'),
              _textField(_nameCtrl, 'Full Name', validator: _requiredValidator),
              _textField(
                _phoneCtrl,
                'Phone Number',
                keyboardType: TextInputType.phone,
              ),
              _textField(
                _emailCtrl,
                'Email Address',
                enabled: false,
                helper: 'Email cannot be changed',
              ),
              _dateField(
                'Date of Birth',
                _dateOfBirth,
                () => _pickDate(isFounded: false),
              ),
              _dateField(
                'Founded Date',
                _foundedDate,
                () => _pickDate(isFounded: true),
              ),
            ]),
            const SizedBox(height: 16),

            _cardContainer([
              _sectionTitle('Business Information'),
              _textField(_businessNameCtrl, 'Business Name'),
              _textField(
                _businessPhoneCtrl,
                'Business Phone',
                keyboardType: TextInputType.phone,
              ),
              _textField(
                _businessEmailCtrl,
                'Business Email',
                keyboardType: TextInputType.emailAddress,
              ),
              _textField(
                _websiteCtrl,
                'Website',
                keyboardType: TextInputType.url,
              ),
              _textField(
                _businessDescCtrl,
                'Business Description',
                maxLines: 4,
              ),
            ]),
            const SizedBox(height: 16),

            _cardContainer([
              _sectionTitle('Address Information'),
              _textField(_streetCtrl, 'Street Address'),
              _textField(_cityCtrl, 'City'),
              _textField(_stateCtrl, 'State'),
              _textField(
                _zipCtrl,
                'ZIP Code',
                keyboardType: TextInputType.number,
              ),
            ]),
            const SizedBox(height: 16),

            _cardContainer([
              _sectionTitle('Working Hours'),
              ..._days.map((d) => _workingHoursRow(d[0], d[1])),
            ]),
            const SizedBox(height: 24),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _saving ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF752FED),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _saving
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFF752FED),
                            ),
                          )
                        : const Text(
                            'Save Changes',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _cardContainer(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  // ---- helper widgets ----

  Widget _sectionTitle(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8, top: 4),
    child: Text(
      text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
    ),
  );

  Widget _imagePickerTile({
    required String label,
    required String subtitle,
    required File? file,
    required String? existingUrl,
    required VoidCallback onPick,
    VoidCallback? onRemove,
    bool isRectangle = false,
  }) {
    ImageProvider? preview;
    if (file != null) {
      preview = FileImage(file);
    } else if (existingUrl != null && existingUrl.isNotEmpty) {
      final fullUrl = existingUrl.startsWith('http')
          ? existingUrl
          : '${widget.apiBaseUrl}$existingUrl';
      preview = NetworkImage(fullUrl);
    }

    Widget avatarWidget;
    if (isRectangle) {
      avatarWidget = Container(
        width: 80,
        height: 54,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          color: const Color(0xFFF3F4F6),
          image: preview != null
              ? DecorationImage(image: preview, fit: BoxFit.cover)
              : null,
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: preview == null
            ? const Icon(Icons.image_outlined, color: Color(0xFF9CA3AF), size: 24)
            : null,
      );
    } else {
      avatarWidget = CircleAvatar(
        radius: 30,
        backgroundColor: const Color(0xFFF3F4F6),
        backgroundImage: preview,
        child: preview == null
            ? const Icon(Icons.person_outline, color: Color(0xFF9CA3AF), size: 24)
            : null,
      );
    }

    return Row(
      children: [
        avatarWidget,
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                subtitle,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              Row(
                children: [
                  TextButton(onPressed: onPick, child: Text(label)),
                  if (onRemove != null)
                    TextButton(
                      onPressed: onRemove,
                      style: TextButton.styleFrom(foregroundColor: Colors.red),
                      child: const Text('Remove'),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _textField(
    TextEditingController controller,
    String label, {
    bool enabled = true,
    String? helper,
    TextInputType? keyboardType,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        keyboardType: keyboardType,
        maxLines: maxLines,
        validator: validator,
        decoration: InputDecoration(
          labelText: label,
          helperText: helper,
          filled: true,
          fillColor: enabled ? Colors.white : const Color(0xFFF9FAFB),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          labelStyle: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
          floatingLabelStyle: const TextStyle(
            color: Color(0xFF752FED),
            fontWeight: FontWeight.w600,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
          ),
          disabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFFF3F4F6)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Color(0xFF752FED), width: 1.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.red),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.red, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _dateField(String label, DateTime? value, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            labelStyle: const TextStyle(color: Color(0xFF6B7280), fontSize: 14),
            floatingLabelStyle: const TextStyle(
              color: Color(0xFF752FED),
              fontWeight: FontWeight.w600,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(
                color: Color(0xFF752FED),
                width: 1.5,
              ),
            ),
          ),
          child: Text(
            value != null
                ? DateFormat('dd MMM yyyy').format(value)
                : 'Select date',
            style: TextStyle(
              color: value != null
                  ? const Color(0xFF1F2937)
                  : const Color(0xFF9CA3AF),
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  Widget _workingHoursRow(String dayKey, String dayLabel) {
    final dh = _workingHours.days[dayKey]!;
    final isClosed = !dh.isOpen;

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: const Color(0xFFE5E7EB)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 36,
            child: Text(
              dayLabel,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
          ),
          const SizedBox(width: 8),

          // Checkbox + Closed label
          InkWell(
            onTap: () {
              setState(() {
                dh.isOpen = !dh.isOpen;
              });
            },
            borderRadius: BorderRadius.circular(6),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: Checkbox(
                      value: isClosed,
                      activeColor: const Color(0xFF752FED),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      side: const BorderSide(
                        color: Color(0xFF9CA3AF),
                        width: 1.5,
                      ),
                      onChanged: (val) {
                        setState(() {
                          dh.isOpen = !(val ?? false);
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 6),
                  const Text(
                    'Closed',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF374151),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Spacer(),

          if (dh.isOpen) ...[
            _timeColumn(
              label: 'Open',
              timeStr: dh.open,
              onTap: () => _pickTime(dayKey, isOpenTime: true),
            ),
            const SizedBox(width: 8),
            _timeColumn(
              label: 'Close',
              timeStr: dh.close,
              onTap: () => _pickTime(dayKey, isOpenTime: false),
            ),
          ],
        ],
      ),
    );
  }

  Widget _timeColumn({
    required String label,
    required String timeStr,
    required VoidCallback onTap,
  }) {
    final displayText = timeStr.trim().isEmpty ? '--:--' : timeStr;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: Color(0xFF6B7280),
          ),
        ),
        const SizedBox(height: 3),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: 86,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: const Color(0xFFD1D5DB)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  displayText,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: displayText == '--:--'
                        ? const Color(0xFF9CA3AF)
                        : const Color(0xFF1F2937),
                  ),
                ),
                const Icon(
                  Icons.access_time_rounded,
                  size: 14,
                  color: Color(0xFF6B7280),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String? _requiredValidator(String? v) =>
      (v == null || v.trim().isEmpty) ? 'Required' : null;
}
