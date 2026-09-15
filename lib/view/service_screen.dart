import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:salon_app/controller/auth_controller.dart';
import 'package:salon_app/controller/service_controller.dart';
import 'package:salon_app/model/service_model.dart';
import 'package:salon_app/utils/permission_guard.dart';
import 'package:salon_app/view/add_service.dart';
import 'package:salon_app/widgets/permission_dialogs.dart';

class ServicesProductScreen extends StatefulWidget {
  final int initialSelectedIndex;

  const ServicesProductScreen({super.key, this.initialSelectedIndex = 4});

  @override
  State<ServicesProductScreen> createState() => _ServiceScreenState();
}

class _ServiceScreenState extends State<ServicesProductScreen> {
  final ServicesProductsController _controller = ServicesProductsController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    _controller.fetchItems();

    _controller.addListener(() => setState(() {}));

    _searchController.addListener(() {
      _controller.onSearchChanged(_searchController.text);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _searchController.dispose();
    super.dispose();
  }

  // ── Colors ──────────────────────────────────────────────────────────────────
  static const Color bgColor = Color(0xFFAA55DD);
  static const Color cardBg = Color(0xFF7B2FBE);
  static const Color headerBg = Color(0xFF7B2FBE);
  static const Color serviceBadge = Color(0xFF2979FF);
  static const Color itemCardBg = Color(0xFF8B35CC);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            const SizedBox(height: 12),
            _buildCategoryChips(),
            const SizedBox(height: 12),
            Expanded(child: _buildItemList()),
          ],
        ),
      ),
    );
  }

  // ── Header Card ─────────────────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        color: headerBg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // AppBar row
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.of(context).maybePop(),
                child: const Icon(
                  Icons.arrow_back_ios,
                  color: Colors.white,
                  size: 22,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Services & Products',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              GestureDetector(
                onTap: () async {
                  final user = context.read<AuthController>().user;
                  if (user != null) {
                    final allowed = checkPermission(
                      context: context,
                      user: user,
                      permission: AppPermissions.canAddService,
                      deniedMessage: 'You do not have permission to add services',
                      disabledMessage: 'Adding services has been disabled',
                    );
                    if (!allowed) return;
                  }

                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AddServicesProductsScreen(),
                    ),
                  );
                  if (mounted) {
                    _controller.fetchItems();
                  }
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 22),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Search bar
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(30),
            ),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search services...',
                hintStyle: TextStyle(
                  color: Colors.white.withOpacity(0.6),
                  fontSize: 14,
                ),
                prefixIcon: Icon(
                  Icons.search,
                  color: Colors.white.withOpacity(0.6),
                  size: 18,
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Type filter chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ServiceTypeFilter.values.map((filter) {
                final isSelected = _controller.selectedTypeFilter == filter;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: GestureDetector(
                    onTap: () => _controller.selectTypeFilter(filter),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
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
                        _controller.typeFilterLabel(filter),
                        style: TextStyle(
                          color: isSelected ? cardBg : Colors.white,
                          fontSize: 13,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ── Category Chips ──────────────────────────────────────────────────────────
  Widget _buildCategoryChips() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _controller.categories.map((cat) {
            final isSelected = _controller.selectedCategory == cat;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: GestureDetector(
                onTap: () => _controller.selectCategory(cat),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? cardBg : Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    cat,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 13,
                      fontWeight: isSelected
                          ? FontWeight.w700
                          : FontWeight.w400,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  // ── Item List ───────────────────────────────────────────────────────────────
  Widget _buildItemList() {
    if (_controller.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.white),
      );
    }
    if (_controller.errorMessage != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _controller.errorMessage!,
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _controller.fetchItems,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }
    final items = _controller.filteredItems;
    if (items.isEmpty) {
      return Center(
        child: Text(
          'No items found',
          style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 15),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      itemCount: items.length,
      itemBuilder: (context, index) => _buildItemCard(items[index]),
    );
  }

  // ── Item Card ───────────────────────────────────────────────────────────────
  Widget _buildItemCard(ServiceProductItem item) {
    return GestureDetector(
      onTap: () async {
        final user = context.read<AuthController>().user;
        if (user != null) {
          final allowed = checkPermission(
            context: context,
            user: user,
            permission: AppPermissions.canAddService,
            deniedMessage: 'You do not have permission to edit services',
            disabledMessage: 'Editing services has been disabled',
          );
          if (!allowed) return;
        }

        await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddServicesProductsScreen(itemToEdit: item),
          ),
        );
        if (mounted) {
          _controller.fetchItems();
        }
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: itemCardBg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
        children: [
          // Image / Placeholder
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
            child: item.image != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(item.image!, fit: BoxFit.cover),
                  )
                : const Icon(
                    Icons.image_outlined,
                    color: Colors.white54,
                    size: 28,
                  ),
          ),
          const SizedBox(width: 14),

          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Name + badge
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: serviceBadge,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        item.typeLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Duration
                if (item.duration != null)
                  Row(
                    children: [
                      Icon(
                        Icons.access_time,
                        size: 13,
                        color: Colors.white.withOpacity(0.8),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${item.duration}m',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),

          // Price
          const SizedBox(width: 10),
          Text(
            '₹${item.price.toStringAsFixed(0)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    ),
  );
}
}
