import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:salon_app/model/portfolio_model.dart';

import 'package:provider/provider.dart';
import 'package:salon_app/controller/auth_controller.dart';
import 'package:salon_app/controller/business_controller.dart';
import 'package:salon_app/services/portfolio_service.dart';
import 'package:salon_app/utils/permission_guard.dart';
import 'package:salon_app/widgets/permission_dialogs.dart';
import 'package:salon_app/view/add_portfolieo_item.dart';
import 'package:salon_app/view/portfolieo_screeen.dart';
import 'package:salon_app/view/reel_player_modal.dart';

class PortfolioScreen extends StatefulWidget {
  const PortfolioScreen({super.key});

  @override
  State<PortfolioScreen> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioScreen> {
  int _selectedNavIndex = 0;
  String _selectedSectionTab = 'Before / After';
  String _selectedCategory = 'All';

  final List<String> _categories = const [
    'All',
    'Bridal',
    'Engagement',
    'Reception',
    'Party',
    'Haircut',
    'Facial',
    'Other',
  ];

  List<PortfolioItem> _portfolioItems = [];

  @override
  void initState() {
    super.initState();
    _loadPortfolioItems();
  }

  Future<void> _loadPortfolioItems() async {
    try {
      final items = await PortfolioService.getPortfolioItems();
      if (mounted) {
        setState(() {
          _portfolioItems = items;
        });
      }
    } catch (e) {
      debugPrint("PORTFOLIO SCREEN FETCH ERR: $e");
    }
  }

  Future<void> _deleteItem(PortfolioItem item) async {
    final user = context.read<AuthController>().user;
    if (user != null) {
      final allowed = checkPermission(
        context: context,
        user: user,
        permission: AppPermissions.canDeletePortfolio,
        deniedMessage: 'You do not have permission to delete portfolio items',
        disabledMessage: 'Deleting portfolio items has been disabled',
      );
      if (!allowed) return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Portfolio Item'),
        content: Text('Are you sure you want to delete "${item.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      try {
        await PortfolioService.deletePortfolioItem(item.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Portfolio item deleted successfully')),
          );
          _loadPortfolioItems();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to delete item: $e')),
          );
        }
      }
    }
  }

  String get _headerSubtitle {
    final count = _filteredItems.length;
    if (_selectedSectionTab == 'Bride Gallery') {
      return '$count ${count == 1 ? "photo" : "photos"}';
    } else if (_selectedSectionTab == 'Reels') {
      return '$count ${count == 1 ? "reel" : "reels"}';
    } else {
      return '$count ${count == 1 ? "item" : "items"}';
    }
  }

  List<PortfolioItem> get _filteredItems {
    List<PortfolioItem> list = _portfolioItems.where((x) {
      if (_selectedSectionTab == 'Reels') {
        return x.type == 'reel';
      } else if (_selectedSectionTab == 'Bride Gallery') {
        return x.type == 'single';
      } else {
        return x.type == 'before-after';
      }
    }).toList();

    if (_selectedCategory == 'All') return list;
    return list
        .where(
          (item) =>
              item.category.toLowerCase() == _selectedCategory.toLowerCase(),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: const Color(0xFFA467DC),
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: const Color(0xFF9333EA),
          backgroundColor: Colors.white,
          onRefresh: _loadPortfolioItems,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 100),
            child: Column(
              children: [
                _buildHeaderCard(),
                const SizedBox(height: 12),
                if (_filteredItems.isEmpty)
                  _buildEmptyState()
                else
                  _buildPortfolioGrid(),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  // ---------------- HEADER (gradient card) ----------------
  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF752FED), Color(0xFF9125BF)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _circleIconButton(
                icon: Icons.chevron_left,
                onTap: () => Navigator.maybePop(context),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Portfolio',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily:
                            'PlayfairDisplay', // pubspec me font add karo
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      _headerSubtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.8),
                      ),
                    ),
                  ],
                ),
              ),
              _circleIconButton(
                icon: Icons.share_outlined,
                onTap: () {
                  final user = context.read<AuthController>().user;
                  final business =
                      context.read<BusinessController>().businessModel;
                  final String bId = (user?.effectiveBusinessId != null &&
                          user!.effectiveBusinessId.isNotEmpty)
                      ? user.effectiveBusinessId
                      : ((business?.id != null && business!.id!.isNotEmpty)
                          ? business.id!
                          : '');
                  if (bId.isNotEmpty) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PortfolioQRScreen(businessId: bId),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Unable to load business details.'),
                      ),
                    );
                  }
                },
              ),
              const SizedBox(width: 6),
              _addButton(),
            ],
          ),
          const SizedBox(height: 10),
          _buildSectionTabs(),
          const SizedBox(height: 10),
          _buildCategoryChips(),
        ],
      ),
    );
  }

  // ---------------- SECTION TABS (Before / After | Bride Gallery | Reels) ----------------
  Widget _buildSectionTabs() {
    final tabs = ['Before / After', 'Bride Gallery', 'Reels'];
    return Row(
      children: List.generate(tabs.length, (index) {
        final tabName = tabs[index];
        final isSelected = _selectedSectionTab == tabName;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: index < tabs.length - 1 ? 6 : 0),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedSectionTab = tabName;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isSelected
                      ? Colors.white
                      : Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  tabName,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isSelected ? const Color(0xFF9333EA) : Colors.white,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _circleIconButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white.withOpacity(0.1),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: SizedBox(
          width: 32,
          height: 32,
          child: Icon(icon, size: 18, color: Colors.white),
        ),
      ),
    );
  }

  void _openAddDialog() {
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

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withOpacity(0.35),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (ctx, anim1, anim2) {
        return BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: AddPortfolioDialog(sectionTab: _selectedSectionTab),
        );
      },
      transitionBuilder: (ctx, anim1, anim2, child) {
        return FadeTransition(
          opacity: anim1,
          child: ScaleTransition(
            scale: CurvedAnimation(parent: anim1, curve: Curves.easeOutBack),
            child: child,
          ),
        );
      },
    ).then((updated) {
      if (updated == true && mounted) {
        _loadPortfolioItems();
      }
    });
  }

  Widget _addButton() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: _openAddDialog,
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add, size: 16, color: Color(0xFF9333EA)),
              SizedBox(width: 4),
              Text(
                'Add',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                  color: Color(0xFF9333EA),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- CATEGORY CHIPS ----------------
  Widget _buildCategoryChips() {
    return SizedBox(
      height: 30,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: _categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 6),
        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = category == _selectedCategory;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = category),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white
                    : Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.center,
              child: Text(
                category,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? const Color(0xFF9333EA) : Colors.white,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ---------------- EMPTY STATE ----------------
  Widget _buildEmptyState() {
    IconData icon = Icons.image_outlined;
    Color primaryColor = const Color(0xFFA855F7);
    Color bgColor = const Color(0xFFF3E8FF);
    String title = 'No portfolio items';
    String subtitle = 'Start building your portfolio';
    String btnText = 'Add First Item';

    if (_selectedSectionTab == 'Bride Gallery') {
      icon = Icons.image_outlined;
      primaryColor = const Color(0xFFEC4899);
      bgColor = const Color(0xFFFCE7F3);
      title = 'No bride photos';
      subtitle = 'Upload beautiful bride shots';
      btnText = 'Add First Photo';
    } else if (_selectedSectionTab == 'Reels') {
      icon = Icons.videocam_outlined;
      primaryColor = const Color(0xFFA855F7);
      bgColor = const Color(0xFFF3E8FF);
      title = 'No reels yet';
      subtitle = 'Upload short video reels';
      btnText = 'Add First Reel';
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Icon(icon, size: 32, color: primaryColor),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 14, color: Color(0xFF6B7280)),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _openAddDialog,
            style: ElevatedButton.styleFrom(
              backgroundColor: primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              btnText,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  void _editItem(PortfolioItem item) {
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

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dismiss',
      barrierColor: Colors.black.withOpacity(0.35),
      transitionDuration: const Duration(milliseconds: 220),
      pageBuilder: (ctx, anim1, anim2) {
        return BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: AddPortfolioDialog(
            sectionTab: _selectedSectionTab,
            itemToEdit: item,
          ),
        );
      },
      transitionBuilder: (ctx, anim1, anim2, child) {
        return FadeTransition(
          opacity: anim1,
          child: ScaleTransition(
            scale: CurvedAnimation(parent: anim1, curve: Curves.easeOutBack),
            child: child,
          ),
        );
      },
    ).then((updated) {
      if (updated == true && mounted) {
        _loadPortfolioItems();
      }
    });
  }

  // ---------------- GRID (Web Matching Design) ----------------
  Widget _buildPortfolioGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.85,
      ),
      itemCount: _filteredItems.length,
      itemBuilder: (context, index) {
        final item = _filteredItems[index];
        return _buildPortfolioCard(item);
      },
    );
  }

  Widget _buildPortfolioCard(PortfolioItem item) {
    final isBeforeAfter = item.type == 'before-after';
    final isReel = item.type == 'reel';
    final mediaUrl = item.displayMediaUrl;
    final beforeUrl = item.displayBeforeUrl;
    final afterUrl = item.displayAfterUrl;

    final categoryText = item.category.isNotEmpty
        ? item.category[0].toUpperCase() + item.category.substring(1)
        : 'General';

    return GestureDetector(
      onTap: () {
        if (isReel) {
          showDialog(
            context: context,
            builder: (_) => ReelPlayerModal(
              videoUrl: mediaUrl,
              title: item.title,
              category: item.category,
            ),
          );
        } else if (mediaUrl.isNotEmpty) {
          showDialog(
            context: context,
            builder: (_) => Dialog(
              backgroundColor: Colors.transparent,
              insetPadding: const EdgeInsets.all(16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.network(
                  mediaUrl,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(20),
                    child: const Text('Image unavailable'),
                  ),
                ),
              ),
            ),
          );
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white.withOpacity(0.6), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Column(
            children: [
              // Top Media Section
              Expanded(
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: isBeforeAfter
                          ? _buildBeforeAfterMedia(beforeUrl, afterUrl)
                          : _buildSingleMedia(mediaUrl, isReel),
                    ),
                    // Action Buttons (Edit & Delete) on bottom right of media
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _actionCircleButton(
                            icon: Icons.edit_outlined,
                            color: const Color(0xFF3B82F6),
                            onTap: () => _editItem(item),
                          ),
                          const SizedBox(width: 6),
                          _actionCircleButton(
                            icon: Icons.delete_outline,
                            color: const Color(0xFFEF4444),
                            onTap: () => _deleteItem(item),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom Purple Info Bar (Web Style)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: const BoxDecoration(
                  color: Color(0xFFA855F7),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            item.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          if (item.description.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            Text(
                              item.description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                color: Colors.white.withOpacity(0.8),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        categoryText,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBeforeAfterMedia(String beforeUrl, String afterUrl) {
    return Row(
      children: [
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: _buildNetworkImageOrFallback(beforeUrl, 'Before'),
              ),
              Positioned(
                top: 6,
                left: 6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF38BDF8).withOpacity(0.9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Before',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        Container(width: 1, color: Colors.grey.shade300),
        Expanded(
          child: Stack(
            children: [
              Positioned.fill(
                child: _buildNetworkImageOrFallback(afterUrl, 'After'),
              ),
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4ADE80).withOpacity(0.9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'After',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSingleMedia(String mediaUrl, bool isReel) {
    return Stack(
      children: [
        Positioned.fill(
          child: _buildNetworkImageOrFallback(mediaUrl, isReel ? 'Reel' : 'Photo'),
        ),
        if (isReel)
          Center(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white70),
              ),
              child: const Icon(
                Icons.play_arrow_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildNetworkImageOrFallback(String url, String label) {
    if (url.isEmpty) {
      return Container(
        color: const Color(0xFFF9FAFB),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.image_outlined, size: 26, color: Colors.purple.shade300),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(fontSize: 10, color: Colors.purple.shade300),
              ),
            ],
          ),
        ),
      );
    }
    return Image.network(
      url,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: const Color(0xFFF9FAFB),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.broken_image_outlined,
                    size: 26, color: Colors.purple.shade300),
                const SizedBox(height: 2),
                Text(
                  label,
                  style: TextStyle(fontSize: 10, color: Colors.purple.shade300),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _actionCircleButton({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(icon, size: 16, color: Colors.white),
      ),
    );
  }

  // ---------------- BOTTOM NAV ----------------
  Widget _buildBottomNav() {
    final items = [
      {'icon': Icons.home, 'label': 'Home'},
      {'icon': Icons.calendar_today_outlined, 'label': 'Calendar'},
      {'icon': Icons.people_outline, 'label': 'Clients'},
      {'icon': Icons.lightbulb_outline, 'label': 'AI Mentor'},
      {'icon': Icons.shopping_bag_outlined, 'label': 'Shop'},
      {'icon': Icons.settings_outlined, 'label': 'Settings'},
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Colors.grey.shade200)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final isSelected = index == _selectedNavIndex;
              final color = isSelected ? const Color(0xFF9333EA) : Colors.grey;
              return GestureDetector(
                onTap: () => setState(() => _selectedNavIndex = index),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      items[index]['icon'] as IconData,
                      size: 24,
                      color: color,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      items[index]['label'] as String,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: color,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
