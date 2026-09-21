import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../controller/business_controller.dart';
import '../model/business_model.dart';
import '../services/token_storage.dart';
import '../utils/api_constants.dart';

class BusinessInfoScreen extends StatefulWidget {
  final bool isPink;
  const BusinessInfoScreen({super.key, this.isPink = false});

  @override
  State<BusinessInfoScreen> createState() => _BusinessInfoScreenState();
}

class _BusinessInfoScreenState extends State<BusinessInfoScreen> {
  final _formKey = GlobalKey<FormState>();

  File? _bannerFile;
  File? _businessPhotoFile;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickBanner() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _bannerFile = File(picked.path);
      });
    }
  }

  Future<void> _pickBusinessPhoto() async {
    final picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() {
        _businessPhotoFile = File(picked.path);
      });
    }
  }

  // Business Details Controllers
  late TextEditingController _businessNameController;
  late TextEditingController _foundedDateController;
  late TextEditingController _descriptionController;

  // Contact Controllers
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _websiteController;

  // Address Controllers
  late TextEditingController _streetController;
  late TextEditingController _cityController;
  late TextEditingController _stateController;
  late TextEditingController _zipCodeController;
  late TextEditingController _countryController;

  // Social Media Controllers
  late TextEditingController _facebookController;
  late TextEditingController _instagramController;
  late TextEditingController _twitterController;
  late TextEditingController _linkedinController;

  // Working Hours State
  final Map<String, Map<String, dynamic>> _workingHours = {
    'monday': {'closed': false, 'open': '', 'close': ''},
    'tuesday': {'closed': false, 'open': '', 'close': ''},
    'wednesday': {'closed': false, 'open': '', 'close': ''},
    'thursday': {'closed': false, 'open': '', 'close': ''},
    'friday': {'closed': false, 'open': '', 'close': ''},
    'saturday': {'closed': false, 'open': '', 'close': ''},
    'sunday': {'closed': false, 'open': '', 'close': ''},
  };

  bool _initializedWithData = false;

  Color get _primaryColor =>
      widget.isPink ? const Color(0xFFEC4899) : const Color(0xFF2563EB);

  Color get _iconBgColor =>
      widget.isPink ? const Color(0xFFFCE7F3) : const Color(0xFFDBEAFE);

  @override
  void initState() {
    super.initState();
    _initControllers();
    final business = context.read<BusinessController>().businessModel;
    if (business != null) {
      _populateControllers(business);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctrl = context.read<BusinessController>();
      if (ctrl.businessModel != null) {
        _populateControllers(ctrl.businessModel);
      } else {
        ctrl.getBusinessProfile().then((_) {
          if (mounted && ctrl.businessModel != null) {
            setState(() {
              _populateControllers(ctrl.businessModel);
            });
          }
        });
      }
    });
  }

  void _initControllers() {
    _businessNameController = TextEditingController();
    _foundedDateController = TextEditingController();
    _descriptionController = TextEditingController();

    _phoneController = TextEditingController();
    _emailController = TextEditingController();
    _websiteController = TextEditingController();

    _streetController = TextEditingController();
    _cityController = TextEditingController();
    _stateController = TextEditingController();
    _zipCodeController = TextEditingController();
    _countryController = TextEditingController(text: 'India');

    _facebookController = TextEditingController();
    _instagramController = TextEditingController();
    _twitterController = TextEditingController();
    _linkedinController = TextEditingController();
  }

  void _populateControllers(BusinessModel? business) {
    if (business == null) return;

    _businessNameController.text = business.businessName ?? '';
    _foundedDateController.text = '';
    _descriptionController.text = '';

    if (business.businessContact != null) {
      _phoneController.text = business.businessContact?.phone ?? '';
      _emailController.text = business.businessContact?.email ?? '';
      _websiteController.text = business.businessContact?.website ?? '';
    }

    if (business.address != null) {
      _streetController.text = business.address?.street ?? '';
      _cityController.text = business.address?.city ?? '';
      _stateController.text = business.address?.state ?? '';
      _zipCodeController.text = business.address?.zipCode ?? '';
      _countryController.text = business.address?.country ?? 'India';
    }

    if (business.socialMedia != null) {
      _facebookController.text = business.socialMedia?.facebook ?? '';
      _instagramController.text = business.socialMedia?.instagram ?? '';
      _twitterController.text = business.socialMedia?.twitter ?? '';
      _linkedinController.text = business.socialMedia?.linkedin ?? '';
    }

    if (business.businessHours != null) {
      final hours = business.businessHours!;
      void populateDay(String dayKey, DayHours? dayHours) {
        if (dayHours != null) {
          _workingHours[dayKey] = {
            'closed': dayHours.closed ?? false,
            'open': dayHours.openTime ?? '',
            'close': dayHours.closeTime ?? '',
          };
        }
      }

      populateDay('monday', hours.monday);
      populateDay('tuesday', hours.tuesday);
      populateDay('wednesday', hours.wednesday);
      populateDay('thursday', hours.thursday);
      populateDay('friday', hours.friday);
      populateDay('saturday', hours.saturday);
      populateDay('sunday', hours.sunday);
    }

    _initializedWithData = true;
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _foundedDateController.dispose();
    _descriptionController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _websiteController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipCodeController.dispose();
    _countryController.dispose();
    _facebookController.dispose();
    _instagramController.dispose();
    _twitterController.dispose();
    _linkedinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final businessController = context.watch<BusinessController>();

    if (businessController.businessModel != null &&
        (!_initializedWithData || _businessNameController.text.isEmpty)) {
      _populateControllers(businessController.businessModel);
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Container(
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.15),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(),
              Expanded(
                child:
                    businessController.isLoading &&
                        businessController.businessModel == null
                    ? const Center(child: CircularProgressIndicator())
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              if (widget.isPink) ...[
                                _buildBannerSection(businessController.businessModel),
                                const SizedBox(height: 16),
                                _buildProfilePhotoSection(businessController.businessModel),
                                const SizedBox(height: 16),
                              ],
                              _buildBusinessDetailsSection(),
                              const SizedBox(height: 16),
                              _buildContactSection(),
                              const SizedBox(height: 16),
                              _buildAddressSection(),
                              if (widget.isPink) ...[
                                const SizedBox(height: 16),
                                _buildWorkingHoursSection(),
                                const SizedBox(height: 16),
                                _buildSocialMediaSection(),
                              ],
                            ],
                          ),
                        ),
                      ),
              ),
              _buildButtons(businessController),
            ],
          ),
        ),
      ),
    );
  }

  // ── 1. HEADER ──────────────────────────────────────────────
  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF3F4F6))),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: _iconBgColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              widget.isPink ? Icons.storefront : Icons.business,
              size: 20,
              color: _primaryColor,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.isPink ? 'Business Settings' : 'Business Information',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                Text(
                  widget.isPink
                      ? 'View and edit business details'
                      : 'Update your salon details',
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(8),
            ),
            child: IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.close, size: 20, color: Color(0xFF6B7280)),
            ),
          ),
        ],
      ),
    );
  }

  // ── 2. BANNER IMAGE SECTION ──────────────────────────────────
  Widget _buildBannerSection(BusinessModel? business) {
    ImageProvider? preview;
    if (_bannerFile != null) {
      preview = FileImage(_bannerFile!);
    } else if (business?.bannerImage != null &&
        business!.bannerImage!.isNotEmpty) {
      final url = business.bannerImage!.startsWith('http')
          ? business.bannerImage!
          : '${ApiConstants.baseUrl}${business.bannerImage}';
      preview = NetworkImage(url);
    }

    return _buildCardWrapper(
      title: 'Banner Image',
      titleIcon: Icons.image_outlined,
      titleIconColor: _primaryColor,
      child: Row(
        children: [
          Container(
            width: 100,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
              image: preview != null
                  ? DecorationImage(image: preview, fit: BoxFit.cover)
                  : null,
            ),
            child: preview == null
                ? const Center(child: Icon(Icons.image, color: Colors.grey))
                : null,
          ),
          const SizedBox(width: 16),
          ElevatedButton.icon(
            onPressed: _pickBanner,
            icon: const Icon(Icons.upload_file, size: 16),
            label: const Text('Choose Banner', style: TextStyle(fontSize: 12)),
            style: ElevatedButton.styleFrom(
              backgroundColor: _iconBgColor,
              foregroundColor: _primaryColor,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── 3. PROFILE PHOTO SECTION ────────────────────────────────
  Widget _buildProfilePhotoSection(BusinessModel? business) {
    ImageProvider? preview;
    if (_businessPhotoFile != null) {
      preview = FileImage(_businessPhotoFile!);
    } else if (business?.businessImage != null &&
        business!.businessImage!.isNotEmpty) {
      final url = business.businessImage!.startsWith('http')
          ? business.businessImage!
          : '${ApiConstants.baseUrl}${business.businessImage}';
      preview = NetworkImage(url);
    }

    return _buildCardWrapper(
      title: 'Business Profile Photo',
      titleIcon: Icons.account_box_outlined,
      titleIconColor: _primaryColor,
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
              image: preview != null
                  ? DecorationImage(image: preview, fit: BoxFit.cover)
                  : null,
            ),
            child: preview == null
                ? const Center(child: Icon(Icons.store, color: Colors.grey))
                : null,
          ),
          const SizedBox(width: 16),
          ElevatedButton.icon(
            onPressed: _pickBusinessPhoto,
            icon: const Icon(Icons.upload_file, size: 16),
            label: const Text('Choose Image', style: TextStyle(fontSize: 12)),
            style: ElevatedButton.styleFrom(
              backgroundColor: _iconBgColor,
              foregroundColor: _primaryColor,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── 4. BUSINESS DETAILS ─────────────────────────────────────
  Widget _buildBusinessDetailsSection() {
    return _buildCardWrapper(
      title: 'Business Details',
      titleIcon: Icons.business_outlined,
      titleIconColor: _primaryColor,
      child: Column(
        children: [
          _buildInput(_businessNameController, 'Business Name', 'yadav ji'),
          const SizedBox(height: 12),
          _buildInput(
            _foundedDateController,
            'Founded Date',
            'dd-mm-yyyy',
            suffixIcon: Icons.calendar_today_outlined,
          ),
          const SizedBox(height: 12),
          _buildInput(
            _descriptionController,
            'Description',
            'Describe your business...',
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  // ── 5. CONTACT INFORMATION ──────────────────────────────────
  Widget _buildContactSection() {
    return _buildCardWrapper(
      title: 'Contact Information',
      titleIcon: Icons.phone_outlined,
      titleIconColor: _primaryColor,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildInput(
                  _phoneController,
                  'Business Phone',
                  '85697456316',
                  keyboardType: TextInputType.phone,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInput(
                  _emailController,
                  'Business Email',
                  'arpityadav3426@gmail.com',
                  keyboardType: TextInputType.emailAddress,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildInput(
            _websiteController,
            'Website',
            'https://www.yourbusiness.com',
            keyboardType: TextInputType.url,
          ),
        ],
      ),
    );
  }

  // ── 6. ADDRESS SECTION ──────────────────────────────────────
  Widget _buildAddressSection() {
    return _buildCardWrapper(
      title: 'Address',
      titleIcon: Icons.location_on_outlined,
      titleIconColor: _primaryColor,
      child: Column(
        children: [
          _buildInput(_streetController, 'Street Address', 'Amroha'),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildInput(_cityController, 'City', 'Amroha')),
              const SizedBox(width: 8),
              Expanded(child: _buildInput(_stateController, 'State', 'UP')),
              const SizedBox(width: 8),
              Expanded(
                child: _buildInput(
                  _zipCodeController,
                  'ZIP Code',
                  '244221',
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── 7. WORKING HOURS SECTION ────────────────────────────────
  Widget _buildWorkingHoursSection() {
    const days = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];

    const Map<String, String> shortDays = {
      'monday': 'Mon',
      'tuesday': 'Tue',
      'wednesday': 'Wed',
      'thursday': 'Thu',
      'friday': 'Fri',
      'saturday': 'Sat',
      'sunday': 'Sun',
    };

    return _buildCardWrapper(
      title: 'Working Hours',
      titleIcon: Icons.access_time_rounded,
      titleIconColor: const Color(0xFF16A34A),
      child: Column(
        children: days.map((day) {
          final key = day.toLowerCase();
          final data =
              _workingHours[key] ??
              {'closed': false, 'open': '09:00', 'close': '18:00'};
          final bool isClosed = data['closed'] == true;
          final label = shortDays[key] ?? day;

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
                    label,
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
                      data['closed'] = !isClosed;
                    });
                  },
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: Checkbox(
                            value: isClosed,
                            activeColor: _primaryColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            side: const BorderSide(
                              color: Color(0xFF9CA3AF),
                              width: 1.5,
                            ),
                            onChanged: (val) {
                              setState(() {
                                data['closed'] = val ?? false;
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

                if (!isClosed) ...[
                  _buildBusinessInfoTimeColumn(
                    label: 'Open',
                    timeStr: (data['open'] ?? '').toString(),
                    onTimeSelected: (newTime) {
                      setState(() {
                        data['open'] = newTime;
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildBusinessInfoTimeColumn(
                    label: 'Close',
                    timeStr: (data['close'] ?? '').toString(),
                    onTimeSelected: (newTime) {
                      setState(() {
                        data['close'] = newTime;
                      });
                    },
                  ),
                ],
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBusinessInfoTimeColumn({
    required String label,
    required String timeStr,
    required Function(String) onTimeSelected,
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
          onTap: () async {
            int hour = 9;
            int minute = 0;
            if (timeStr.contains(':')) {
              final parts = timeStr.split(':');
              if (parts.length == 2) {
                hour = int.tryParse(parts[0]) ?? 9;
                minute = int.tryParse(parts[1]) ?? 0;
              }
            }

            final TimeOfDay? picked = await showTimePicker(
              context: context,
              initialTime: TimeOfDay(hour: hour, minute: minute),
            );
            if (picked != null) {
              final formatted =
                  '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
              onTimeSelected(formatted);
            }
          },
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

  // ── 8. SOCIAL MEDIA SECTION ─────────────────────────────────
  Widget _buildSocialMediaSection() {
    return _buildCardWrapper(
      title: 'Social Media',
      titleIcon: Icons.public,
      titleIconColor: _primaryColor,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _buildInput(
                  _facebookController,
                  'Facebook',
                  'Facebook URL',
                  keyboardType: TextInputType.url,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInput(
                  _instagramController,
                  'Instagram',
                  'Instagram URL',
                  keyboardType: TextInputType.url,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildInput(
                  _twitterController,
                  'Twitter',
                  'Twitter URL',
                  keyboardType: TextInputType.url,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildInput(
                  _linkedinController,
                  'LinkedIn',
                  'LinkedIn URL',
                  keyboardType: TextInputType.url,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── HELPER WIDGETS ──────────────────────────────────────────
  Widget _buildCardWrapper({
    required String title,
    required IconData titleIcon,
    required Color titleIconColor,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.shade100,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(titleIcon, size: 18, color: titleIconColor),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }

  Widget _buildInput(
    TextEditingController controller,
    String labelText,
    String hintText, {
    IconData? suffixIcon,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          labelText,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF374151),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 13),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
            suffixIcon: suffixIcon != null
                ? Icon(suffixIcon, size: 18, color: Colors.grey)
                : null,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: _primaryColor, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  // ── FOOTER BUTTONS ─────────────────────────────────────────
  Widget _buildButtons(BusinessController controller) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                side: BorderSide(color: Colors.grey.shade300),
                foregroundColor: const Color(0xFF6B7280),
              ),
              child: Text(
                widget.isPink ? 'Close' : 'Cancel',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: controller.isSaving
                  ? null
                  : () => _saveBusinessInfo(controller),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
                disabledBackgroundColor: Colors.grey.shade400,
              ),
              child: controller.isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check, size: 18),
                        SizedBox(width: 6),
                        Text(
                          'Save Changes',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _uploadBusinessMedia(
    String endpointPath,
    File file,
    String fieldName,
  ) async {
    try {
      final token = await TokenStorage.getToken();
      final uri = Uri.parse('${ApiConstants.baseUrl}$endpointPath');
      final request = http.MultipartRequest('POST', uri);
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }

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
      final res = await http.Response.fromStream(streamed);
      debugPrint(
        '[POST $endpointPath] STATUS: ${res.statusCode} BODY: ${res.body}',
      );
      return res.statusCode >= 200 && res.statusCode < 300;
    } catch (e) {
      debugPrint('Error uploading $endpointPath: $e');
      return false;
    }
  }

  Future<void> _saveBusinessInfo(BusinessController controller) async {
    if (_formKey.currentState!.validate()) {
      DayHours makeDayHours(String dayKey) {
        final d =
            _workingHours[dayKey] ??
            {'closed': false, 'open': '09:00', 'close': '18:00'};
        return DayHours(
          closed: d['closed'] == true,
          openTime: d['open'] ?? '09:00',
          closeTime: d['close'] ?? '18:00',
        );
      }

      final updatedBusiness = BusinessModel(
        id: controller.businessModel?.id,
        businessName: _businessNameController.text.trim(),
        businessContact: BusinessContact(
          phone: _phoneController.text.trim(),
          email: _emailController.text.trim(),
          website: _websiteController.text.trim(),
        ),
        address: Address(
          street: _streetController.text.trim(),
          city: _cityController.text.trim(),
          state: _stateController.text.trim(),
          zipCode: _zipCodeController.text.trim(),
          country: _countryController.text.trim(),
        ),
        businessHours: BusinessHours(
          monday: makeDayHours('monday'),
          tuesday: makeDayHours('tuesday'),
          wednesday: makeDayHours('wednesday'),
          thursday: makeDayHours('thursday'),
          friday: makeDayHours('friday'),
          saturday: makeDayHours('saturday'),
          sunday: makeDayHours('sunday'),
        ),
        socialMedia: SocialMedia(
          facebook: _facebookController.text.trim(),
          instagram: _instagramController.text.trim(),
          twitter: _twitterController.text.trim(),
          linkedin: _linkedinController.text.trim(),
        ),
        owner: controller.businessModel?.owner,
        isActive: controller.businessModel?.isActive,
        createdAt: controller.businessModel?.createdAt,
        updatedAt: DateTime.now().toIso8601String(),
      );

      final success = await controller.updateBusinessProfile(updatedBusiness);

      if (_bannerFile != null) {
        final okBanner = await _uploadBusinessMedia(
          '/api/auth/business/upload-banner',
          _bannerFile!,
          'bannerImage',
        );
        if (!okBanner && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to upload banner image')),
          );
        }
      }

      if (_businessPhotoFile != null) {
        final okLogo = await _uploadBusinessMedia(
          '/api/auth/business/upload-image',
          _businessPhotoFile!,
          'businessImage',
        );
        if (!okLogo && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to upload business photo')),
          );
        }
      }

      if (_bannerFile != null || _businessPhotoFile != null) {
        await controller.getBusinessProfile();
      }

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Business settings updated successfully'),
            backgroundColor: const Color(0xFF16A34A),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
        Navigator.pop(context);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(controller.errorMessage ?? 'Failed to update'),
            backgroundColor: Colors.red.shade600,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }
}
