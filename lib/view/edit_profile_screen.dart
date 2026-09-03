import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

// ---------------------------------------------------------------------------
// MODELS
// ---------------------------------------------------------------------------

class DayHours {
  bool isOpen;
  String open; // "HH:MM"
  String close; // "HH:MM"

  DayHours({this.isOpen = true, this.open = '09:00', this.close = '18:00'});

  factory DayHours.fromJson(Map<String, dynamic> json) => DayHours(
        isOpen: json['isOpen'] ?? true,
        open: json['open'] ?? '09:00',
        close: json['close'] ?? '18:00',
      );

  Map<String, dynamic> toJson() => {'isOpen': isOpen, 'open': open, 'close': close};
}

class WorkingHours {
  Map<String, DayHours> days;

  WorkingHours({Map<String, DayHours>? days})
      : days = days ??
            {
              'monday': DayHours(),
              'tuesday': DayHours(),
              'wednesday': DayHours(),
              'thursday': DayHours(),
              'friday': DayHours(),
              'saturday': DayHours(),
              'sunday': DayHours(isOpen: false),
            };

  factory WorkingHours.fromJson(Map<String, dynamic>? json) {
    if (json == null) return WorkingHours();
    final map = <String, DayHours>{};
    for (final day in ['monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday']) {
      map[day] = json[day] != null ? DayHours.fromJson(json[day]) : DayHours();
    }
    return WorkingHours(days: map);
  }

  Map<String, dynamic> toJson() => days.map((k, v) => MapEntry(k, v.toJson()));
}

// ---------------------------------------------------------------------------
// SCREEN
// ---------------------------------------------------------------------------

class EditProfileScreen extends StatefulWidget {
  final String apiBaseUrl; // e.g. "https://beautyleap.onrender.com"
  final String authToken;
  final Map<String, dynamic>? existingProfile; // pass current GET /api/profile response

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

    _nameCtrl.text = p['name']?.toString() ?? p['owner']?['name']?.toString() ?? '';
    _phoneCtrl.text = p['phone']?.toString() ?? p['owner']?['phone']?.toString() ?? '';
    _emailCtrl.text = p['email']?.toString() ?? p['owner']?['email']?.toString() ?? p['user']?['email']?.toString() ?? '';
    _businessNameCtrl.text = p['businessName']?.toString() ?? p['business']?['businessName']?.toString() ?? '';
    _businessPhoneCtrl.text = p['businessContact']?['phone'] ?? '';
    _businessEmailCtrl.text = p['businessContact']?['email'] ?? '';
    _websiteCtrl.text = p['website'] ?? '';
    _businessDescCtrl.text = p['businessDescription'] ?? '';
    _streetCtrl.text = p['businessAddress']?['street'] ?? p['address']?['street'] ?? '';
    _cityCtrl.text = p['businessAddress']?['city'] ?? p['address']?['city'] ?? '';
    _stateCtrl.text = p['businessAddress']?['state'] ?? p['address']?['state'] ?? '';
    _zipCtrl.text = p['businessAddress']?['zipCode'] ?? p['address']?['zipCode'] ?? '';

    if (p['dateOfBirth'] != null) _dateOfBirth = DateTime.tryParse(p['dateOfBirth']);
    if (p['foundedDate'] != null) _foundedDate = DateTime.tryParse(p['foundedDate']);

    _existingProfileImageUrl = p['profileImage']?.toString() ?? p['avatar']?.toString() ?? p['image']?.toString() ?? p['owner']?['profileImage']?.toString();
    _existingBannerImageUrl = p['bannerImage']?.toString() ?? p['banner']?.toString();
    _existingBusinessImageUrl = p['businessImage']?.toString() ?? p['businessPicture']?.toString() ?? p['logo']?.toString() ?? p['businessLogo']?.toString();

    if (p['businessHours'] != null) {
      _workingHours = WorkingHours.fromJson(Map<String, dynamic>.from(p['businessHours']));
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
    final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
    if (picked == null) return;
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
      initialDate: (isFounded ? _foundedDate : _dateOfBirth) ?? DateTime(now.year - 20),
      firstDate: DateTime(1900),
      lastDate: now,
    );
    if (picked == null) return;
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
    final parts = current.split(':');
    final initial = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    final picked = await showTimePicker(context: context, initialTime: initial);
    if (picked == null) return;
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
  }) async {
    try {
      final uri = Uri.parse('${widget.apiBaseUrl}$endpointPath');
      final request = http.MultipartRequest('POST', uri)
        ..headers['Authorization'] = 'Bearer ${widget.authToken}'
        ..files.add(await http.MultipartFile.fromPath('image', file.path));

      final streamed = await request.send();
      final response = await http.Response.fromStream(streamed);

      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        return body.values.firstWhere(
          (v) => v is String && v.startsWith('/uploads'),
          orElse: () => null,
        );
      }
    } catch (_) {}
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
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
        'businessPhone': _businessPhoneCtrl.text,
        'businessEmail': _businessEmailCtrl.text,
        'businessContact': {
          'phone': _businessPhoneCtrl.text,
          'email': _businessEmailCtrl.text,
        },
        'website': _websiteCtrl.text,
        'businessDescription': _businessDescCtrl.text,
        'street': _streetCtrl.text,
        'city': _cityCtrl.text,
        'state': _stateCtrl.text,
        'zipCode': _zipCtrl.text,
        'address': {
          'street': _streetCtrl.text,
          'city': _cityCtrl.text,
          'state': _stateCtrl.text,
          'zipCode': _zipCtrl.text,
        },
        'businessAddress': {
          'street': _streetCtrl.text,
          'city': _cityCtrl.text,
          'state': _stateCtrl.text,
          'zipCode': _zipCtrl.text,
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
      print('[PUT /api/profile] STATUS: ${response.statusCode} BODY: ${response.body}');

      // 2) images — each via its own upload endpoint
      if (_profileImageFile != null) {
        await _uploadSingleImage(
          endpointPath: '/api/profile/upload-image',
          file: _profileImageFile!,
        );
      }
      if (_bannerImageFile != null) {
        await _uploadSingleImage(
          endpointPath: '/api/profile/upload-banner',
          file: _bannerImageFile!,
        );
      }
      if (_businessImageFile != null) {
        await _uploadSingleImage(
          endpointPath: '/api/profile/upload-business-image',
          file: _businessImageFile!,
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
        title: const Text('Edit Profile', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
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
                onRemove: (_existingBannerImageUrl != null || _bannerImageFile != null)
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
              _textField(_phoneCtrl, 'Phone Number', keyboardType: TextInputType.phone),
              _textField(_emailCtrl, 'Email Address', enabled: false, helper: 'Email cannot be changed'),
              _dateField('Date of Birth', _dateOfBirth, () => _pickDate(isFounded: false)),
              _dateField('Founded Date', _foundedDate, () => _pickDate(isFounded: true)),
            ]),
            const SizedBox(height: 16),

            _cardContainer([
              _sectionTitle('Business Information'),
              _textField(_businessNameCtrl, 'Business Name'),
              _textField(_businessPhoneCtrl, 'Business Phone', keyboardType: TextInputType.phone),
              _textField(_businessEmailCtrl, 'Business Email', keyboardType: TextInputType.emailAddress),
              _textField(_websiteCtrl, 'Website', keyboardType: TextInputType.url),
              _textField(_businessDescCtrl, 'Business Description', maxLines: 4),
            ]),
            const SizedBox(height: 16),

            _cardContainer([
              _sectionTitle('Address Information'),
              _textField(_streetCtrl, 'Street Address'),
              _textField(_cityCtrl, 'City'),
              _textField(_stateCtrl, 'State'),
              _textField(_zipCtrl, 'ZIP Code', keyboardType: TextInputType.number),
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
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.bold)),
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
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: _saving
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF752FED)),
                          )
                        : const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.bold)),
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
        child: Text(text, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
      );

  Widget _imagePickerTile({
    required String label,
    required String subtitle,
    required File? file,
    required String? existingUrl,
    required VoidCallback onPick,
    VoidCallback? onRemove,
  }) {
    ImageProvider? preview;
    if (file != null) {
      preview = FileImage(file);
    } else if (existingUrl != null && existingUrl.isNotEmpty) {
      final fullUrl = existingUrl.startsWith('http') ? existingUrl : '${widget.apiBaseUrl}$existingUrl';
      preview = NetworkImage(fullUrl);
    }

    return Row(
      children: [
        CircleAvatar(radius: 32, backgroundImage: preview, child: preview == null ? const Icon(Icons.image) : null),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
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
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _dateField(String label, DateTime? value, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        child: InputDecorator(
          decoration: InputDecoration(labelText: label, border: const OutlineInputBorder()),
          child: Text(value != null ? DateFormat('dd MMM yyyy').format(value) : 'Select date'),
        ),
      ),
    );
  }

  Widget _workingHoursRow(String dayKey, String dayLabel) {
    final dh = _workingHours.days[dayKey]!;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 48, child: Text(dayLabel, style: const TextStyle(fontWeight: FontWeight.w600))),
          Switch(
            value: dh.isOpen,
            onChanged: (v) => setState(() => dh.isOpen = v),
          ),
          Text(dh.isOpen ? 'Open' : 'Closed', style: const TextStyle(fontSize: 12)),
          const Spacer(),
          if (dh.isOpen) ...[
            _timeChip(dh.open, () => _pickTime(dayKey, isOpenTime: true)),
            const Padding(padding: EdgeInsets.symmetric(horizontal: 4), child: Text('–')),
            _timeChip(dh.close, () => _pickTime(dayKey, isOpenTime: false)),
          ],
        ],
      ),
    );
  }

  Widget _timeChip(String time, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Chip(label: Text(time)),
    );
  }

  String? _requiredValidator(String? v) => (v == null || v.trim().isEmpty) ? 'Required' : null;
}
