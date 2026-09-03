import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:salon_app/controller/shop_controller.dart';
import 'package:salon_app/controller/cart_controller.dart';
import 'package:salon_app/model/shop_model.dart';
import 'package:salon_app/services/shop_service.dart';
import 'package:salon_app/utils/api_constants.dart';
import 'package:salon_app/view/cart_screen.dart';
import 'package:salon_app/view/my_orders_screen.dart';
import 'package:intl/intl.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  static const Color bgColor = Color(0xFFAA55DD);
  static const Color itemCardBg = Color(0xFF8B35CC);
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

    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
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
                    MaterialPageRoute(
                      builder: (_) => const CartScreen(),
                    ),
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
                      child: const Icon(Icons.shopping_cart_outlined, color: Colors.white, size: 20),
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
                          constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                          alignment: Alignment.center,
                          child: Text(
                            '$cartCount',
                            style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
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
                MaterialPageRoute(
                  builder: (_) => const MyOrdersScreen(),
                ),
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
              child: const Icon(Icons.assignment_outlined, color: Colors.white, size: 20),
            ),
          ),

          // + Add button visible on My Shop tab (fixed 36px height to prevent UI shift)
          if (controller.mainTabIndex == 1) ...[
            const SizedBox(width: 8),
            SizedBox(
              height: 36,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF9333EA),
                  minimumSize: const Size(0, 36),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                onPressed: () => _showAddEditItemBottomSheet(context, controller),
                icon: const Icon(Icons.add, size: 16),
                label: const Text(
                  'Add',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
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
                  color: controller.mainTabIndex == 0 ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Text(
                  '🌍 Explore',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: controller.mainTabIndex == 0 ? const Color(0xFF9333EA) : Colors.white,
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
                  color: controller.mainTabIndex == 1 ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                ),
                alignment: Alignment.center,
                child: Text(
                  '🏪 My Shop',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: controller.mainTabIndex == 1 ? const Color(0xFF9333EA) : Colors.white,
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
      {'label': 'Products (${controller.productsCount})', 'name': 'Products', 'icon': '📦'},
      {'label': 'Classes (${controller.classesCount})', 'name': 'Classes', 'icon': '🎓'},
      {'label': 'Sessions (${controller.sessionsCount})', 'name': 'Sessions', 'icon': '🧘'},
      {'label': 'Posts (${controller.postsCount})', 'name': 'Posts', 'icon': '📝'},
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
                  color: isSelected ? Colors.white : Colors.white.withOpacity(0.5),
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
              child: const Icon(Icons.shopping_bag_outlined, color: Color(0xFF9333EA), size: 34),
            ),
            const SizedBox(height: 14),
            const Text(
              'No items found',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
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
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = items[index];
          if (controller.mainTabIndex == 0) {
            return _buildExploreItemCard(item);
          } else {
            return _buildMyShopItemCard(context, item, controller);
          }
        },
      ),
    );
  }

  // --------------------------------------------------------------------------
  // Explore Item Card (Screenshot 1)
  // --------------------------------------------------------------------------
  Widget _buildExploreItemCard(ShopItemModel item) {
    final dateStr = item.date != null ? DateFormat('dd MMM').format(item.date!) : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: itemCardBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Image / Thumbnail
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFA78BFA), Color(0xFF6366F1)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: item.image != null && item.image!.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      ApiConstants.imageUrl(item.image!),
                      key: ValueKey(item.image),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.image_outlined,
                        color: Colors.white54,
                        size: 28,
                      ),
                    ),
                  )
                : Center(
                    child: Text(
                      item.title.isNotEmpty ? item.title[0].toUpperCase() : 'S',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.white),
                    ),
                  ),
          ),
          const SizedBox(width: 14),

          // Details Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    // Type Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2979FF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        item.type.toUpperCase(),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                if (item.description?.isNotEmpty == true) ...[
                  const SizedBox(height: 3),
                  Text(
                    item.description!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.8)),
                  ),
                ],
                const SizedBox(height: 6),

                // Meta Row (Price, Stock, Owner, Tags)
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    Text(
                      '₹${item.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    if (item.stock > 0)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.inventory_2_outlined, size: 12, color: Colors.white.withOpacity(0.8)),
                          const SizedBox(width: 3),
                          Text('${item.stock}', style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.8))),
                        ],
                      ),
                    if (dateStr != null)
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.calendar_month_outlined, size: 12, color: Colors.white.withOpacity(0.8)),
                          const SizedBox(width: 3),
                          Text(dateStr, style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.8))),
                        ],
                      ),
                    if (item.ownerName != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          item.isMine ? 'Yours' : 'by ${item.ownerName ?? 'Admin'}',
                          style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                  ],
                ),

                if (item.tags.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: item.tags.map((tag) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          tag.startsWith('#') ? tag : '#$tag',
                          style: const TextStyle(fontSize: 10, color: Colors.white),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),

          if (!item.isMine) ...[
            const SizedBox(width: 8),
            // Buy Now & Add to Cart Buttons
            SizedBox(
              width: 90,
              child: Column(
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
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () async {
                        try {
                          final cartCtrl = context.read<CartController>();
                          await cartCtrl.addToCart(item.id);
                          if (context.mounted) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CartScreen(),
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
                      icon: const Icon(Icons.bolt, size: 13, color: Colors.white),
                      label: const Text('Buy Now', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white)),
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
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
                      label: const Text('Add to Cart', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  // --------------------------------------------------------------------------
  // My Shop Item Card (Screenshot 2)
  // --------------------------------------------------------------------------
  Widget _buildMyShopItemCard(BuildContext context, ShopItemModel item, ShopController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: itemCardBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Image / Thumbnail
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFA78BFA), Color(0xFF6366F1)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: item.image != null && item.image!.isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      ApiConstants.imageUrl(item.image!),
                      key: ValueKey(item.image),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.image_outlined,
                        color: Colors.white54,
                        size: 28,
                      ),
                    ),
                  )
                : Center(
                    child: Text(
                      item.title.isNotEmpty ? item.title[0].toUpperCase() : 'S',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Colors.white),
                    ),
                  ),
          ),
          const SizedBox(width: 14),

          // Details Column
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: item.isActive ? const Color(0xFF16A34A) : Colors.red,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        item.isActive ? 'Active' : 'Inactive',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                if (item.description?.isNotEmpty == true) ...[
                  const SizedBox(height: 3),
                  Text(
                    item.description!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.8)),
                  ),
                ],
                const SizedBox(height: 6),
                Row(
                  children: [
                    Text(
                      '₹${item.price.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Icon(Icons.inventory_2_outlined, size: 13, color: Colors.white.withOpacity(0.8)),
                    const SizedBox(width: 4),
                    Text('${item.stock}', style: TextStyle(fontSize: 11, color: Colors.white.withOpacity(0.8))),
                  ],
                ),
                if (item.tags.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: item.tags.map((tag) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          tag.startsWith('#') ? tag : '#$tag',
                          style: const TextStyle(fontSize: 10, color: Colors.white),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          ),

          // Owner Action Buttons (Toggle, View, Edit, Delete)
          const SizedBox(width: 8),
          Column(
            children: [
              // 🟢 1. Toggle Active/Inactive Status
              InkWell(
                onTap: () async {
                  try {
                    final success = await controller.toggleStatus(item.id);
                    if (success && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Item set to ${!item.isActive ? 'Active' : 'Inactive'}'),
                          backgroundColor: const Color(0xFF16A34A),
                        ),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
                      );
                    }
                  }
                },
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    item.isActive ? Icons.check_circle_outline : Icons.pause_circle_outline,
                    color: Colors.white,
                    size: 18,
                  ),
                ),
              ),
              const SizedBox(height: 6),

              // 👁️ 2. View Item Details
              InkWell(
                onTap: () => _showViewItemDialog(context, item),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.visibility_outlined, color: Colors.white, size: 18),
                ),
              ),
              const SizedBox(height: 6),

              // ✏️ 3. Edit Item
              InkWell(
                onTap: () => _showAddEditItemBottomSheet(context, controller, existingItem: item),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(Icons.edit_outlined, color: Colors.white, size: 18),
                ),
              ),
              const SizedBox(height: 6),

              // 🗑️ 4. Delete Item
              InkWell(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                                  SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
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
                  child: const Icon(Icons.delete_outline, color: Color(0xFFDC2626), size: 18),
                ),
              ),
            ],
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
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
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
            Text('Price: ₹${item.price.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF9333EA))),
            const SizedBox(height: 4),
            Text('Type: ${item.type.toUpperCase()}', style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563))),
            const SizedBox(height: 4),
            Text('Stock: ${item.stock}', style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563))),
            const SizedBox(height: 4),
            Text('Status: ${item.isActive ? 'Active' : 'Inactive'}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: item.isActive ? Colors.green : Colors.red)),
            const SizedBox(height: 4),
            Text('Visibility: ${item.visibility.toUpperCase()}', style: const TextStyle(fontSize: 12, color: Color(0xFF4B5563))),
            if (item.description != null && item.description!.isNotEmpty) ...[
              const Divider(height: 16),
              const Text('Description:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
              Text(item.description!, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
            ],
            if (item.tags.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 4,
                runSpacing: 4,
                children: item.tags.map((t) => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: const Color(0xFFF3F4F6), borderRadius: BorderRadius.circular(8)),
                  child: Text('#$t', style: const TextStyle(fontSize: 10, color: Color(0xFF4B5563))),
                )).toList(),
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
  void _showAddEditItemBottomSheet(BuildContext context, ShopController controller, {ShopItemModel? existingItem}) {
    final isEditing = existingItem != null;

    final titleCtrl = TextEditingController(text: existingItem?.title ?? '');
    final descCtrl = TextEditingController(text: existingItem?.description ?? '');
    final priceCtrl = TextEditingController(text: existingItem != null && existingItem.price > 0 ? existingItem.price.toStringAsFixed(0) : '0');
    final stockCtrl = TextEditingController(text: existingItem != null ? existingItem.stock.toString() : '');
    final tagsCtrl = TextEditingController(text: existingItem != null ? existingItem.tags.join(', ') : '');
    final imageCtrl = TextEditingController(text: existingItem?.image ?? '');

    // UI Selected Type: product, class, session, post
    String selectedUiType = 'product';
    if (existingItem != null) {
      if (existingItem.type == 'workshop') selectedUiType = 'class';
      else if (existingItem.type == 'event') selectedUiType = 'session';
      else if (existingItem.type == 'post') selectedUiType = 'post';
      else selectedUiType = 'product';
    }

    String selectedVisibility = existingItem?.visibility ?? 'public';
    bool isInternalLink = true;
    File? selectedImageFile;
    bool isUploadingImage = false;

    Future<void> pickAndUploadImage(StateSetter setModalState) async {
      try {
        final picker = ImagePicker();
        final picked = await picker.pickImage(source: ImageSource.gallery, imageQuality: 85);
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
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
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
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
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
                            child: const Icon(Icons.close, size: 18, color: Color(0xFF6B7280)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 1. Type Cards (Product, Class, Session, Post)
                    const Text('Type', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF4B5563))),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _buildTypeCard(
                          label: 'Product',
                          icon: Icons.inventory_2_outlined,
                          isSelected: selectedUiType == 'product',
                          onTap: () => setModalState(() => selectedUiType = 'product'),
                        ),
                        const SizedBox(width: 8),
                        _buildTypeCard(
                          label: 'Class',
                          icon: Icons.school_outlined,
                          isSelected: selectedUiType == 'class',
                          onTap: () => setModalState(() => selectedUiType = 'class'),
                        ),
                        const SizedBox(width: 8),
                        _buildTypeCard(
                          label: 'Session',
                          icon: Icons.emoji_events_outlined,
                          isSelected: selectedUiType == 'session',
                          onTap: () => setModalState(() => selectedUiType = 'session'),
                        ),
                        const SizedBox(width: 8),
                        _buildTypeCard(
                          label: 'Post',
                          icon: Icons.edit_note_outlined,
                          isSelected: selectedUiType == 'post',
                          onTap: () => setModalState(() => selectedUiType = 'post'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // 2. Title *
                    const Text('Title *', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF4B5563))),
                    const SizedBox(height: 6),
                    TextField(
                      controller: titleCtrl,
                      decoration: InputDecoration(
                        hintText: 'Item name',
                        hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        fillColor: const Color(0xFFF9FAFB),
                        filled: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF9333EA), width: 1.5)),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 3. Image Upload Section
                    const Text('Image', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF4B5563))),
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
                              border: Border.all(color: const Color(0xFFC084FC), style: BorderStyle.solid),
                            ),
                            child: isUploadingImage
                                ? const Center(child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF9333EA)))
                                : selectedImageFile != null
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(11),
                                        child: Image.file(selectedImageFile!, fit: BoxFit.cover, width: 80, height: 80),
                                      )
                                    : imageCtrl.text.isNotEmpty
                                        ? ClipRRect(
                                            borderRadius: BorderRadius.circular(11),
                                            child: imageCtrl.text.startsWith('/') || imageCtrl.text.startsWith('http')
                                                ? Image.network(
                                                    imageCtrl.text.startsWith('/') ? '${ApiConstants.baseUrl.replaceAll('/api', '')}${imageCtrl.text}' : imageCtrl.text,
                                                    fit: BoxFit.cover,
                                                    width: 80,
                                                    height: 80,
                                                    errorBuilder: (_, __, ___) => const Icon(Icons.image, color: Color(0xFF9333EA)),
                                                  )
                                                : Image.file(File(imageCtrl.text), fit: BoxFit.cover, width: 80, height: 80, errorBuilder: (_, __, ___) => const Icon(Icons.image, color: Color(0xFF9333EA))),
                                          )
                                        : Column(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: const [
                                              Icon(Icons.image_outlined, color: Color(0xFF9333EA), size: 24),
                                              SizedBox(height: 4),
                                              Text('Upload', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF9333EA))),
                                            ],
                                          ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Text(
                            'Tap box to pick image from gallery (JPG, PNG, GIF or WebP. Max 5MB).',
                            style: TextStyle(fontSize: 11, color: Color(0xFF9CA3AF)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: imageCtrl,
                      decoration: InputDecoration(
                        hintText: 'Or enter image URL...',
                        hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        fillColor: const Color(0xFFF9FAFB),
                        filled: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 4. Description
                    const Text('Description', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF4B5563))),
                    const SizedBox(height: 6),
                    TextField(
                      controller: descCtrl,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: 'Tell about this item...',
                        hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
                        contentPadding: const EdgeInsets.all(14),
                        fillColor: const Color(0xFFF9FAFB),
                        filled: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFC084FC), width: 1.5)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFC084FC), width: 1.5)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF9333EA), width: 2)),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 5. Price (₹)
                    const Text('Price (₹)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF4B5563))),
                    const SizedBox(height: 6),
                    TextField(
                      controller: priceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: '0',
                        hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        fillColor: const Color(0xFFF9FAFB),
                        filled: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 6. Stock
                    const Text('Stock', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF4B5563))),
                    const SizedBox(height: 6),
                    TextField(
                      controller: stockCtrl,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: 'Empty = unlimited',
                        hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        fillColor: const Color(0xFFF9FAFB),
                        filled: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 7. Tags (comma separated)
                    const Text('Tags (comma separated)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF4B5563))),
                    const SizedBox(height: 6),
                    TextField(
                      controller: tagsCtrl,
                      decoration: InputDecoration(
                        hintText: 'bridal, summer, offer',
                        hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        fillColor: const Color(0xFFF9FAFB),
                        filled: true,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE5E7EB))),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 8. Link Type
                    const Text('Link Type', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF4B5563))),
                    const SizedBox(height: 6),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFA855F7),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 0,
                        ),
                        onPressed: () => setModalState(() => isInternalLink = !isInternalLink),
                        icon: const Icon(Icons.shopping_cart, size: 16),
                        label: const Text('Internal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 9. Visibility Toggle
                    const Text('Visibility', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF4B5563))),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => setModalState(() => selectedVisibility = 'public'),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: selectedVisibility == 'public' ? const Color(0xFF16A34A) : const Color(0xFFF3F4F6),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.public, size: 16, color: selectedVisibility == 'public' ? Colors.white : const Color(0xFF4B5563)),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Public',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: selectedVisibility == 'public' ? Colors.white : const Color(0xFF4B5563),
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
                            onTap: () => setModalState(() => selectedVisibility = 'private'),
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: selectedVisibility == 'private' ? const Color(0xFF374151) : const Color(0xFFF3F4F6),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.lock_outline, size: 16, color: selectedVisibility == 'private' ? Colors.white : const Color(0xFF4B5563)),
                                  const SizedBox(width: 6),
                                  Text(
                                    'Private',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: selectedVisibility == 'private' ? Colors.white : const Color(0xFF4B5563),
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
                    const Text('Visible to everyone in Explore shop', style: TextStyle(fontSize: 10, color: Color(0xFF9CA3AF))),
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
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 0,
                            ),
                            onPressed: () => Navigator.pop(modalCtx),
                            child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF8B5CF6),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              elevation: 0,
                            ),
                            onPressed: () async {
                              final title = titleCtrl.text.trim();
                              if (title.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Please enter a title'), backgroundColor: Colors.orange),
                                );
                                return;
                              }

                              // Map UI type to documented API type
                              String apiType = 'product';
                              if (selectedUiType == 'class') {
                                apiType = 'workshop';
                              } else if (selectedUiType == 'session') {
                                apiType = 'event';
                              } else {
                                apiType = 'product';
                              }

                              String finalImagePath = imageCtrl.text.trim();
                              if (selectedImageFile != null && (!finalImagePath.startsWith('/uploads') && !finalImagePath.startsWith('http'))) {
                                final uploaded = await ShopService().uploadImage(selectedImageFile!);
                                if (uploaded != null && uploaded.isNotEmpty) {
                                  finalImagePath = uploaded;
                                }
                              }

                              // Filter out local device paths so local paths are never sent to MongoDB
                              if (finalImagePath.contains('/data/user/') || finalImagePath.contains('/cache/') || finalImagePath.contains('/picker/')) {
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
                                'price': double.tryParse(priceCtrl.text.trim()) ?? 0.0,
                                'stock': int.tryParse(stockCtrl.text.trim()) ?? 0,
                                'tags': parsedTags,
                                'visibility': selectedVisibility,
                                if (finalImagePath.isNotEmpty) 'image': finalImagePath,
                              };

                              Navigator.pop(modalCtx);

                              try {
                                if (isEditing) {
                                  await controller.updateItem(existingItem.id, bodyData);
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Shop item updated successfully'), backgroundColor: Color(0xFF16A34A)),
                                    );
                                  }
                                } else {
                                  await controller.addItem(bodyData);
                                  if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Shop item created successfully'), backgroundColor: Color(0xFF16A34A)),
                                    );
                                  }
                                }
                              } catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
                                  );
                                }
                              }
                            },
                            child: Text(isEditing ? 'Update Item' : 'Add Item', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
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
            color: isSelected ? const Color(0xFFA855F7) : const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 18, color: isSelected ? Colors.white : const Color(0xFF4B5563)),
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

