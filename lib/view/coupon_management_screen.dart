import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controller/coupon_controller.dart';
import '../model/coupon_model.dart';

class AdminCouponManagementScreen extends StatefulWidget {
  final int initialView; // 0: Coupons, 1: Usage Logs
  const AdminCouponManagementScreen({super.key, this.initialView = 0});

  @override
  State<AdminCouponManagementScreen> createState() =>
      _AdminCouponManagementScreenState();
}

class _AdminCouponManagementScreenState
    extends State<AdminCouponManagementScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final controller = context.read<CouponController>();
      if (widget.initialView != 0) {
        controller.setSelectedView(widget.initialView);
      }
      controller.fetchCoupons();
      controller.fetchUsageLogs();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CouponController>(
      builder: (context, controller, child) {
        return Scaffold(
          backgroundColor: const Color(0xFF8947C5),
          appBar: AppBar(
            backgroundColor: const Color(0xFF8947C5),
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white),
                onPressed: () {
                  if (controller.selectedView == 0) {
                    controller.fetchCoupons();
                  } else {
                    controller.fetchUsageLogs();
                  }
                },
              ),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top White Header Card
                  _buildHeaderCard(context, controller),
                  const SizedBox(height: 12),

                  // Segmented Tab Bar for Manage Coupons & Usage Logs
                  _buildSegmentedTabBar(context, controller),
                  const SizedBox(height: 12),

                  if (controller.selectedView == 0) ...[
                    // Filter Chips Bar Card
                    _buildFilterChipsCard(context, controller),
                    const SizedBox(height: 12),

                    // Main Coupons List Container
                    _buildCouponsContainer(context, controller),
                  ] else ...[
                    // Usage Logs Container
                    _buildUsageLogsContainer(context, controller),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ------------------- HEADER CARD -------------------
  Widget _buildHeaderCard(BuildContext context, CouponController controller) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;

          final titleSection = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                controller.selectedView == 0
                    ? 'Coupon Management'
                    : 'Coupon Usage Logs',
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                controller.selectedView == 0
                    ? 'Create and manage discount coupons'
                    : 'View coupon redemption history & usage',
                style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
              ),
            ],
          );

          final actionButtons = Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.end,
            children: [
              if (controller.selectedView == 0) ...[
                // + Create (Discount) Button
                ElevatedButton(
                  onPressed: () => _openCreateDiscountCouponDialog(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE82EA5),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Create',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),

                // + Free Trial Button
                ElevatedButton(
                  onPressed: () => _openCreateFreeTrialCouponDialog(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00C853),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Free Trial',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),

                // + Extra Days Button
                ElevatedButton(
                  onPressed: () => _openCreateExtraDaysCouponDialog(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0288D1),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Extra Days',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                ),
              ],
            ],
          );

          if (isMobile) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                titleSection,
                const SizedBox(height: 12),
                actionButtons,
              ],
            );
          } else {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: titleSection),
                actionButtons,
              ],
            );
          }
        },
      ),
    );
  }

  // ------------------- SEGMENTED TAB BAR -------------------
  Widget _buildSegmentedTabBar(
    BuildContext context,
    CouponController controller,
  ) {
    final isCoupons = controller.selectedView == 0;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          // Tab 1: Manage Coupons
          Expanded(
            child: GestureDetector(
              onTap: () => controller.setSelectedView(0),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: isCoupons ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: isCoupons
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : [],
                ),
                child: Text(
                  'Manage Coupons',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: isCoupons ? const Color(0xFF8947C5) : Colors.white,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),

          // Tab 2: Usage Logs
          Expanded(
            child: GestureDetector(
              onTap: () => controller.setSelectedView(1),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: !isCoupons ? Colors.white : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: !isCoupons
                      ? [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : [],
                ),
                child: Text(
                  'Usage Logs',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: !isCoupons ? const Color(0xFF8947C5) : Colors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------- FILTER CHIPS CARD -------------------
  Widget _buildFilterChipsCard(
    BuildContext context,
    CouponController controller,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category Filter Chips Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildCategoryChip(controller, 'All'),
                const SizedBox(width: 8),
                _buildCategoryChip(controller, 'Discount Coupons'),
                const SizedBox(width: 8),
                _buildCategoryChip(controller, 'Free Trial Coupons'),
                const SizedBox(width: 8),
                _buildCategoryChip(controller, 'Extra Days Coupons'),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Status Filter Chips Row
          Row(
            children: [
              _buildStatusChip(controller, 'Active'),
              const SizedBox(width: 8),
              _buildStatusChip(controller, 'Expired'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryChip(CouponController controller, String label) {
    final isSelected = controller.selectedCategory == label;
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          color: isSelected ? const Color(0xFFC97A14) : const Color(0xFF475569),
        ),
      ),
      selected: isSelected,
      selectedColor: const Color(0xFFFFECC8),
      backgroundColor: const Color(0xFFF1F5F9),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onSelected: (_) => controller.setSelectedCategory(label),
    );
  }

  Widget _buildStatusChip(CouponController controller, String label) {
    final isSelected = controller.selectedStatus == label;
    final isGreen = label == 'Active';

    final activeBg = isGreen
        ? const Color(0xFFDCFCE7)
        : const Color(0xFFFEE2E2);
    final activeText = isGreen
        ? const Color(0xFF15803D)
        : const Color(0xFFB91C1C);

    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
          color: isSelected ? activeText : const Color(0xFF64748B),
        ),
      ),
      selected: isSelected,
      selectedColor: activeBg,
      backgroundColor: const Color(0xFFF1F5F9),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onSelected: (_) => controller.setSelectedStatus(label),
    );
  }

  // ------------------- COUPONS CONTAINER -------------------
  Widget _buildCouponsContainer(
    BuildContext context,
    CouponController controller,
  ) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 400),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: controller.isLoading
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(color: Color(0xFF8947C5)),
              ),
            )
          : controller.filteredCoupons.isEmpty
          ? _buildEmptyState(
              icon: Icons.local_offer_outlined,
              title: 'No Coupons Found',
              subtitle:
                  'No coupons match the selected filter category or status.',
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                // Responsive Grid calculation: 2 boxes per row on mobile!
                double width = constraints.maxWidth;
                int crossAxisCount = 2;
                if (width >= 1050) {
                  crossAxisCount = 4;
                } else if (width >= 700) {
                  crossAxisCount = 3;
                }

                double aspectRatio = 0.72;
                if (width < 380) {
                  aspectRatio = 0.68;
                } else if (width < 450) {
                  aspectRatio = 0.71;
                } else if (width < 600) {
                  aspectRatio = 0.74;
                } else if (width >= 1050) {
                  aspectRatio = 0.85;
                } else {
                  aspectRatio = 0.78;
                }

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    childAspectRatio: aspectRatio,
                  ),
                  itemCount: controller.filteredCoupons.length,
                  itemBuilder: (context, index) {
                    final coupon = controller.filteredCoupons[index];
                    return _buildCouponCard(context, controller, coupon);
                  },
                );
              },
            ),
    );
  }

  // ------------------- SINGLE COUPON CARD -------------------
  Widget _buildCouponCard(
    BuildContext context,
    CouponController controller,
    Coupon coupon,
  ) {
    final bool isLive = controller.isCouponLive(coupon);

    // Category Theme Colors according to action button colors
    Color categoryColor = const Color(0xFFE82EA5); // Discount (Pink/Magenta)
    Color categoryLightBg = const Color(0xFFFDF2F8);
    if (coupon.isFreeTrial) {
      categoryColor = const Color(0xFF00C853); // Free Trial (Green)
      categoryLightBg = const Color(0xFFE8F5E9);
    } else if (coupon.isExtraDays) {
      categoryColor = const Color(0xFF0288D1); // Extra Days (Cyan/Sky Blue)
      categoryLightBg = const Color(0xFFE1F5FE);
    }

    final borderColor = isLive ? categoryColor : const Color(0xFFE2E8F0);
    final cardBg = isLive ? Colors.white : const Color(0xFFF8FAFC);

    // Icon logic
    IconData typeIcon = Icons.local_offer_outlined;
    if (coupon.isFreeTrial) {
      typeIcon = Icons.card_giftcard_rounded;
    } else if (coupon.isExtraDays) {
      typeIcon = Icons.calendar_today_rounded;
    }

    // Category Label
    String categoryTag = 'Discount';
    if (coupon.isFreeTrial) {
      categoryTag = 'Free Trial';
    } else if (coupon.isExtraDays) {
      categoryTag = 'Extra Days';
    }

    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: borderColor, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Top Header Bar inside Card
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Circular icon
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: isLive
                        ? categoryLightBg
                        : const Color(0xFFF1F5F9),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    typeIcon,
                    size: 16,
                    color: isLive
                        ? categoryColor
                        : const Color(0xFF94A3B8),
                  ),
                ),
                const Spacer(),
                // Live / Expired Pill Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isLive
                        ? const Color(0xFFDCFCE7)
                        : const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isLive
                              ? const Color(0xFF16A34A)
                              : const Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isLive ? 'Live' : 'Expired',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isLive
                              ? const Color(0xFF15803D)
                              : const Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Coupon Code & Tag
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    coupon.code,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    categoryTag,
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Dashed Divider Line
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: List.generate(
                20,
                (i) => Expanded(
                  child: Container(
                    height: 1,
                    color: i % 2 == 0
                        ? const Color(0xFFCBD5E1)
                        : Colors.transparent,
                  ),
                ),
              ),
            ),
          ),

          // Main Hero Center Content
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (coupon.isFreeTrial) ...[
                  Text(
                    coupon.freeTrialDays > 0
                        ? '${coupon.freeTrialDays}'
                        : (coupon.discountValue > 0
                            ? '${coupon.discountValue.toInt()}'
                            : (RegExp(r'\d+').firstMatch(coupon.description)?.group(0) ?? '3')),
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: isLive
                          ? categoryColor
                          : const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'DAYS FREE TRIAL',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      color: isLive
                          ? categoryColor
                          : const Color(0xFF94A3B8),
                    ),
                  ),
                ] else if (coupon.isExtraDays) ...[
                  Text(
                    '+${coupon.extraDays > 0 ? coupon.extraDays : (coupon.discountValue > 0 ? coupon.discountValue.toInt() : (RegExp(r'\d+').firstMatch(coupon.description)?.group(0) ?? '1'))}',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: isLive
                          ? categoryColor
                          : const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'DAYS ADDED',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      color: isLive
                          ? categoryColor
                          : const Color(0xFF94A3B8),
                    ),
                  ),
                ] else ...[
                  Text(
                    '${coupon.discountValue.toInt()}%',
                    style: TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.w900,
                      color: isLive
                          ? categoryColor
                          : const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'OFF',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.5,
                      color: isLive
                          ? categoryColor.withOpacity(0.8)
                          : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ],
            ),
          ),

          // Bottom Metadata row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  coupon.maxUses > 0
                      ? '${coupon.usedCount}/${coupon.maxUses} used'
                      : 'Unlimited',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF94A3B8),
                  ),
                ),
                Text(
                  coupon.endDate.isNotEmpty
                      ? 'till ${_formatDate(coupon.endDate)}'
                      : 'No expiry',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 6),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),

          // Bottom Actions Row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                // Toggle Status Button
                IconButton(
                  icon: Icon(
                    isLive ? Icons.check : Icons.close,
                    size: 16,
                    color: isLive
                        ? const Color(0xFF16A34A)
                        : const Color(0xFF94A3B8),
                  ),
                  onPressed: () async {
                    final updated = await controller.toggleCouponStatus(coupon);
                    if (context.mounted) {
                      _showSnackBar(
                        context,
                        updated
                            ? 'Coupon status updated!'
                            : 'Failed to update coupon',
                      );
                    }
                  },
                  tooltip: isLive ? 'Deactivate' : 'Activate',
                ),

                // Edit Button
                IconButton(
                  icon: const Icon(
                    Icons.edit_outlined,
                    size: 16,
                    color: Color(0xFF64748B),
                  ),
                  onPressed: () => _openEditCouponDialog(context, coupon),
                  tooltip: 'Edit Coupon',
                ),

                // Delete Button
                IconButton(
                  icon: const Icon(
                    Icons.delete_outline_rounded,
                    size: 16,
                    color: Colors.redAccent,
                  ),
                  onPressed: () => _confirmDeleteCoupon(context, coupon),
                  tooltip: 'Delete Coupon',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------- USAGE LOGS CONTAINER -------------------
  Widget _buildUsageLogsContainer(
    BuildContext context,
    CouponController controller,
  ) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 400),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filter Tabs for Logs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildLogTypeChip(
                    controller, 'all', 'All (${controller.allLogsCount})'),
                const SizedBox(width: 8),
                _buildLogTypeChip(controller, 'discount',
                    'Discount (${controller.discountLogsCount})'),
                const SizedBox(width: 8),
                _buildLogTypeChip(controller, 'free_trial',
                    'Free Trial (${controller.freeTrialLogsCount})'),
                const SizedBox(width: 8),
                _buildLogTypeChip(controller, 'extra_days',
                    'Extra Days (${controller.extraDaysLogsCount})'),
              ],
            ),
          ),
          const SizedBox(height: 16),

          if (controller.isLogLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(color: Color(0xFF8947C5)),
              ),
            )
          else if (controller.filteredUsageLogs.isEmpty)
            _buildEmptyState(
              icon: Icons.history_rounded,
              title: 'No Usage Logs',
              subtitle: 'No usage records found for the selected filter.',
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: controller.filteredUsageLogs.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final log = controller.filteredUsageLogs[index];
                return _buildLogCard(log);
              },
            ),
        ],
      ),
    );
  }

  Widget _buildLogTypeChip(
    CouponController controller,
    String typeValue,
    String label,
  ) {
    final isSelected = controller.selectedLogType == typeValue;
    return ChoiceChip(
      avatar: isSelected
          ? const Icon(Icons.check, size: 14, color: Colors.white)
          : null,
      label: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
          color: isSelected ? Colors.white : const Color(0xFF475569),
        ),
      ),
      selected: isSelected,
      selectedColor: const Color(0xFF8947C5),
      backgroundColor: const Color(0xFFF1F5F9),
      side: BorderSide.none,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      onSelected: (_) => controller.setSelectedLogType(typeValue),
    );
  }

  Widget _buildLogCard(CouponUsageLog log) {
    final controller = Provider.of<CouponController>(context, listen: false);
    final normalizedType = controller.normalizeCouponType(log.type);

    String typeTag = 'Discount';
    Color tagBg = const Color(0xFFF3E8FF);
    Color tagText = const Color(0xFF7E22CE);

    if (normalizedType == 'free_trial') {
      typeTag = 'Free Trial';
      tagBg = const Color(0xFFDCFCE7);
      tagText = const Color(0xFF16A34A);
    } else if (normalizedType == 'extra_days') {
      typeTag = 'Extra Days';
      tagBg = const Color(0xFFDBEAFE);
      tagText = const Color(0xFF2563EB);
    }

    final userNameDisplay = log.userName.isNotEmpty
        ? log.userName
        : (log.userId.isNotEmpty ? 'User ${log.userId}' : 'User');
    final userEmailDisplay = log.userEmail.isNotEmpty ? ' (${log.userEmail})' : '';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left Ticket Icon Container (Matching Image 1 & 2)
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF3E8FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.confirmation_number_outlined,
              color: Color(0xFF8947C5),
              size: 22,
            ),
          ),
          const SizedBox(width: 14),

          // Main Log Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Coupon Code + Type Badge
                Row(
                  children: [
                    Text(
                      log.couponCode,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: tagBg,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        typeTag,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: tagText,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (log.value > 0)
                      Text(
                        '${log.value.toInt()}${normalizedType == 'discount' ? '%' : ' Days'}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF8947C5),
                        ),
                      ),
                  ],
                ),
                if (log.description.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    log.description,
                    style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                  ),
                ],
                const SizedBox(height: 10),

                // User Row (Person Icon + Name + Email)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.person_outline_rounded,
                      size: 16,
                      color: Color(0xFF8947C5),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: userNameDisplay,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF334155),
                              ),
                            ),
                            if (userEmailDisplay.isNotEmpty)
                              TextSpan(
                                text: userEmailDisplay,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),

                // Plan Row (Assignment/Plan Icon + Plan Name + Status)
                if (log.planName.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.assignment_outlined,
                        size: 16,
                        color: Color(0xFF8947C5),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${log.planName}${log.planStatus.isNotEmpty ? ' - ${log.planStatus}' : ''}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF475569),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],

                // Date & Time Row (Clock Icon + Date String)
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.access_time_rounded,
                      size: 16,
                      color: Color(0xFF8947C5),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _formatDateTime(log.usedAt),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ------------------- CREATE DISCOUNT DIALOG -------------------
  void _openCreateDiscountCouponDialog(BuildContext context) {
    final codeCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final discountValCtrl = TextEditingController();
    final maxDiscountCtrl = TextEditingController(text: '5000');
    final minOrderCtrl = TextEditingController(text: '0');
    final maxUsesCtrl = TextEditingController();
    final maxUsesPerUserCtrl = TextEditingController(text: '1');
    final startDateCtrl = TextEditingController(text: _todayString());
    final endDateCtrl = TextEditingController();

    String discountType = 'percentage';

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Create Coupon',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              content: SingleChildScrollView(
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.9,
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTextField(
                        'Coupon Code *',
                        codeCtrl,
                        'e.g., SUMMER20',
                      ),
                      const SizedBox(height: 10),
                      _buildTextField('Description', descCtrl, 'e.g., 80% off'),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Discount Type *',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF475569),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                DropdownButtonFormField<String>(
                                  value: discountType,
                                  isExpanded: true,
                                  decoration: _inputDecoration(''),
                                  items: const [
                                    DropdownMenuItem(
                                      value: 'percentage',
                                      child: Text(
                                        'Percentage',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(fontSize: 12),
                                      ),
                                    ),
                                    DropdownMenuItem(
                                      value: 'fixed',
                                      child: Text(
                                        'Fixed',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(fontSize: 12),
                                      ),
                                    ),
                                  ],
                                  onChanged: (val) {
                                    if (val != null) {
                                      setDialogState(() => discountType = val);
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildTextField(
                              'Discount Value *',
                              discountValCtrl,
                              'e.g., 80',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _buildTextField(
                        'Max Discount Amount (₹)',
                        maxDiscountCtrl,
                        'e.g., 1000',
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              'Min Order Amount (₹)',
                              minOrderCtrl,
                              '0',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildTextField(
                              'Max Uses (Total)',
                              maxUsesCtrl,
                              'Leave empty for unlimited',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      _buildTextField(
                        'Max Uses Per User *',
                        maxUsesPerUserCtrl,
                        '1',
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDateField(
                              context,
                              'Start Date *',
                              startDateCtrl,
                              setDialogState,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildDateField(
                              context,
                              'End Date *',
                              endDateCtrl,
                              setDialogState,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Color(0xFF64748B)),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFD81B60),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () async {
                    if (codeCtrl.text.trim().isEmpty ||
                        discountValCtrl.text.trim().isEmpty ||
                        endDateCtrl.text.trim().isEmpty) {
                      _showSnackBar(ctx, 'Please fill all required fields (*)');
                      return;
                    }

                    final discVal = double.tryParse(discountValCtrl.text.trim()) ?? 0.0;
                    if (discVal < 0) {
                      _showSnackBar(ctx, 'Discount value cannot be negative');
                      return;
                    }

                    if (discountType == 'percentage' && discVal > 100) {
                      _showSnackBar(ctx, 'Discount percentage cannot be more than 100%');
                      return;
                    }

                    final payload = {
                      'code': codeCtrl.text.trim().toUpperCase(),
                      'description': descCtrl.text.trim(),
                      'discountType': discountType,
                      'discountValue':
                          double.tryParse(discountValCtrl.text) ?? 0,
                      'maxDiscountAmount':
                          double.tryParse(maxDiscountCtrl.text) ?? 0,
                      'minOrderAmount': double.tryParse(minOrderCtrl.text) ?? 0,
                      'maxUses': maxUsesCtrl.text.trim().isEmpty
                          ? 0
                          : (int.tryParse(maxUsesCtrl.text.trim()) ?? 0),
                      'maxUsesPerUser':
                          int.tryParse(maxUsesPerUserCtrl.text) ?? 1,
                      'startDate': startDateCtrl.text.trim(),
                      'endDate': endDateCtrl.text.trim(),
                      'isActive': true,
                      'isFreeTrial': false,
                      'isExtraDays': false,
                    };

                    Navigator.pop(ctx);
                    final success = await context
                        .read<CouponController>()
                        .createCoupon(payload);
                    if (context.mounted) {
                      _showSnackBar(
                        context,
                        success
                            ? 'Discount Coupon created successfully!'
                            : 'Failed to create coupon',
                      );
                    }
                  },
                  child: const Text('Create Coupon'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ------------------- CREATE FREE TRIAL DIALOG -------------------
  void _openCreateFreeTrialCouponDialog(BuildContext context) {
    final codeCtrl = TextEditingController(text: 'FREE3');
    final descCtrl = TextEditingController(text: '3 days free trial');
    final daysCtrl = TextEditingController(text: '3');
    final maxUsesCtrl = TextEditingController();
    final maxUsesPerUserCtrl = TextEditingController(text: '1');
    final startDateCtrl = TextEditingController(text: _todayString());
    final endDateCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Create Free Trial Coupon',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              content: SingleChildScrollView(
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.9,
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTextField('Coupon Code *', codeCtrl, 'e.g., FREE3'),
                      const SizedBox(height: 10),
                      _buildTextField(
                        'Description',
                        descCtrl,
                        'e.g., 3 days free trial',
                      ),
                      const SizedBox(height: 10),
                      _buildTextField('Free Trial Days *', daysCtrl, 'e.g., 3'),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              'Max Uses (Total)',
                              maxUsesCtrl,
                              'Leave empty for unlimited',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildTextField(
                              'Max Uses Per User *',
                              maxUsesPerUserCtrl,
                              '1',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDateField(
                              context,
                              'Start Date *',
                              startDateCtrl,
                              setDialogState,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildDateField(
                              context,
                              'End Date *',
                              endDateCtrl,
                              setDialogState,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Color(0xFF64748B)),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF00C853),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () async {
                    if (codeCtrl.text.trim().isEmpty ||
                        endDateCtrl.text.trim().isEmpty) {
                      _showSnackBar(ctx, 'Please fill all required fields (*)');
                      return;
                    }

                    final freeDays = int.tryParse(daysCtrl.text.trim()) ?? 0;
                    final payload = {
                      'code': codeCtrl.text.trim().toUpperCase(),
                      'description': descCtrl.text.trim().isNotEmpty
                          ? descCtrl.text.trim()
                          : '$freeDays days free trial',
                      'discountType': 'percentage',
                      'discountValue': 0,
                      'maxDiscountAmount': 0,
                      'minOrderAmount': 0,
                      'maxUses': maxUsesCtrl.text.trim().isEmpty
                          ? 0
                          : (int.tryParse(maxUsesCtrl.text.trim()) ?? 0),
                      'maxUsesPerUser':
                          int.tryParse(maxUsesPerUserCtrl.text) ?? 1,
                      'startDate': startDateCtrl.text.trim(),
                      'endDate': endDateCtrl.text.trim(),
                      'isActive': true,
                      'isFreeTrial': true,
                      'isExtraDays': false,
                      'freeTrialDays': freeDays,
                    };

                    Navigator.pop(ctx);
                    final success = await context
                        .read<CouponController>()
                        .createCoupon(payload);
                    if (context.mounted) {
                      _showSnackBar(
                        context,
                        success
                            ? 'Free Trial Coupon created successfully!'
                            : 'Failed to create coupon',
                      );
                    }
                  },
                  child: const Text('Create Free Trial Coupon'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ------------------- CREATE EXTRA DAYS DIALOG -------------------
  void _openCreateExtraDaysCouponDialog(BuildContext context) {
    final codeCtrl = TextEditingController(text: 'EXTRA2');
    final descCtrl = TextEditingController(text: '2 extra days');
    final extraDaysCtrl = TextEditingController(text: '2');
    final maxUsesCtrl = TextEditingController();
    final maxUsesPerUserCtrl = TextEditingController(text: '1');
    final startDateCtrl = TextEditingController(text: _todayString());
    final endDateCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: const Text(
                'Create Extra Days Coupon',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              content: SingleChildScrollView(
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.9,
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTextField(
                        'Coupon Code *',
                        codeCtrl,
                        'e.g., EXTRADAYS7',
                      ),
                      const SizedBox(height: 10),
                      _buildTextField(
                        'Description',
                        descCtrl,
                        'e.g., Add 7 days to your subscription',
                      ),
                      const SizedBox(height: 10),
                      _buildTextField('Extra Days *', extraDaysCtrl, 'e.g., 7'),
                      const Text(
                        'Number of days to add to current subscription',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              'Max Uses (Total)',
                              maxUsesCtrl,
                              'Leave empty for unlimited',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildTextField(
                              'Max Uses Per User *',
                              maxUsesPerUserCtrl,
                              '1',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDateField(
                              context,
                              'Start Date *',
                              startDateCtrl,
                              setDialogState,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildDateField(
                              context,
                              'End Date *',
                              endDateCtrl,
                              setDialogState,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Color(0xFF64748B)),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0288D1),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () async {
                    if (codeCtrl.text.trim().isEmpty ||
                        endDateCtrl.text.trim().isEmpty) {
                      _showSnackBar(ctx, 'Please fill all required fields (*)');
                      return;
                    }

                    final addedDays =
                        int.tryParse(extraDaysCtrl.text.trim()) ?? 0;
                    final payload = {
                      'code': codeCtrl.text.trim().toUpperCase(),
                      'description': descCtrl.text.trim().isNotEmpty
                          ? descCtrl.text.trim()
                          : '$addedDays extra days',
                      'discountType': 'percentage',
                      'discountValue': 0,
                      'maxDiscountAmount': 0,
                      'minOrderAmount': 0,
                      'maxUses': maxUsesCtrl.text.trim().isEmpty
                          ? 0
                          : (int.tryParse(maxUsesCtrl.text.trim()) ?? 0),
                      'maxUsesPerUser':
                          int.tryParse(maxUsesPerUserCtrl.text) ?? 1,
                      'startDate': startDateCtrl.text.trim(),
                      'endDate': endDateCtrl.text.trim(),
                      'isActive': true,
                      'isFreeTrial': false,
                      'isExtraDays': true,
                      'extraDays': addedDays,
                      'freeTrialDays': 0,
                    };

                    Navigator.pop(ctx);
                    final success = await context
                        .read<CouponController>()
                        .createCoupon(payload);
                    if (context.mounted) {
                      _showSnackBar(
                        context,
                        success
                            ? 'Extra Days Coupon created successfully!'
                            : 'Failed to create coupon',
                      );
                    }
                  },
                  child: const Text('Create Extra Days Coupon'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ------------------- EDIT COUPON DIALOG -------------------
  void _openEditCouponDialog(BuildContext context, Coupon coupon) {
    final codeCtrl = TextEditingController(text: coupon.code);
    final descCtrl = TextEditingController(text: coupon.description);
    final discountValCtrl = TextEditingController(
      text: coupon.discountValue.toString(),
    );
    final maxDiscountCtrl = TextEditingController(
      text: coupon.maxDiscountAmount.toString(),
    );
    final minOrderCtrl = TextEditingController(
      text: coupon.minOrderAmount.toString(),
    );
    final maxUsesCtrl = TextEditingController(text: coupon.maxUses.toString());
    final maxUsesPerUserCtrl = TextEditingController(
      text: coupon.maxUsesPerUser.toString(),
    );
    final startDateCtrl = TextEditingController(text: coupon.startDate);
    final endDateCtrl = TextEditingController(text: coupon.endDate);

    String discountType = coupon.discountType;
    bool isActive = coupon.isActive;

    showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                'Edit Coupon (${coupon.code})',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              content: SingleChildScrollView(
                child: Container(
                  width: MediaQuery.of(context).size.width * 0.9,
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildTextField(
                        'Coupon Code *',
                        codeCtrl,
                        'e.g., SUMMER20',
                      ),
                      const SizedBox(height: 10),
                      _buildTextField('Description', descCtrl, ''),
                      const SizedBox(height: 10),
                      if (!coupon.isFreeTrial && !coupon.isExtraDays) ...[
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'Discount Type *',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  DropdownButtonFormField<String>(
                                    value: discountType,
                                    isExpanded: true,
                                    decoration: _inputDecoration(''),
                                    items: const [
                                      DropdownMenuItem(
                                        value: 'percentage',
                                        child: Text(
                                          'Percentage',
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(fontSize: 12),
                                        ),
                                      ),
                                      DropdownMenuItem(
                                        value: 'fixed',
                                        child: Text(
                                          'Fixed',
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(fontSize: 12),
                                        ),
                                      ),
                                    ],
                                    onChanged: (val) {
                                      if (val != null) {
                                        setDialogState(
                                          () => discountType = val,
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _buildTextField(
                                'Discount Value *',
                                discountValCtrl,
                                'e.g., 35',
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        _buildTextField(
                          'Max Discount Amount (₹)',
                          maxDiscountCtrl,
                          'e.g., 12000',
                        ),
                        const SizedBox(height: 10),
                        _buildTextField(
                          'Min Order Amount (₹)',
                          minOrderCtrl,
                          'e.g., 15000',
                        ),
                        const SizedBox(height: 10),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: _buildTextField(
                              'Max Uses (Total)',
                              maxUsesCtrl,
                              '',
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildTextField(
                              'Max Uses Per User *',
                              maxUsesPerUserCtrl,
                              '',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDateField(
                              context,
                              'Start Date *',
                              startDateCtrl,
                              setDialogState,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildDateField(
                              context,
                              'End Date *',
                              endDateCtrl,
                              setDialogState,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SwitchListTile(
                        title: const Text(
                          'Is Active',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        value: isActive,
                        activeColor: const Color(0xFF8947C5),
                        onChanged: (val) =>
                            setDialogState(() => isActive = val),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Color(0xFF64748B)),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF8947C5),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () async {
                    final payload = {
                      'code': codeCtrl.text.trim().toUpperCase(),
                      'description': descCtrl.text.trim(),
                      'discountType': discountType,
                      'discountValue':
                          double.tryParse(discountValCtrl.text) ?? 0,
                      'maxDiscountAmount':
                          double.tryParse(maxDiscountCtrl.text) ?? 0,
                      'minOrderAmount': double.tryParse(minOrderCtrl.text) ?? 0,
                      'maxUses': maxUsesCtrl.text.trim().isEmpty
                          ? 0
                          : (int.tryParse(maxUsesCtrl.text.trim()) ?? 0),
                      'maxUsesPerUser':
                          int.tryParse(maxUsesPerUserCtrl.text) ?? 1,
                      'startDate': startDateCtrl.text.trim(),
                      'endDate': endDateCtrl.text.trim(),
                      'isActive': isActive,
                      'isFreeTrial': coupon.isFreeTrial,
                      'isExtraDays': coupon.isExtraDays,
                    };

                    Navigator.pop(ctx);
                    final success = await context
                        .read<CouponController>()
                        .updateCoupon(coupon.id, payload);
                    if (context.mounted) {
                      _showSnackBar(
                        context,
                        success
                            ? 'Coupon updated successfully!'
                            : 'Failed to update coupon',
                      );
                    }
                  },
                  child: const Text('Save Changes'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // ------------------- DELETE CONFIRMATION DIALOG -------------------
  void _confirmDeleteCoupon(BuildContext context, Coupon coupon) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Coupon'),
        content: Text(
          'Are you sure you want to delete coupon code "${coupon.code}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Color(0xFF64748B)),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await context
                  .read<CouponController>()
                  .deleteCoupon(coupon.id);
              if (context.mounted) {
                _showSnackBar(
                  context,
                  success
                      ? 'Coupon deleted successfully'
                      : 'Failed to delete coupon',
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  // ------------------- HELPER WIDGETS & METHODS -------------------
  Widget _buildTextField(
    String label,
    TextEditingController controller,
    String placeholder,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Color(0xFF475569),
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          decoration: _inputDecoration(placeholder),
          style: const TextStyle(fontSize: 13),
        ),
      ],
    );
  }

  Widget _buildDateField(
    BuildContext context,
    String label,
    TextEditingController controller,
    StateSetter setDialogState,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Color(0xFF475569),
          ),
        ),
        const SizedBox(height: 4),
        TextField(
          controller: controller,
          readOnly: true,
          decoration: _inputDecoration('dd-mm-yyyy').copyWith(
            suffixIcon: const Icon(
              Icons.calendar_today_outlined,
              size: 18,
              color: Color(0xFF64748B),
            ),
          ),
          style: const TextStyle(fontSize: 13),
          onTap: () async {
            DateTime initial = DateTime.now();
            if (controller.text.isNotEmpty) {
              try {
                initial = DateTime.parse(controller.text);
              } catch (_) {}
            }

            final picked = await showDatePicker(
              context: context,
              initialDate: initial,
              firstDate: DateTime(2024),
              lastDate: DateTime(2030),
            );

            if (picked != null) {
              final formatted =
                  "${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}";
              setDialogState(() {
                controller.text = formatted;
              });
            }
          },
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String placeholder) {
    return InputDecoration(
      hintText: placeholder,
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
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
        borderSide: const BorderSide(color: Color(0xFF8947C5), width: 1.5),
      ),
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          children: [
            Icon(icon, size: 48, color: const Color(0xFFCBD5E1)),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF475569),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
            ),
          ],
        ),
      ),
    );
  }

  String _todayString() {
    final now = DateTime.now();
    return "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }

  String _formatDate(String isoStr) {
    try {
      final dt = DateTime.parse(isoStr);
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return "${months[dt.month - 1]} ${dt.day}, ${dt.year}";
    } catch (_) {
      return isoStr;
    }
  }

  String _formatDateTime(String isoStr) {
    try {
      final dt = DateTime.parse(isoStr);
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
      final ampm = dt.hour >= 12 ? 'PM' : 'AM';
      final minStr = dt.minute.toString().padLeft(2, '0');
      return "${months[dt.month - 1]} ${dt.day}, ${dt.year}, ${hour.toString().padLeft(2, '0')}:$minStr $ampm";
    } catch (_) {
      return isoStr;
    }
  }

  void _showSnackBar(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
    );
  }
}
