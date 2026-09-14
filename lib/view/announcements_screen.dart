import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../controller/announcement_controller.dart';
import '../model/announcement_model.dart';
import '../utils/api_constants.dart';
import 'announcement_detail_screen.dart';

class AnnouncementsScreen extends StatefulWidget {
  const AnnouncementsScreen({super.key});

  @override
  State<AnnouncementsScreen> createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  late PageController _pageController;
  Timer? _autoSlideTimer;
  int _currentPageIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AnnouncementController>().fetchAnnouncements();
      _startAutoSlideTimer();
    });
  }

  void _startAutoSlideTimer() {
    _autoSlideTimer?.cancel();
    _autoSlideTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (!mounted) return;
      final controller = context.read<AnnouncementController>();
      final count = controller.announcements.length;
      if (count > 1 && _pageController.hasClients) {
        final nextPage = (_currentPageIndex + 1) % count;
        _pageController.animateToPage(
          nextPage,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _autoSlideTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  void _openAnnouncementFormModal(BuildContext context, {Announcement? announcement}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AnnouncementFormModal(announcement: announcement),
    );
  }

  void _confirmDelete(BuildContext context, Announcement announcement) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Announcement', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        content: Text('Are you sure you want to delete "${announcement.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF64748B))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AnnouncementController>().deleteAnnouncement(announcement.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Delete', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AnnouncementController>();
    final announcements = controller.announcements;

    return Scaffold(
      backgroundColor: const Color(0xFF9333EA), // Purple page background
      appBar: AppBar(
        backgroundColor: const Color(0xFF9333EA),
        elevation: 0,
        centerTitle: false,
        titleSpacing: 4,
        title: const Text(
          'Announcements',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              onPressed: () => _openAnnouncementFormModal(context),
              icon: const Icon(Icons.add, size: 14, color: Color(0xFF9333EA)),
              label: const Text(
                'New',
                style: TextStyle(color: Color(0xFF9333EA), fontWeight: FontWeight.bold, fontSize: 11),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                elevation: 2,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: const Size(0, 28),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => controller.fetchAnnouncements(),
          color: const Color(0xFF9333EA),
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(left: 4, bottom: 12),
                  child: Text(
                    'Preview',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white70),
                  ),
                ),

                if (controller.isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 80),
                    child: Center(child: CircularProgressIndicator(color: Colors.white)),
                  )
                else if (controller.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        controller.errorMessage!,
                        style: const TextStyle(color: Colors.white, fontSize: 14),
                      ),
                    ),
                  )
                else if (announcements.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(40),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Icon(Icons.campaign_outlined, size: 48, color: Colors.grey.shade400),
                        const SizedBox(height: 12),
                        const Text(
                          'No Announcements Found',
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Tap + New Announcement above to create one.',
                          style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                else ...[
                  // 2-Second Auto Sliding Carousel Preview
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isMobile = constraints.maxWidth < 650;
                      final carouselHeight = isMobile ? 390.0 : 250.0;

                      return SizedBox(
                        height: carouselHeight,
                        child: PageView.builder(
                          controller: _pageController,
                          itemCount: announcements.length,
                          onPageChanged: (index) {
                            setState(() {
                              _currentPageIndex = index;
                            });
                          },
                          itemBuilder: (context, index) {
                            final item = announcements[index];
                            return _buildAnnouncementCard(
                              context,
                              item,
                              controller,
                              totalCount: announcements.length,
                              currentIndex: index,
                            );
                          },
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 24),
                  const Padding(
                    padding: EdgeInsets.only(left: 4, bottom: 12),
                    child: Text(
                      'All Announcements',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white70),
                    ),
                  ),

                  // Full List for Easy Management
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: announcements.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final item = announcements[index];
                      return _buildAnnouncementCard(
                        context,
                        item,
                        controller,
                        totalCount: 0, // hide carousel dots in list view
                        currentIndex: index,
                      );
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAnnouncementCard(
    BuildContext context,
    Announcement announcement,
    AnnouncementController controller, {
    int totalCount = 0,
    int currentIndex = 0,
  }) {
    final imgUrl = ApiConstants.imageUrl(announcement.image);

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AnnouncementDetailScreen(announcement: announcement),
          ),
        );
      },
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 650;

          final leftContent = Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Category Chip
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF3E8FF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'ANNOUNCEMENT',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF9333EA),
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Title
                Text(
                  announcement.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 6),

                // Description
                if (announcement.description.isNotEmpty)
                  Text(
                    announcement.description,
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF64748B),
                      height: 1.4,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),

                if (announcement.date.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined, size: 14, color: Color(0xFF64748B)),
                      const SizedBox(width: 6),
                      Text(
                        announcement.date,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ],

                const SizedBox(height: 16),

                // Action Button & Management Badges Row (Strictly Single Line)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      // Action Pill Button (if specified)
                      if (announcement.actionButton.text.isNotEmpty) ...[
                        ElevatedButton(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => AnnouncementDetailScreen(announcement: announcement),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF9333EA),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            elevation: 0,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                announcement.actionButton.text,
                                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.arrow_forward, size: 12, color: Colors.white),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],

                      // Management buttons ONLY in list view (totalCount == 0)
                      if (totalCount == 0) ...[
                        // Active / Inactive Badge
                        InkWell(
                          onTap: () => controller.toggleActiveStatus(announcement),
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: announcement.isActive ? const Color(0xFF22C55E) : const Color(0xFF94A3B8),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              announcement.isActive ? 'Active' : 'Inactive',
                              style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),

                        // Edit Button
                        ElevatedButton(
                          onPressed: () => _openAnnouncementFormModal(context, announcement: announcement),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF3B82F6),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            minimumSize: const Size(0, 28),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          ),
                          child: const Text('Edit', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 8),

                        // Delete Button
                        ElevatedButton(
                          onPressed: () => _confirmDelete(context, announcement),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEF4444),
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            minimumSize: const Size(0, 28),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                          ),
                          child: const Text('Delete', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ],
                  ),
                ),

                // Pagination Indicator Dots (Matching Screenshot)
                if (totalCount > 1) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: List.generate(totalCount, (i) {
                      final isActive = i == currentIndex;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.only(right: 4),
                        width: isActive ? 16 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: isActive ? const Color(0xFF9333EA) : const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      );
                    }),
                  ),
                ],
              ],
            ),
          );

          final imageWidget = Container(
            height: isNarrow ? (totalCount > 0 ? 110 : 180) : 200,
            width: isNarrow ? double.infinity : 240,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: isNarrow
                  ? const BorderRadius.vertical(bottom: Radius.circular(16))
                  : const BorderRadius.horizontal(right: Radius.circular(16)),
            ),
            child: ClipRRect(
              borderRadius: isNarrow
                  ? const BorderRadius.vertical(bottom: Radius.circular(16))
                  : const BorderRadius.horizontal(right: Radius.circular(16)),
              child: imgUrl.isNotEmpty
                  ? (imgUrl.startsWith('http')
                      ? Image.network(
                          imgUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            ApiConstants.markImageFailed(imgUrl);
                            return _buildImagePlaceholder(announcement.title);
                          },
                        )
                      : (File(imgUrl).existsSync()
                          ? Image.file(
                              File(imgUrl),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) {
                                ApiConstants.markImageFailed(imgUrl);
                                return _buildImagePlaceholder(announcement.title);
                              },
                            )
                          : _buildImagePlaceholder(announcement.title)))
                  : _buildImagePlaceholder(announcement.title),
            ),
          );

          if (isNarrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                leftContent,
                imageWidget,
              ],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: leftContent),
              imageWidget,
            ],
          );
        },
      ),
    ),
  );
}

  Widget _buildImagePlaceholder(String title) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFF3E8FF), Color(0xFFE9D5FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.campaign, size: 24, color: Color(0xFF9333EA)),
            ),
            const SizedBox(height: 8),
            Text(
              title.isNotEmpty ? title : 'Announcement',
              style: const TextStyle(fontSize: 12, color: Color(0xFF7E22CE), fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _AnnouncementFormModal extends StatefulWidget {
  final Announcement? announcement;

  const _AnnouncementFormModal({this.announcement});

  @override
  State<_AnnouncementFormModal> createState() => _AnnouncementFormModalState();
}

class _AnnouncementFormModalState extends State<_AnnouncementFormModal> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _titleController;
  late TextEditingController _descriptionController;
  late TextEditingController _dateController;
  late TextEditingController _timeController;
  late TextEditingController _buttonTextController;
  late TextEditingController _buttonLinkController;

  String _selectedPriority = 'high';
  bool _isActive = true;
  bool _isMoreDetailsExpanded = false;
  String? _selectedImagePath;

  @override
  void initState() {
    super.initState();
    final a = widget.announcement;

    _titleController = TextEditingController(text: a?.title ?? '');
    _descriptionController = TextEditingController(text: a?.description ?? '');
    _dateController = TextEditingController(text: a?.date ?? '');
    _timeController = TextEditingController(text: a?.time ?? '');
    _buttonTextController = TextEditingController(text: a?.actionButton.text ?? '');
    _buttonLinkController = TextEditingController(text: a?.actionButton.link ?? '');

    final rawPriority = a?.priority.toLowerCase() ?? 'high';
    _selectedPriority = ['low', 'medium', 'high'].contains(rawPriority) ? rawPriority : 'high';

    _isActive = a?.isActive ?? true;
    _selectedImagePath = a?.image;

    // Expand details automatically if editing and optional fields have content
    if (a != null &&
        (a.description.isNotEmpty ||
            a.date.isNotEmpty ||
            a.time.isNotEmpty ||
            a.actionButton.text.isNotEmpty)) {
      _isMoreDetailsExpanded = true;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _dateController.dispose();
    _timeController.dispose();
    _buttonTextController.dispose();
    _buttonLinkController.dispose();
    super.dispose();
  }

  bool _isPickingImage = false;

  Future<void> _pickImage() async {
    if (_isPickingImage) return;
    _isPickingImage = true;
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (pickedFile != null && mounted) {
        setState(() {
          _selectedImagePath = pickedFile.path;
        });
      }
    } catch (e) {
      debugPrint('Error picking image: $e');
    } finally {
      _isPickingImage = false;
    }
  }

  Future<void> _submitForm() async {
    final isEditing = widget.announcement != null;
    final titleText = _titleController.text.trim();

    if (titleText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter announcement title'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (!isEditing && (_selectedImagePath == null || _selectedImagePath!.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an image for the announcement'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final controller = context.read<AnnouncementController>();
    final finalImagePath = _selectedImagePath ?? '';

    if (isEditing) {
      await controller.updateAnnouncement(
        id: widget.announcement!.id,
        title: titleText,
        description: _descriptionController.text.trim(),
        imagePath: finalImagePath,
        priority: _selectedPriority,
        isActive: _isActive,
        date: _dateController.text.trim(),
        time: _timeController.text.trim(),
        buttonText: _buttonTextController.text.trim(),
        buttonLink: _buttonLinkController.text.trim(),
      );
    } else {
      await controller.createAnnouncement(
        title: titleText,
        description: _descriptionController.text.trim(),
        imagePath: finalImagePath,
        priority: _selectedPriority,
        isActive: _isActive,
        date: _dateController.text.trim(),
        time: _timeController.text.trim(),
        buttonText: _buttonTextController.text.trim(),
        buttonLink: _buttonLinkController.text.trim(),
      );
    }

    if (mounted) {
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.announcement != null;
    final controller = context.watch<AnnouncementController>();

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Column(
          children: [
            // Grab Handle
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFCBD5E1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEditing ? 'Edit Announcement' : 'New Announcement',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1, color: Color(0xFFE2E8F0)),

            // Form Fields Body
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Title
                      const Text(
                        'Title *',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                      ),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _titleController,
                        style: const TextStyle(fontSize: 14, color: Color(0xFF0F172A)),
                        decoration: _buildInputDecoration('Enter announcement title'),
                        validator: (v) => (v == null || v.trim().isEmpty) ? 'Title is required' : null,
                      ),
                      const SizedBox(height: 16),

                      // Image Upload Area
                      Row(
                        children: [
                          const Text(
                            'Image',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                          ),
                          if (!isEditing)
                            const Text(' *', style: TextStyle(color: Colors.redAccent, fontSize: 13, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: _pickImage,
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF5FF),
                            border: Border.all(color: const Color(0xFFE9D5FF), style: BorderStyle.solid),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: _selectedImagePath != null && _selectedImagePath!.isNotEmpty
                              ? Column(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: _buildFormImagePreview(_selectedImagePath!),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Click to change image',
                                      style: TextStyle(color: Color(0xFF9333EA), fontSize: 12, fontWeight: FontWeight.bold),
                                    ),
                                  ],
                                )
                              : Column(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFF3E8FF),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.image_outlined, color: Color(0xFF9333EA), size: 28),
                                    ),
                                    const SizedBox(height: 8),
                                    const Text(
                                      'Click to upload image',
                                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF9333EA)),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'JPEG, PNG, GIF (max 5MB)\nImage will be displayed in 4:3 ratio',
                                      style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Add More Details Collapsible Accordion Header
                      InkWell(
                        onTap: () {
                          setState(() {
                            _isMoreDetailsExpanded = !_isMoreDetailsExpanded;
                          });
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                '+ Add More Details',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
                              ),
                              Icon(
                                _isMoreDetailsExpanded ? Icons.arrow_upward : Icons.arrow_downward,
                                size: 18,
                                color: const Color(0xFF64748B),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Expandable Details Section
                      if (_isMoreDetailsExpanded) ...[
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Description
                              const Text('Description (Optional)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _descriptionController,
                                maxLines: 3,
                                style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
                                decoration: _buildInputDecoration('Enter additional details...'),
                              ),
                              const SizedBox(height: 14),

                              // Date & Time Row
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('Date (Optional)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                                        const SizedBox(height: 6),
                                        TextFormField(
                                          controller: _dateController,
                                          style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
                                          decoration: _buildInputDecoration('15 June, 2025'),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text('Time (Optional)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                                        const SizedBox(height: 6),
                                        TextFormField(
                                          controller: _timeController,
                                          style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
                                          decoration: _buildInputDecoration('11:00 AM - 01:00 PM'),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),

                              // Action Button Optional
                              const Text('Action Button (Optional)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _buttonTextController,
                                style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
                                decoration: _buildInputDecoration('Button text (e.g., Learn More)'),
                              ),
                              const SizedBox(height: 8),
                              TextFormField(
                                controller: _buttonLinkController,
                                style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
                                decoration: _buildInputDecoration('Link URL (optional)'),
                              ),
                              const SizedBox(height: 14),

                              // Priority Dropdown (low, medium, high)
                              const Text('Priority', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF475569))),
                              const SizedBox(height: 6),
                              DropdownButtonFormField<String>(
                                value: _selectedPriority,
                                decoration: _buildInputDecoration('Select priority'),
                                style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
                                items: const [
                                  DropdownMenuItem(value: 'high', child: Text('high')),
                                  DropdownMenuItem(value: 'medium', child: Text('medium')),
                                  DropdownMenuItem(value: 'low', child: Text('low')),
                                ],
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() => _selectedPriority = val);
                                  }
                                },
                              ),
                              const SizedBox(height: 14),

                              // Active Checkbox
                              Row(
                                children: [
                                  Checkbox(
                                    value: _isActive,
                                    activeColor: const Color(0xFF9333EA),
                                    onChanged: (val) {
                                      if (val != null) setState(() => _isActive = val);
                                    },
                                  ),
                                  const Text('Active', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            // Form Submit / Cancel Buttons
            Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: controller.isSubmitting ? null : _submitForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9333EA),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                      child: controller.isSubmitting
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : Text(isEditing ? 'Update' : 'Create', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        backgroundColor: const Color(0xFFF8FAFC),
                      ),
                      child: const Text('Cancel', style: TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.w600, fontSize: 14)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFormImagePreview(String path) {
    final fullUrl = ApiConstants.imageUrl(path);
    if (fullUrl.startsWith('http')) {
      return Image.network(
        fullUrl,
        height: 120,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          height: 120,
          color: const Color(0xFFF1F5F9),
          child: const Center(
            child: Icon(Icons.broken_image_outlined, color: Color(0xFF94A3B8), size: 36),
          ),
        ),
      );
    }

    final file = File(path);
    if (file.existsSync()) {
      return Image.file(
        file,
        height: 120,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => Container(
          height: 120,
          color: const Color(0xFFF1F5F9),
          child: const Center(
            child: Icon(Icons.broken_image_outlined, color: Color(0xFF94A3B8), size: 36),
          ),
        ),
      );
    }

    return Container(
      height: 120,
      color: const Color(0xFFF1F5F9),
      child: const Center(
        child: Icon(Icons.image_outlined, color: Color(0xFF94A3B8), size: 36),
      ),
    );
  }

  InputDecoration _buildInputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF9333EA), width: 1.5),
      ),
    );
  }
}
