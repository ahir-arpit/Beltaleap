import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:salon_app/controller/auth_controller.dart';
import 'package:salon_app/controller/shop_controller.dart';
import 'package:salon_app/controller/cart_controller.dart';
import 'package:salon_app/model/shop_model.dart';
import 'package:salon_app/services/order_service.dart';
import 'package:salon_app/services/shop_service.dart';
import 'package:salon_app/utils/api_constants.dart';
import 'package:salon_app/view/cart_screen.dart';
import 'package:salon_app/view/my_orders_screen.dart';
import 'package:intl/intl.dart';
import 'package:salon_app/utils/permission_guard.dart';
import 'package:salon_app/widgets/permission_view.dart';
import 'package:salon_app/widgets/permission_dialogs.dart';
import 'package:salon_app/widgets/bottom_navigation.dart';
import 'package:salon_app/view/home_view.dart';
import 'package:salon_app/view/calender_view.dart';
import 'package:salon_app/view/client_view.dart';
import 'package:salon_app/view/ai_menter_screen.dart';
import 'package:salon_app/view/setting_scrreen.dart';

class ShopScreen extends StatefulWidget {
  final bool hideBottomNav;
  const ShopScreen({this.hideBottomNav = false, super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  static const Color bgColor = Color(0xFFAA55DD);
  static const Color primaryPurple = Color(0xFF7B2FBE);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ShopController>().fetchItems();
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<ShopController>();
    final userRole = context.watch<AuthController>().user?.role.toLowerCase() ?? '';
    final isStaffOrAdmin = userRole == 'admin' ||
        userRole.contains('agent') ||
        userRole.contains('sales') ||
        userRole.contains('support');
    final shouldHideNav = widget.hideBottomNav || isStaffOrAdmin;

    return Scaffold(
      extendBody: true,
      backgroundColor: bgColor,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Top Header & Filters
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                children: [
                  _buildHeader(context, controller),
                  const SizedBox(height: 12),
                  _buildMainTabSegment(controller),
                  const SizedBox(height: 12),
                  _buildCategoryFilterBar(controller),
                ],
              ),
            ),

            // Content Area (Transparent container with full purple cards list)
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: _buildBody(controller),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: (shouldHideNav || controller.mainTabIndex != 0)
          ? null
          : BottomNav(
              selectedIndex: 4,
              onTap: (i) {
                if (i == 0) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const HomeView()),
                  );
                } else if (i == 1) {
                  final user = context.read<AuthController>().user;
                  if (user != null) {
                    final allowed = checkPermission(
                      context: context,
                      user: user,
                      permission: AppPermissions.canUseCalendarAI,
                      adminControl: AdminControls.calendarAI,
                      deniedMessage: 'You do not have permission to access AI Mentor',
                      disabledMessage: 'AI Mentor features have been disabled',
                    );
                    if (!allowed) return;
                  }
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CalendarView(initialSelectedIndex: 1),
                    ),
                  );
                } else if (i == 2) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ClientsView(initialSelectedIndex: 2),
                    ),
                  );
                } else if (i == 3) {
                  final user = context.read<AuthController>().user;
                  if (user != null) {
                    final allowed = checkPermission(
                      context: context,
                      user: user,
                      permission: AppPermissions.canUseAIMentor,
                      adminControl: AdminControls.aiMentor,
                      deniedMessage: 'You do not have permission to use AI Mentor',
                      disabledMessage: 'AI Mentor has been disabled',
                    );
                    if (!allowed) return;
                  }
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AiMentorScreen(initialSelectedIndex: 3),
                    ),
                  );
                } else if (i == 5) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  );
                }
              },
            ),
    );
  }

  Widget _buildHeader(BuildContext context, ShopController controller) {
    return SizedBox(
      height: 36,
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.chevron_left,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Text(
            '🛍️ Shop',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const Spacer(),

          // Cart Icon with dynamic badge
          Builder(
            builder: (ctx) {
              final cartController = ctx.watch<CartController>();
              final cartCount = cartController.itemCount;

              return InkWell(
                onTap: () {
                  Navigator.push(
                    ctx,
                    MaterialPageRoute(builder: (_) => const CartScreen()),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.shopping_cart_outlined,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    if (cartCount > 0)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '$cartCount',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(width: 8),

          // Orders Icon
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const MyOrdersScreen()),
              );
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.assignment_outlined,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),

          // + Add button visible on My Shop tab (fixed 36px height to prevent UI shift)
          if (controller.mainTabIndex == 1) ...[
            PermissionView(
              permission: AppPermissions.canManageShop,
              child: Padding(
                padding: const EdgeInsets.only(left: 8.0),
                child: SizedBox(
                  height: 36,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: const Color(0xFF9333EA),
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 0,
                      ),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 0,
                    ),
                    onPressed: () =>
                        _showAddEditItemBottomSheet(context, controller),
                    icon: const Icon(Icons.add, size: 16),
                    label: const Text(
                      'Add',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMainTabSegment(ShopController controller) {
    return Container(
      height: 44,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.12),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () => controller.setMainTab(0),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                decoration: BoxDecoration(
                  color: controller.mainTabIndex == 0
                      ? Colors.white
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Text(
                  '🌍 Explore',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: controller.mainTabIndex == 0
                        ? const Color(0xFF9333EA)
                        : Colors.white,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () => controller.setMainTab(1),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                decoration: BoxDecoration(
                  color: controller.mainTabIndex == 1
                      ? Colors.white
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Text(
                  '🏪 My Shop',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: controller.mainTabIndex == 1
                        ? const Color(0xFF9333EA)
                        : Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilterBar(ShopController controller) {
    final categories = [
      {'label': 'All (${controller.allCount})', 'name': 'All', 'icon': '🏪'},
      {
        'label': 'Products (${controller.productsCount})',
        'name': 'Products',
        'icon': '📦',
      },
      {
        'label': 'Classes (${controller.classesCount})',
        'name': 'Classes',
        'icon': '🎓',
      },
      {
        'label': 'Sessions (${controller.sessionsCount})',
        'name': 'Sessions',
        'icon': '🧘',
      },
      {
        'label': 'Posts (${controller.postsCount})',
        'name': 'Posts',
        'icon': '📝',
      },
    ];

    return SizedBox(
      height: 32,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final cat = categories[index];
          final isSelected = controller.selectedCategory == cat['name'];

          return InkWell(
            onTap: () => controller.setCategory(cat['name']!),
            borderRadius: BorderRadius.circular(20),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: isSelected ? Colors.white : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? Colors.white
                      : Colors.white.withOpacity(0.5),
                  width: 1.5,
                ),
              ),
              child: Text(
                '${cat['icon']} ${cat['label']}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w400,
                  color: isSelected ? primaryPurple : Colors.white,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(ShopController controller) {
    final authController = context.watch<AuthController>();
    final isAdmin = authController.isAdmin;

    if (controller.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF9333EA)),
      );
    }

    if (controller.error != null && controller.items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(controller.error!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF9333EA),
                foregroundColor: Colors.white,
              ),
              onPressed: () => controller.fetchItems(),
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final items = controller.filteredItems;

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: const BoxDecoration(
                color: Color(0xFFF3E8FF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.shopping_bag_outlined,
                color: Color(0xFF9333EA),
                size: 34,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'No items found',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Add items to your shop to see them here',
              style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      color: const Color(0xFF9333EA),
      onRefresh: () => controller.refresh(),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(0, 0, 0, 100),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = items[index];
          return _buildItemCard(context, item, controller, isAdmin: isAdmin);
        },
      ),
    );
  }

  // --------------------------------------------------------------------------
  // Unified Item Card (Matching Web UI with Edit & Delete Buttons)
  // --------------------------------------------------------------------------
  // --------------------------------------------------------------------------
  // Unified Item Card (Matching Web UI with Role & Ownership Action Buttons)
  // --------------------------------------------------------------------------
  Widget _buildItemCard(
    BuildContext context,
    ShopItemModel item,
    ShopController controller, {
    required bool isAdmin,
  }) {
    final dateStr = item.date != null
        ? DateFormat('dd MMM').format(item.date!)
        : null;

    final isPrivate = item.visibility.toLowerCase() == 'private';

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image / Thumbnail
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: item.image != null && item.image!.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      ApiConstants.imageUrl(item.image!),
                      key: ValueKey(item.image),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Center(
                        child: Text(
                          item.title.isNotEmpty
                              ? item.title[0].toUpperCase()
                              : 'S',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                            color: Color(0xFF334155),
                          ),
                        ),
                      ),
                    ),
                  )
                : Center(
                    child: Text(
                      item.title.isNotEmpty ? item.title[0].toUpperCase() : 'S',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 22,
                        color: Color(0xFF334155),
                      ),
                    ),
                  ),
          ),
          const SizedBox(width: 12),

          // Details Column (Tap to view full details)
          Expanded(
            child: InkWell(
              onTap: () => _showViewItemDialog(context, item),
              borderRadius: BorderRadius.circular(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          item.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),

                      // Active / Inactive Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: item.isActive
                              ? const Color(0xFFDCFCE7)
                              : const Color(0xFFFEE2E2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          item.isActive ? 'Active' : 'Inactive',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: item.isActive
                                ? const Color(0xFF16A34A)
                                : const Color(0xFFDC2626),
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),

                      // Public / Private Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isPrivate
                              ? const Color(0xFFFEE2E2)
                              : const Color(0xFFDCFCE7),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isPrivate ? Icons.lock_outline : Icons.public,
                              size: 10,
                              color: isPrivate
                                  ? const Color(0xFFDC2626)
                                  : const Color(0xFF16A34A),
                            ),
                            const SizedBox(width: 2),
                            Text(
                              isPrivate ? 'Private' : 'Public',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: isPrivate
                                    ? const Color(0xFFDC2626)
                                    : const Color(0xFF16A34A),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (item.description?.isNotEmpty == true) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.description!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),

                  // Meta Row (Price, Stock, Date)
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        '₹${item.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF9333EA),
                        ),
                      ),
                      if (item.stock > 0)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.inventory_2_outlined,
                              size: 13,
                              color: Color(0xFF64748B),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '${item.stock}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      if (dateStr != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.calendar_month_outlined,
                              size: 12,
                              color: Color(0xFF64748B),
                            ),
                            const SizedBox(width: 3),
                            Text(
                              dateStr,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          ],
                        ),
                      if (item.ownerName != null && !item.isMine)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            'by ${item.ownerName}',
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF475569),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                    ],
                  ),

                  if (item.tags.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 4,
                      runSpacing: 4,
                      children: item.tags.map((tag) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            tag.startsWith('#') ? tag : '#$tag',
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF475569),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ],
              ),
            ),
          ),

          const SizedBox(width: 8),

          // Right Actions Column (Role + Ownership + Tab dependent)
          _buildShopActions(context, controller, item),
        ],
      ),
    );
  }

  // --------------------------------------------------------------------------
  // Action Buttons Decision & Builders (Role + Ownership + Tab)
  // --------------------------------------------------------------------------
  String _normalizeRole(String? role) {
    return (role ?? '')
        .trim()
        .toLowerCase()
        .replaceAll('-', '_')
        .replaceAll(' ', '_');
  }

  String _getOwnerId(dynamic owner) {
    if (owner == null) return '';
    if (owner is ShopOwnerModel) return owner.id;
    if (owner is String) return owner;
    if (owner is Map) {
      return (owner['_id'] ?? owner['id'] ?? owner['userId'])?.toString() ?? '';
    }
    return '';
  }

  bool _isMyItem(ShopItemModel item, String? currentUserId) {
    if (item.isMine) return true;
    final ownerId = _getOwnerId(item.owner);
    if (currentUserId != null &&
        currentUserId.isNotEmpty &&
        ownerId.isNotEmpty) {
      return ownerId == currentUserId;
    }
    return false;
  }

  Widget _buildShopActions(
    BuildContext context,
    ShopController controller,
    ShopItemModel item,
  ) {
    final authController = context.watch<AuthController>();
    final currentUserRole = authController.user?.role ?? '';
    final currentUserId = authController.user?.id ?? '';
    final role = _normalizeRole(currentUserRole);
    final isMine = _isMyItem(item, currentUserId);
    final isMyShop = controller.mainTabIndex == 1;

    debugPrint('========== SHOP ACTION DEBUG ==========');
    debugPrint('ROLE => $role (raw: $currentUserRole)');
    debugPrint('CURRENT USER ID => $currentUserId');
    debugPrint('ITEM ID => ${item.id}');
    debugPrint('ITEM OWNER => ${item.owner}');
    debugPrint('IS MY ITEM => $isMine');
    debugPrint('IS MY SHOP => $isMyShop');

    // =========================
    // 1. MY SHOP TAB
    // =========================
    if (isMyShop) {
      if (role == 'admin' || role == 'owner' || isMine) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildActiveButton(context, controller, item),
            const SizedBox(height: 6),
            _buildVisibilityButton(context, controller, item),
            const SizedBox(height: 6),
            _buildEditButton(context, controller, item),
            const SizedBox(height: 6),
            _buildDeleteButton(context, controller, item),
          ],
        );
      }
      return const SizedBox.shrink();
    }

    // =========================
    // 2. EXPLORE TAB - ADMIN
    // =========================
    if (role == 'admin') {
      return Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildEditButton(context, controller, item),
          const SizedBox(height: 8),
          _buildDeleteButton(context, controller, item),
        ],
      );
    }

    // =========================
    // 3. EXPLORE TAB - OWNER
    // =========================
    if (role == 'owner') {
      if (isMine) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildEditButton(context, controller, item),
            const SizedBox(height: 8),
            _buildDeleteButton(context, controller, item),
          ],
        );
      }
      return _buildPurchaseButtons(context, item);
    }

    // =========================
    // 4. EXPLORE TAB - OTHER USERS / ROLES
    // =========================
    return _buildPurchaseButtons(context, item);
  }

  Widget _buildActiveButton(
    BuildContext context,
    ShopController controller,
    ShopItemModel item,
  ) {
    return InkWell(
      onTap: () async {
        try {
          await controller.toggleStatus(item.id);
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to toggle status: $e'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: item.isActive
              ? const Color(0xFFDCFCE7)
              : const Color(0xFFFEE2E2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          item.isActive ? Icons.pause_outlined : Icons.play_arrow_outlined,
          color: item.isActive
              ? const Color(0xFF16A34A)
              : const Color(0xFFDC2626),
          size: 18,
        ),
      ),
    );
  }

  Widget _buildVisibilityButton(
    BuildContext context,
    ShopController controller,
    ShopItemModel item,
  ) {
    final isPrivate = item.visibility.toLowerCase() == 'private';
    return InkWell(
      onTap: () async {
        try {
          await controller.toggleVisibility(item.id);
        } catch (e) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Failed to update visibility: $e'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: isPrivate ? const Color(0xFFFEE2E2) : const Color(0xFFDCFCE7),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(
          isPrivate ? Icons.lock_outline : Icons.lock_open_outlined,
          color: isPrivate ? const Color(0xFFDC2626) : const Color(0xFF16A34A),
          size: 18,
        ),
      ),
    );
  }

  Widget _buildEditButton(
    BuildContext context,
    ShopController controller,
    ShopItemModel item,
  ) {
    return InkWell(
      onTap: () =>
          _showAddEditItemBottomSheet(context, controller, existingItem: item),
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: const Color(0xFFDBEAFE),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(
          Icons.edit_outlined,
          color: Color(0xFF2563EB),
          size: 18,
        ),
      ),
    );
  }

  Widget _buildDeleteButton(
    BuildContext context,
    ShopController controller,
    ShopItemModel item,
  ) {
    return InkWell(
      onTap: () {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text('Delete Item'),
            content: Text('Are you sure you want to delete "${item.title}"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () async {
                  Navigator.pop(ctx);
                  try {
                    final success = await controller.deleteItem(item.id);
                    if (success && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Item deleted successfully'),
                          backgroundColor: Color(0xFF16A34A),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(e.toString()),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  }
                },
                child: const Text('Delete'),
              ),
            ],
          ),
        );
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: const Color(0xFFFEE2E2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(
          Icons.delete_outline,
          color: Color(0xFFDC2626),
          size: 18,
        ),
      ),
    );
  }

  Widget _buildPurchaseButtons(BuildContext context, ShopItemModel item) {
    return SizedBox(
      width: 90,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFFF5722), Color(0xFFEC4899)],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                minimumSize: const Size(0, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => _showBuyNowModal(context, item),
              icon: const Icon(Icons.bolt, size: 13, color: Colors.white),
              label: const Text(
                'Buy Now',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: primaryPurple,
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                minimumSize: const Size(0, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                elevation: 0,
              ),
              onPressed: () async {
                try {
                  final cartCtrl = context.read<CartController>();
                  final success = await cartCtrl.addToCart(item.id);
                  if (success && context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${item.title} added to cart!'),
                        backgroundColor: const Color(0xFF16A34A),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(e.toString()),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                }
              },
              icon: const Icon(Icons.shopping_cart, size: 12),
              label: const Text(
                'Add to Cart',
                style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showViewItemDialog(BuildContext context, ShopItemModel item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            const Icon(Icons.visibility_outlined, color: Color(0xFF0D9488)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                item.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.image != null && item.image!.isNotEmpty)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  item.image!,
                  height: 120,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox(),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              'Price: ₹${item.price.toStringAsFixed(0)}',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 15,
                color: Color(0xFF9333EA),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Type: ${item.type.toUpperCase()}',
              style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563)),
            ),
            const SizedBox(height: 4),
            Text(
              'Stock: ${item.stock}',
              style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563)),
            ),
            const SizedBox(height: 4),
            Text(
              'Status: ${item.isActive ? 'Active' : 'Inactive'}',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: item.isActive ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Visibility: ${item.visibility.toUpperCase()}',
              style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563)),
            ),
            if (item.description != null && item.description!.isNotEmpty) ...[
              const Divider(height: 16),
              const Text(
                'Description:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
              Text(
                item.description!,
                style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
              ),
            ],
            if (item.tags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: item.tags
                    .map(
                      (t) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '#$t',
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF4B5563),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------------------
  // --------------------------------------------------------------------------
  // Add / Edit Shop Item BottomSheet (Modern Design matching UI screenshot)
  // --------------------------------------------------------------------------
  void _showAddEditItemBottomSheet(
    BuildContext context,
    ShopController controller, {
    ShopItemModel? existingItem,
  }) {
    final isEditing = existingItem != null;

    final titleCtrl = TextEditingController(text: existingItem?.title ?? '');
    final descCtrl = TextEditingController(
      text: existingItem?.description ?? '',
    );
    final priceCtrl = TextEditingController(
      text: existingItem != null && existingItem.price > 0
          ? existingItem.price.toStringAsFixed(0)
          : '0',
    );
    final stockCtrl = TextEditingController(
      text: existingItem != null ? existingItem.stock.toString() : '',
    );
    final tagsCtrl = TextEditingController(
      text: existingItem != null ? existingItem.tags.join(', ') : '',
    );
    final imageCtrl = TextEditingController(text: existingItem?.image ?? '');

    // UI Selected Type: product, class, session, post
    String selectedUiType = 'product';
    if (existingItem != null) {
      final t = existingItem.type.toLowerCase();
      if (t == 'class' || t == 'workshop') {
        selectedUiType = 'class';
      } else if (t == 'session' || t == 'event') {
        selectedUiType = 'session';
      } else if (t == 'post') {
        selectedUiType = 'post';
      } else {
        selectedUiType = 'product';
      }
    }

    String selectedVisibility = existingItem?.visibility ?? 'public';
    bool isInternalLink = true;
    File? selectedImageFile;
    bool isUploadingImage = false;

    Future<void> pickAndUploadImage(StateSetter setModalState) async {
      try {
        final picker = ImagePicker();
        final picked = await picker.pickImage(
          source: ImageSource.gallery,
          imageQuality: 85,
        );
        if (picked == null) return;

        final file = File(picked.path);
        setModalState(() {
          selectedImageFile = file;
          isUploadingImage = true;
        });

        final uploadedUrl = await ShopService().uploadImage(file);
        setModalState(() {
          isUploadingImage = false;
          if (uploadedUrl != null && uploadedUrl.isNotEmpty) {
            imageCtrl.text = uploadedUrl;
          } else {
            imageCtrl.text = file.path;
          }
        });
      } catch (e) {
        setModalState(() {
          isUploadingImage = false;
        });
      }
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (modalCtx) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.88,
              ),
              padding: EdgeInsets.only(
                top: 20,
                left: 20,
                right: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row (New Item + Close X)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isEditing ? 'Edit Item' : 'New Item',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        InkWell(
                          onTap: () => Navigator.pop(modalCtx),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Color(0xFFF3F4F6),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              size: 18,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 1. Type Cards (Product, Class, Session, Post)
                    const Text(
                      'Type',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildTypeCard(
                          label: 'Product',
                          icon: Icons.inventory_2_outlined,
                          isSelected: selectedUiType == 'product',
                          onTap: () =>
                              setModalState(() => selectedUiType = 'product'),
                        ),
                        const SizedBox(width: 8),
                        _buildTypeCard(
                          label: 'Class',
                          icon: Icons.school_outlined,
                          isSelected: selectedUiType == 'class',
                          onTap: () =>
                              setModalState(() => selectedUiType = 'class'),
                        ),
                        const SizedBox(width: 8),
                        _buildTypeCard(
                          label: 'Session',
                          icon: Icons.emoji_events_outlined,
                          isSelected: selectedUiType == 'session',
                          onTap: () =>
                              setModalState(() => selectedUiType = 'session'),
                        ),
                        const SizedBox(width: 8),
                        _buildTypeCard(
                          label: 'Post',
                          icon: Icons.edit_note_outlined,
                          isSelected: selectedUiType == 'post',
                          onTap: () =>
                              setModalState(() => selectedUiType = 'post'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 2. Title *
                    const Text(
                      'Title *',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: titleCtrl,
                      decoration: InputDecoration(
                        hintText: 'Item name',
                        hintStyle: const TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 13,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        fillColor: const Color(0xFFF9FAFB),
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE5E7EB),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE5E7EB),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF9333EA),
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 3. Image Upload Section
                    const Text(
                      'Image',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        InkWell(
                          onTap: () => pickAndUploadImage(setModalState),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFAF5FF),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: const Color(0xFFC084FC),
                                style: BorderStyle.solid,
                              ),
                            ),
                            child: isUploadingImage
                                ? const Center(
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Color(0xFF9333EA),
                                    ),
                                  )
                                : selectedImageFile != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(11),
                                    child: Image.file(
                                      selectedImageFile!,
                                      fit: BoxFit.cover,
                                      width: 80,
                                      height: 80,
                                    ),
                                  )
                                : imageCtrl.text.isNotEmpty
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(11),
                                    child:
                                        imageCtrl.text.startsWith('/') ||
                                            imageCtrl.text.startsWith('http')
                                        ? Image.network(
                                            imageCtrl.text.startsWith('/')
                                                ? '${ApiConstants.baseUrl.replaceAll('/api', '')}${imageCtrl.text}'
                                                : imageCtrl.text,
                                            fit: BoxFit.cover,
                                            width: 80,
                                            height: 80,
                                            errorBuilder: (_, __, ___) =>
                                                const Icon(
                                                  Icons.image,
                                                  color: Color(0xFF9333EA),
                                                ),
                                          )
                                        : Image.file(
                                            File(imageCtrl.text),
                                            fit: BoxFit.cover,
                                            width: 80,
                                            height: 80,
                                            errorBuilder: (_, __, ___) =>
                                                const Icon(
                                                  Icons.image,
                                                  color: Color(0xFF9333EA),
                                                ),
                                          ),
                                  )
                                : Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      Icon(
                                        Icons.image_outlined,
                                        color: Color(0xFF9333EA),
                                        size: 24,
                                      ),
                                      SizedBox(height: 4),
                                      Text(
                                        'Upload',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF9333EA),
                                        ),
                                      ),
                                    ],
                                  ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Tap box to pick image from gallery (JPG, PNG, GIF or WebP. Max 5MB).',
                            style: TextStyle(
                              fontSize: 11,
                              color: Color(0xFF9CA3AF),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: imageCtrl,
                      decoration: InputDecoration(
                        hintText: 'Or enter image URL...',
                        hintStyle: const TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 12,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        fillColor: const Color(0xFFF9FAFB),
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE5E7EB),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE5E7EB),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 4. Description
                    const Text(
                      'Description',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: descCtrl,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Tell about this item...',
                        hintStyle: const TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 13,
                        ),
                        contentPadding: const EdgeInsets.all(14),
                        fillColor: const Color(0xFFF9FAFB),
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFC084FC),
                            width: 1.5,
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFC084FC),
                            width: 1.5,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFF9333EA),
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 5. Price (₹)
                    const Text(
                      'Price (₹)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: '0',
                        hintStyle: const TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 13,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        fillColor: const Color(0xFFF9FAFB),
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE5E7EB),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE5E7EB),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 6. Stock
                    const Text(
                      'Stock',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: stockCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'Empty = unlimited',
                        hintStyle: const TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 13,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        fillColor: const Color(0xFFF9FAFB),
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE5E7EB),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE5E7EB),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 7. Tags (comma separated)
                    const Text(
                      'Tags (comma separated)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: tagsCtrl,
                      decoration: InputDecoration(
                        hintText: 'bridal, summer, offer',
                        hintStyle: const TextStyle(
                          color: Color(0xFF9CA3AF),
                          fontSize: 13,
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        fillColor: const Color(0xFFF9FAFB),
                        filled: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE5E7EB),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFE5E7EB),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 8. Link Type
                    const Text(
                      'Link Type',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFA855F7),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          elevation: 0,
                        ),
                        onPressed: () => setModalState(
                          () => isInternalLink = !isInternalLink,
                        ),
                        icon: const Icon(Icons.shopping_cart, size: 16),
                        label: const Text(
                          'Internal',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 9. Visibility Toggle
                    const Text(
                      'Visibility',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => setModalState(
                              () => selectedVisibility = 'public',
                            ),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: selectedVisibility == 'public'
                                    ? const Color(0xFF16A34A)
                                    : const Color(0xFFF3F4F6),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.public,
                                    size: 16,
                                    color: selectedVisibility == 'public'
                                        ? Colors.white
                                        : const Color(0xFF4B5563),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Public',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: selectedVisibility == 'public'
                                          ? Colors.white
                                          : const Color(0xFF4B5563),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: InkWell(
                            onTap: () => setModalState(
                              () => selectedVisibility = 'private',
                            ),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: selectedVisibility == 'private'
                                    ? const Color(0xFF374151)
                                    : const Color(0xFFF3F4F6),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.lock_outline,
                                    size: 16,
                                    color: selectedVisibility == 'private'
                                        ? Colors.white
                                        : const Color(0xFF4B5563),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Private',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: selectedVisibility == 'private'
                                          ? Colors.white
                                          : const Color(0xFF4B5563),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Visible to everyone in Explore shop',
                      style: TextStyle(fontSize: 10, color: Color(0xFF9CA3AF)),
                    ),
                    const SizedBox(height: 24),

                    // 10. Bottom Action Buttons (Cancel + Add Item)
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFF3F4F6),
                              foregroundColor: const Color(0xFF374151),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            onPressed: () => Navigator.pop(modalCtx),
                            child: const Text(
                              'Cancel',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF8B5CF6),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            onPressed: () async {
                              final title = titleCtrl.text.trim();
                              if (title.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Please enter a title'),
                                    backgroundColor: Colors.orange,
                                  ),
                                );
                                return;
                              }

                              // Map UI type directly to documented API type
                              String apiType = selectedUiType;

                              String finalImagePath = imageCtrl.text.trim();
                              if (selectedImageFile != null &&
                                  (!finalImagePath.startsWith('/uploads') &&
                                      !finalImagePath.startsWith('http'))) {
                                final uploaded = await ShopService()
                                    .uploadImage(selectedImageFile!);
                                if (uploaded != null && uploaded.isNotEmpty) {
                                  finalImagePath = uploaded;
                                }
                              }

                              // Filter out local device paths so local paths are never sent to MongoDB
                              if (finalImagePath.contains('/data/user/') ||
                                  finalImagePath.contains('/cache/') ||
                                  finalImagePath.contains('/picker/')) {
                                finalImagePath = '';
                              }

                              final parsedTags = tagsCtrl.text
                                  .split(',')
                                  .map((e) => e.trim())
                                  .where((e) => e.isNotEmpty)
                                  .toList();

                              final bodyData = {
                                'title': title,
                                'description': descCtrl.text.trim(),
                                'type': apiType,
                                'price':
                                    double.tryParse(priceCtrl.text.trim()) ??
                                    0.0,
                                'stock':
                                    int.tryParse(stockCtrl.text.trim()) ?? 0,
                                'tags': parsedTags,
                                'visibility': selectedVisibility,
                                if (finalImagePath.isNotEmpty)
                                  'image': finalImagePath,
                              };

                              Navigator.pop(modalCtx);

                              try {
                                if (isEditing) {
                                  await controller.updateItem(
                                    existingItem.id,
                                    bodyData,
                                  );
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Shop item updated successfully',
                                        ),
                                        backgroundColor: Color(0xFF16A34A),
                                      ),
                                    );
                                  }
                                } else {
                                  await controller.addItem(bodyData);
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Shop item created successfully',
                                        ),
                                        backgroundColor: Color(0xFF16A34A),
                                      ),
                                    );
                                  }
                                }
                              } catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(e.toString()),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              }
                            },
                            child: Text(
                              isEditing ? 'Update Item' : 'Add Item',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showBuyNowModal(BuildContext context, ShopItemModel item) {
    final authUser = context.read<AuthController>().user;

    final fullNameCtrl = TextEditingController(text: authUser?.name ?? '');
    final phoneCtrl = TextEditingController(text: authUser?.phone ?? '');
    final addressCtrl = TextEditingController();
    final landmarkCtrl = TextEditingController();
    final cityCtrl = TextEditingController(text: 'Amroha');
    final stateCtrl = TextEditingController(text: 'UP');
    final pincodeCtrl = TextEditingController(text: '244221');

    bool isSubmitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalCtx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Container(
              margin: const EdgeInsets.only(top: 40),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(modalCtx).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Row: ⚡ Buy Now + Close X
                    Row(
                      children: [
                        const Text(
                          '⚡ Buy Now',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: () => Navigator.pop(modalCtx),
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(
                              color: Color(0xFFF3F4F6),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              size: 18,
                              color: Color(0xFF6B7280),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Order Summary Box (Matching Screenshot 1)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFAF5FF),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFF3E8FF)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Order Summary',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF9333EA),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child:
                                    item.image != null && item.image!.isNotEmpty
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Image.network(
                                          ApiConstants.imageUrl(item.image!),
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              const Icon(
                                                Icons.shopping_bag_outlined,
                                                color: Color(0xFF9333EA),
                                              ),
                                        ),
                                      )
                                    : Center(
                                        child: Text(
                                          item.title.isNotEmpty
                                              ? item.title[0].toUpperCase()
                                              : 'S',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                            color: Color(0xFF9333EA),
                                          ),
                                        ),
                                      ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: Color(0xFF1F2937),
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 2),
                                    const Text(
                                      'x1',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF6B7280),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Text(
                                '₹${item.price.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF9333EA),
                                ),
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Divider(height: 1, color: Color(0xFFF3E8FF)),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Total:',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: Color(0xFF1F2937),
                                ),
                              ),
                              Text(
                                '₹${item.price.toStringAsFixed(0)}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                  color: Color(0xFF9333EA),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Inputs matching Screenshot 1
                    const Text(
                      'Full Name *',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: fullNameCtrl,
                      decoration: _inputDecoration('Your full name'),
                    ),
                    const SizedBox(height: 12),

                    const Text(
                      'Phone *',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: phoneCtrl,
                      keyboardType: TextInputType.phone,
                      decoration: _inputDecoration('10 digit phone number'),
                    ),
                    const SizedBox(height: 12),

                    const Text(
                      'Address *',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: addressCtrl,
                      decoration: _inputDecoration('House no, Street, Area'),
                    ),
                    const SizedBox(height: 12),

                    const Text(
                      'Landmark',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: landmarkCtrl,
                      decoration: _inputDecoration('Near school, temple, etc.'),
                    ),
                    const SizedBox(height: 12),

                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'City *',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF4B5563),
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: cityCtrl,
                                decoration: _inputDecoration('City'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'State',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF4B5563),
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: stateCtrl,
                                decoration: _inputDecoration('State'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    const Text(
                      'Pincode *',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF4B5563),
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: pincodeCtrl,
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration('6 digit pincode'),
                    ),
                    const SizedBox(height: 20),

                    // Confirm Order Button with Gradient (Screenshot 1)
                    Container(
                      width: double.infinity,
                      height: 50,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF5722), Color(0xFFEC4899)],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        onPressed: isSubmitting
                            ? null
                            : () async {
                                if (fullNameCtrl.text.trim().isEmpty ||
                                    phoneCtrl.text.trim().isEmpty ||
                                    addressCtrl.text.trim().isEmpty ||
                                    cityCtrl.text.trim().isEmpty ||
                                    pincodeCtrl.text.trim().isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Please fill all required address fields',
                                      ),
                                      backgroundColor: Colors.orange,
                                    ),
                                  );
                                  return;
                                }

                                setModalState(() => isSubmitting = true);

                                try {
                                  // Add item to cart first to obtain item id for ordering
                                  final cartCtrl = context
                                      .read<CartController>();
                                  await cartCtrl.addToCart(item.id);
                                  final cartItems = cartCtrl.items;
                                  final cartItem = cartItems.firstWhere(
                                    (ci) => ci.shopItem.id == item.id,
                                    orElse: () => cartItems.isNotEmpty
                                        ? cartItems.first
                                        : throw Exception(
                                            'Failed to locate item in cart',
                                          ),
                                  );

                                  final fullAddress =
                                      landmarkCtrl.text.trim().isNotEmpty
                                      ? '${addressCtrl.text.trim()}, ${landmarkCtrl.text.trim()}'
                                      : addressCtrl.text.trim();

                                  final result = await OrderService()
                                      .createOrder(
                                        cartItemIds: [cartItem.id],
                                        fullName: fullNameCtrl.text.trim(),
                                        phone: phoneCtrl.text.trim(),
                                        address: fullAddress,
                                        city: cityCtrl.text.trim(),
                                        pincode: pincodeCtrl.text.trim(),
                                      );

                                  if (context.mounted) {
                                    Navigator.pop(modalCtx);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          result['message'] ??
                                              'Order placed successfully!',
                                        ),
                                        backgroundColor: const Color(
                                          0xFF16A34A,
                                        ),
                                      ),
                                    );
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const MyOrdersScreen(),
                                      ),
                                    );
                                  }
                                } catch (e) {
                                  setModalState(() => isSubmitting = false);
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(e.toString()),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                }
                              },
                        child: isSubmitting
                            ? const CircularProgressIndicator(
                                color: Colors.white,
                              )
                            : Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(
                                    Icons.check,
                                    size: 18,
                                    color: Colors.white,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Confirm Order — ₹${item.price.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      fillColor: const Color(0xFFF9FAFB),
      filled: true,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF9333EA), width: 1.5),
      ),
    );
  }

  Widget _buildTypeCard({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? const Color(0xFFA855F7)
                : const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? Colors.white : const Color(0xFF4B5563),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? Colors.white : const Color(0xFF4B5563),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
