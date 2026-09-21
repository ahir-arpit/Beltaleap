import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:salon_app/controller/auth_controller.dart';
import 'package:salon_app/model/portfolio_model.dart';
import 'package:salon_app/services/portfolio_service.dart';
import 'package:salon_app/utils/permission_guard.dart';
import 'package:salon_app/widgets/permission_dialogs.dart';

class AddPortfolioDialog extends StatefulWidget {
  final String sectionTab;
  final PortfolioItem? itemToEdit;

  const AddPortfolioDialog({
    super.key,
    this.sectionTab = 'Before / After',
    this.itemToEdit,
  });

  @override
  State<AddPortfolioDialog> createState() => _AddPortfolioDialogState();
}

class _AddPortfolioDialogState extends State<AddPortfolioDialog> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  late String _selectedCategory;

  File? _singleImage;
  File? _beforeImage;
  File? _afterImage;
  bool _isSubmitting = false;

  final List<Map<String, String>> _categories = const [
    {'value': 'bridal', 'label': 'Bridal'},
    {'value': 'engagement', 'label': 'Engagement'},
    {'value': 'reception', 'label': 'Reception'},
    {'value': 'party', 'label': 'Party'},
    {'value': 'haircut', 'label': 'Haircut'},
    {'value': 'facial', 'label': 'Facial'},
    {'value': 'other', 'label': 'Other'},
  ];

  @override
  void initState() {
    super.initState();
    _selectedCategory = 'bridal';
    if (widget.itemToEdit != null) {
      _titleController.text = widget.itemToEdit!.title;
      _descriptionController.text = widget.itemToEdit!.description;
      final cat = widget.itemToEdit!.category.toLowerCase();
      if (_categories.any((c) => c['value'] == cat)) {
        _selectedCategory = cat;
      }
    }
  }

  bool get _isBrideGallery => widget.sectionTab == 'Bride Gallery';
  bool get _isReels => widget.sectionTab == 'Reels';

  bool get _isValid {
    if (_titleController.text.trim().isEmpty) return false;
    if (widget.itemToEdit != null) return true;
    if (_isBrideGallery || _isReels) {
      return _singleImage != null;
    }
    return _beforeImage != null && _afterImage != null;
  }

  Future<void> _pickSingleImage() async {
    final picker = ImagePicker();
    final XFile? picked = _isReels
        ? await picker.pickVideo(source: ImageSource.gallery)
        : await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked == null || !mounted) return;
    setState(() {
      _singleImage = File(picked.path);
    });
  }

  Future<void> _pickImage(bool isBefore) async {
    final picker = ImagePicker();
    final picked =
        await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (picked == null || !mounted) return;
    setState(() {
      if (isBefore) {
        _beforeImage = File(picked.path);
      } else {
        _afterImage = File(picked.path);
      }
    });
  }

  Future<void> _submit() async {
    if (!_isValid || _isSubmitting) return;

    final user = context.read<AuthController>().user;
    if (user == null) return;
    final allowed = checkPermission(
      context: context,
      user: user,
      permission: AppPermissions.canEditPortfolio,
      deniedMessage: 'You do not have permission to edit portfolio',
      disabledMessage: 'Portfolio management has been disabled',
    );
    if (!allowed) return;

    setState(() {
      _isSubmitting = true;
    });

    final catObj = _categories.firstWhere(
      (c) => c['value'] == _selectedCategory,
      orElse: () => _categories.first,
    );
    final categoryValue = catObj['value'] ?? 'bridal';
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();

    try {
      if (widget.itemToEdit != null) {
        await PortfolioService.updatePortfolioItem(
          id: widget.itemToEdit!.id,
          title: title,
          category: categoryValue,
          description: description,
          beforeImage: _beforeImage,
          afterImage: _afterImage,
          singleImage: _singleImage,
        );
      } else if (_isReels && _singleImage != null) {
        await PortfolioService.createReel(
          title: title,
          category: categoryValue,
          description: description,
          video: _singleImage!,
        );
      } else if (_isBrideGallery && _singleImage != null) {
        await PortfolioService.createGalleryItem(
          title: title,
          category: categoryValue,
          description: description,
          singleImage: _singleImage!,
        );
      } else if (_beforeImage != null && _afterImage != null) {
        await PortfolioService.createBeforeAfter(
          title: title,
          category: categoryValue,
          description: description,
          beforeImage: _beforeImage!,
          afterImage: _afterImage!,
        );
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.all(16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 440,
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_isBrideGallery)
                      _buildSingleImageSection(
                        title: 'Bride Photo *',
                        uploadHint: 'Click to upload bride photo',
                        subText:
                            'JPEG, PNG, GIF (max 5MB)\nImage will be displayed in 3:4 ratio',
                        themeColor: const Color(0xFFEC4899),
                        bgColor: const Color(0xFFFDF2F8),
                        borderColor: const Color(0xFFF472B6),
                      )
                    else if (_isReels)
                      _buildSingleImageSection(
                        title: 'Video Reel *',
                        uploadHint: 'Click to upload video reel',
                        subText: 'MP4, WebM, MOV (max 50MB)',
                        themeColor: const Color(0xFF9333EA),
                        bgColor: const Color(0xFFF5F3FF),
                        borderColor: const Color(0xFFDDD6FE),
                      )
                    else
                      _buildImagesSection(),
                    const SizedBox(height: 16),
                    _buildTitleField(),
                    const SizedBox(height: 16),
                    _buildCategoryDropdown(),
                    const SizedBox(height: 16),
                    _buildDescriptionField(),
                    const SizedBox(height: 20),
                    _buildSubmitButton(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    String headerTitle = 'Add Portfolio Item';
    if (_isBrideGallery) {
      headerTitle = 'Add Bride Photo';
    } else if (_isReels) {
      headerTitle = 'Add Reel';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF3F4F6))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            headerTitle,
            style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937)),
          ),
          Material(
            color: const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => Navigator.pop(context),
              child: const SizedBox(
                width: 32,
                height: 32,
                child: Icon(Icons.close, size: 18, color: Color(0xFF374151)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSingleImageSection({
    required String title,
    required String uploadHint,
    required String subText,
    required Color themeColor,
    required Color bgColor,
    required Color borderColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.image_outlined, size: 16, color: themeColor),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1F2937)),
            ),
          ],
        ),
        const SizedBox(height: 10),
        GestureDetector(
          onTap: _pickSingleImage,
          child: Container(
            height: 160,
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: borderColor,
                width: 1.5,
                style: BorderStyle.solid,
              ),
            ),
            alignment: Alignment.center,
            child: _singleImage != null
                ? (_isReels
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle_outline,
                              size: 40, color: themeColor),
                          const SizedBox(height: 8),
                          Text(
                            'Video Selected',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: themeColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              _singleImage!.path.split('/').last.split('\\').last,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF6B7280),
                              ),
                            ),
                          ),
                        ],
                      )
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.file(
                          _singleImage!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: double.infinity,
                        ),
                      ))
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _isReels ? Icons.videocam_outlined : Icons.image_outlined,
                        size: 38,
                        color: themeColor,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        uploadHint,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: themeColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subText,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF9CA3AF),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildImagesSection() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEFF6FF), Color(0xFFF0FDF4)],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.compare_arrows, size: 16, color: Color(0xFF2563EB)),
              SizedBox(width: 6),
              Text(
                'Before & After Images *',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1F2937)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _buildUploadBox(isBefore: true)),
              const SizedBox(width: 12),
              Expanded(child: _buildUploadBox(isBefore: false)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUploadBox({required bool isBefore}) {
    final image = isBefore ? _beforeImage : _afterImage;
    final accentColor =
        isBefore ? const Color(0xFF2563EB) : const Color(0xFF16A34A);
    final borderColor =
        isBefore ? const Color(0xFF93C5FD) : const Color(0xFF86EFAC);
    final iconColor =
        isBefore ? const Color(0xFF60A5FA) : const Color(0xFF4ADE80);
    final label = isBefore ? 'Before Image' : 'After Image';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
              fontSize: 11, fontWeight: FontWeight.w600, color: accentColor),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: () => _pickImage(isBefore),
          child: Container(
            height: 110,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: borderColor, width: 2),
              borderRadius: BorderRadius.circular(8),
            ),
            alignment: Alignment.center,
            child: image != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.file(
                      image,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.image_outlined, size: 32, color: iconColor),
                      const SizedBox(height: 4),
                      Text(
                        'Click to upload',
                        style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: accentColor),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildTitleField() {
    String titlePlaceholder = 'Enter title';
    if (_isBrideGallery) {
      titlePlaceholder = 'e.g. Bride Priya';
    } else if (_isReels) {
      titlePlaceholder = 'e.g. Bridal Makeup Reel';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Title *',
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF374151)),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _titleController,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            hintText: titlePlaceholder,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: _isBrideGallery
                    ? const Color(0xFFEC4899)
                    : const Color(0xFFA855F7),
                width: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Category *',
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF374151)),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: _selectedCategory,
          decoration: InputDecoration(
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: _isBrideGallery
                    ? const Color(0xFFEC4899)
                    : const Color(0xFFA855F7),
                width: 2,
              ),
            ),
          ),
          items: _categories
              .map((cat) => DropdownMenuItem<String>(
                    value: cat['value'],
                    child: Text(cat['label'] ?? ''),
                  ))
              .toList(),
          onChanged: (value) =>
              setState(() => _selectedCategory = value ?? _selectedCategory),
        ),
      ],
    );
  }

  Widget _buildDescriptionField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Description',
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF374151)),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _descriptionController,
          maxLines: 3,
          decoration: InputDecoration(
            hintText: 'Optional description',
            contentPadding: const EdgeInsets.all(12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: _isBrideGallery
                    ? const Color(0xFFEC4899)
                    : const Color(0xFFA855F7),
                width: 2,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    String buttonText = 'Upload';
    Color btnColor = const Color(0xFFA855F7);

    if (_isBrideGallery) {
      buttonText = 'Upload Photo';
      btnColor = const Color(0xFFD8B4FE);
    } else if (_isReels) {
      buttonText = 'Upload Reel';
      btnColor = const Color(0xFFB497FF);
    }

    return SizedBox(
      width: double.infinity,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: _isBrideGallery
              ? const LinearGradient(
                  colors: [Color(0xFFF472B6), Color(0xFFC084FC)],
                )
              : null,
        ),
        child: ElevatedButton(
          onPressed: (_isValid && !_isSubmitting) ? _submit : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: _isBrideGallery ? Colors.transparent : btnColor,
            disabledBackgroundColor: btnColor.withOpacity(0.4),
            shadowColor: Colors.transparent,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 0,
          ),
          child: _isSubmitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : Text(
                  buttonText,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 15),
                ),
        ),
      ),
    );
  }
}