import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../controller/auth_controller.dart';
import '../controller/subscription_plan_controller.dart';
import '../model/subscription_plan_model.dart';

class SubscriptionPlansScreen extends StatefulWidget {
  final bool isEmbedded;
  const SubscriptionPlansScreen({super.key, this.isEmbedded = false});

  @override
  State<SubscriptionPlansScreen> createState() => _SubscriptionPlansScreenState();
}

class _SubscriptionPlansScreenState extends State<SubscriptionPlansScreen> {
  final currencyFormatter = NumberFormat.currency(
    symbol: '₹',
    decimalDigits: 0,
    locale: 'en_IN',
  );

  String _formatCurrency(double val) {
    if (val <= 0) return '₹0';
    return currencyFormatter.format(val);
  }

  @override
  Widget build(BuildContext context) {
    AuthController? authController;
    try {
      authController = context.watch<AuthController>();
    } catch (_) {}

    final userRole = authController?.user?.role.toLowerCase().trim() ?? 'owner';
    final isAdmin = authController?.isAdmin == true || userRole == 'admin';

    return ChangeNotifierProvider(
      create: (_) => SubscriptionPlanController()..fetchPlans(),
      child: Consumer<SubscriptionPlanController>(
        builder: (context, controller, child) {
          Widget body = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Banner matching Screenshot 1
              _buildHeaderBanner(context, controller, isAdmin: isAdmin),
              const SizedBox(height: 16),

              // Plans Content
              if (controller.isLoading)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 60),
                  child: Center(child: CircularProgressIndicator(color: Colors.white)),
                )
              else if (controller.plans.isEmpty)
                Container(
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Text('No subscription plans available', style: TextStyle(fontSize: 15, color: Color(0xFF64748B))),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: controller.plans.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, index) {
                    return _buildPlanCard(context, controller, controller.plans[index], isAdmin: isAdmin);
                  },
                ),
            ],
          );

          if (widget.isEmbedded) {
            return body;
          }

          return Scaffold(
            backgroundColor: const Color(0xFF9333EA), // Purple theme background
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: body,
              ),
            ),
          );
        },
      ),
    );
  }

  // ── HEADER BANNER ──────────────────────────────────────────────────────────
  Widget _buildHeaderBanner(BuildContext context, SubscriptionPlanController controller, {required bool isAdmin}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF8B5CF6).withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (!widget.isEmbedded) ...[
            InkWell(
              onTap: () => Navigator.pop(context),
              borderRadius: BorderRadius.circular(20),
              child: const Padding(
                padding: EdgeInsets.all(4),
                child: Icon(Icons.arrow_back, size: 22, color: Colors.white),
              ),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  'Subscription Plans',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Manage subscription plans',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Refresh Plans',
            onPressed: () => controller.fetchPlans(),
          ),
          if (isAdmin) ...[
            ElevatedButton(
              onPressed: () async {
                final ok = await controller.seedPlans();
                if (context.mounted && ok) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Plans seeded successfully!'), backgroundColor: Color(0xFF16A34A)),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white.withOpacity(0.2),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: Colors.white.withOpacity(0.4)),
                ),
              ),
              child: const Text('Seed Plans', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
            const SizedBox(width: 8),
            ElevatedButton(
              onPressed: () => _showAddEditPlanDialog(context, controller),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF9333EA),
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text('Add Plan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
            ),
          ],
        ],
      ),
    );
  }

  // ── PLAN CARD MATCHING SCREENSHOT 1 ─────────────────────────────────────────
  Widget _buildPlanCard(
    BuildContext context,
    SubscriptionPlanController controller,
    SubscriptionPlan plan, {
    required bool isAdmin,
  }) {
    final durationText = '${plan.duration} Year${plan.duration > 1 ? 's' : ''} Subscription';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: Name + Duration (Left) & MRP + DiscountPrice (Right)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      durationText,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (plan.mrp > 0 && plan.mrp > plan.discountPrice)
                    Text(
                      _formatCurrency(plan.mrp),
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF94A3B8),
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                  Text(
                    _formatCurrency(plan.discountPrice),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF9333EA),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Features
          if (plan.features.isNotEmpty) ...[
            Text(
              plan.features,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF334155),
                height: 1.3,
              ),
            ),
            const SizedBox(height: 4),
          ],

          // Description
          if (plan.description.isNotEmpty) ...[
            Text(
              plan.description,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF64748B),
                height: 1.3,
              ),
            ),
            const SizedBox(height: 10),
          ],

          // Bonus Badges (e.g. +7 days free, +1 months free)
          if (plan.bonusDays > 0 || plan.bonusMonths > 0) ...[
            Row(
              children: [
                if (plan.bonusDays > 0) ...[
                  _buildBonusBadge('+${plan.bonusDays} days free'),
                  const SizedBox(width: 8),
                ],
                if (plan.bonusMonths > 0)
                  _buildBonusBadge('+${plan.bonusMonths} months free'),
              ],
            ),
            const SizedBox(height: 14),
          ] else
            const SizedBox(height: 10),

          // Action Buttons: Edit/Delete for Admin | Buy Plan for Owner
          if (isAdmin)
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _showAddEditPlanDialog(context, controller, plan: plan),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF3E8FF).withOpacity(0.7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'Edit',
                        style: TextStyle(
                          color: Color(0xFF9333EA),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: () => _confirmDeletePlan(context, controller, plan),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEE2E2).withOpacity(0.7),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: const Text(
                        'Delete',
                        style: TextStyle(
                          color: Color(0xFFDC2626),
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _showBuyPlanDialog(context, plan),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9333EA),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                child: const Text('Buy Plan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              ),
            ),
        ],
      ),
    );
  }

  void _showBuyPlanDialog(BuildContext context, SubscriptionPlan plan) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Buy ${plan.name}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Duration: ${plan.duration} Year${plan.duration > 1 ? 's' : ''}', style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
            const SizedBox(height: 4),
            Text('Price: ${_formatCurrency(plan.discountPrice)}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF9333EA))),
            if (plan.features.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text('Features: ${plan.features}', style: const TextStyle(fontSize: 12, color: Color(0xFF334155))),
            ],
          ],
        ),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx),
            style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF475569))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Proceeding to checkout for ${plan.name} (${_formatCurrency(plan.discountPrice)})...'),
                  backgroundColor: const Color(0xFF9333EA),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF9333EA),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Confirm & Buy', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildBonusBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFFDCFCE7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Color(0xFF16A34A),
        ),
      ),
    );
  }

  // ── ADD / EDIT PLAN DIALOG (SCREENSHOT 2 & 3) ──────────────────────────────
  void _showAddEditPlanDialog(
    BuildContext context,
    SubscriptionPlanController controller, {
    SubscriptionPlan? plan,
  }) {
    final isEditing = plan != null;
    final nameCtrl = TextEditingController(text: plan?.name ?? '');
    int selectedDuration = (plan != null && [1, 2, 3].contains(plan.duration)) ? plan.duration : 1;
    final mrpCtrl = TextEditingController(text: plan != null ? '${plan.mrp.toInt()}' : '');
    final discountPriceCtrl = TextEditingController(text: plan != null ? '${plan.discountPrice.toInt()}' : '');
    final featuresCtrl = TextEditingController(text: plan?.features ?? 'Single Salon, Multiple User Access');
    final descriptionCtrl = TextEditingController(text: plan?.description ?? '');
    final bonusDaysCtrl = TextEditingController(text: plan != null && plan.bonusDays > 0 ? '${plan.bonusDays}' : '');
    final bonusMonthsCtrl = TextEditingController(text: plan != null && plan.bonusMonths > 0 ? '${plan.bonusMonths}' : '');
    bool isActive = plan?.isActive ?? true;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            contentPadding: const EdgeInsets.all(20),
            title: Text(
              isEditing ? 'Edit Plan' : 'Add New Plan',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF0F172A)),
            ),
            content: SingleChildScrollView(
              child: SizedBox(
                width: 400,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Plan Name
                    _buildInputLabel('Plan Name'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: nameCtrl,
                      decoration: _inputDecoration('e.g. Growth plan'),
                    ),
                    const SizedBox(height: 12),

                    // Duration (Years) Dropdown
                    _buildInputLabel('Duration (Years)'),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        border: Border.all(color: const Color(0xFFCBD5E1)),
                        borderRadius: BorderRadius.circular(10),
                        color: const Color(0xFFF8FAFC),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: selectedDuration,
                          isExpanded: true,
                          style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
                          items: const [
                            DropdownMenuItem(value: 1, child: Text('1 Year')),
                            DropdownMenuItem(value: 2, child: Text('2 Years')),
                            DropdownMenuItem(value: 3, child: Text('3 Years')),
                          ],
                          onChanged: (val) {
                            if (val != null) {
                              setDialogState(() => selectedDuration = val);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // MRP (₹)
                    _buildInputLabel('MRP (₹)'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: mrpCtrl,
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration('e.g. 14999'),
                    ),
                    const SizedBox(height: 12),

                    // Discount Price (₹)
                    _buildInputLabel('Discount Price (₹)'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: discountPriceCtrl,
                      keyboardType: TextInputType.number,
                      decoration: _inputDecoration('e.g. 9500'),
                    ),
                    const SizedBox(height: 12),

                    // Features
                    _buildInputLabel('Features'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: featuresCtrl,
                      maxLines: 3,
                      decoration: _inputDecoration('Single Salon, Multiple User Access'),
                    ),
                    const SizedBox(height: 12),

                    // Description
                    _buildInputLabel('Description'),
                    const SizedBox(height: 6),
                    TextField(
                      controller: descriptionCtrl,
                      maxLines: 2,
                      decoration: _inputDecoration('1 Year Subscription Plan'),
                    ),
                    const SizedBox(height: 12),

                    // Bonus Days & Bonus Months (Side-by-side)
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildInputLabel('Bonus Days'),
                              const SizedBox(height: 6),
                              TextField(
                                controller: bonusDaysCtrl,
                                keyboardType: TextInputType.number,
                                decoration: _inputDecoration('e.g. 7'),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildInputLabel('Bonus Months'),
                              const SizedBox(height: 6),
                              TextField(
                                controller: bonusMonthsCtrl,
                                keyboardType: TextInputType.number,
                                decoration: _inputDecoration('e.g. 1'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Checkbox Active
                    Row(
                      children: [
                        Checkbox(
                          value: isActive,
                          onChanged: (val) {
                            setDialogState(() => isActive = val ?? true);
                          },
                          activeColor: const Color(0xFF9333EA),
                        ),
                        const Text('Active', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              OutlinedButton(
                onPressed: () => Navigator.pop(ctx),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  side: const BorderSide(color: Color(0xFFCBD5E1)),
                ),
                child: const Text('Cancel', style: TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.bold)),
              ),
              ElevatedButton(
                onPressed: () async {
                  final name = nameCtrl.text.trim();
                  if (name.isEmpty) return;

                  final mrp = double.tryParse(mrpCtrl.text.trim()) ?? 0;
                  final discountPrice = double.tryParse(discountPriceCtrl.text.trim()) ?? 0;
                  final features = featuresCtrl.text.trim();
                  final description = descriptionCtrl.text.trim();
                  final bonusDays = int.tryParse(bonusDaysCtrl.text.trim()) ?? 0;
                  final bonusMonths = int.tryParse(bonusMonthsCtrl.text.trim()) ?? 0;

                  Navigator.pop(ctx);

                  if (isEditing) {
                    final ok = await controller.updatePlan(
                      planId: plan.id,
                      name: name,
                      duration: selectedDuration,
                      mrp: mrp,
                      discountPrice: discountPrice,
                      features: features,
                      description: description,
                      isActive: isActive,
                      bonusDays: bonusDays,
                      bonusMonths: bonusMonths,
                    );
                    if (context.mounted && ok) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Plan updated successfully!'), backgroundColor: Color(0xFF16A34A)),
                      );
                    }
                  } else {
                    final ok = await controller.createPlan(
                      name: name,
                      duration: selectedDuration,
                      mrp: mrp,
                      discountPrice: discountPrice,
                      features: features,
                      description: description,
                      isActive: isActive,
                      bonusDays: bonusDays,
                      bonusMonths: bonusMonths,
                    );
                    if (context.mounted && ok) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Plan created successfully!'), backgroundColor: Color(0xFF16A34A)),
                      );
                    }
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9333EA),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: Text(isEditing ? 'Update' : 'Create', style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmDeletePlan(BuildContext context, SubscriptionPlanController controller, SubscriptionPlan plan) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Plan', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        content: Text('Are you sure you want to delete "${plan.name}"?'),
        actions: [
          OutlinedButton(
            onPressed: () => Navigator.pop(ctx),
            style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF475569))),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final ok = await controller.deletePlan(plan.id);
              if (context.mounted && ok) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Plan deleted successfully!'), backgroundColor: Color(0xFFDC2626)),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Delete', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildInputLabel(String text) {
    return Text(
      text,
      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155)),
    );
  }

  InputDecoration _inputDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
      filled: true,
      fillColor: const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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
