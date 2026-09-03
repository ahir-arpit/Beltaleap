import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:salon_app/controller/subscription_controller.dart';
import 'package:salon_app/model/subscription_model.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  final TextEditingController _couponController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SubscriptionController>().fetchSubscriptionData();
    });
  }

  @override
  void dispose() {
    _couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<SubscriptionController>();
    final currentSub = controller.currentSubscription;

    return Scaffold(
      backgroundColor: const Color(0xFFA467DC),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 12),

              // Active Subscription Banner
              if (currentSub != null) _buildActiveBanner(currentSub),
              const SizedBox(height: 16),

              // Choose Your Plan Section Title
              const Text(
                "Choose Your Plan",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),

              // Coupon & Action Box
              _buildCouponBox(controller),
              const SizedBox(height: 16),

              // Subscription Plans Grid/List
              if (controller.isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40.0),
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                )
              else if (controller.plans.isEmpty)
                _buildDefaultSamplePlans(controller)
              else
                _buildPlansList(controller, controller.plans),

              const SizedBox(height: 20),

              // About Subscriptions Info Card
              _buildAboutCard(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ── HEADER ──────────────────────────────────────────────────
  Widget _buildHeader(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
            ),
            const SizedBox(width: 8),
            const Text(
              "Subscription",
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const Padding(
          padding: EdgeInsets.only(left: 28),
          child: Text(
            "Manage your subscription plan",
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  // ── CURRENT ACTIVE BANNER ───────────────────────────────────
  Widget _buildActiveBanner(CurrentSubscription sub) {
    final renewDateStr =
        '${_monthName(sub.endDate.month)} ${sub.endDate.day}, ${sub.endDate.year}';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF16A34A),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.check_circle_outline,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sub.plan.name.isNotEmpty
                      ? "${sub.plan.name} Plan"
                      : "Plan 1 (1-Year) Plan",
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  sub.plan.duration >= 365
                      ? "${(sub.plan.duration / 365).round()} year"
                      : "${sub.plan.duration} days",
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Renews on $renewDateStr",
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  sub.status.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "${sub.daysLeft} days left",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── COUPON & ACTION BUTTONS BOX ─────────────────────────────
  Widget _buildCouponBox(SubscriptionController controller) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          TextField(
            controller: _couponController,
            decoration: InputDecoration(
              hintText: "Enter coupon code",
              hintStyle: TextStyle(fontSize: 13, color: Colors.grey.shade400),
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.purple.shade100),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.purple.shade100),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: controller.isValidatingCoupon
                      ? null
                      : () async {
                          final code = _couponController.text.trim();
                          if (code.isEmpty) return;
                          await controller.validateCoupon(code);
                          if (mounted && controller.errorMessage != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(controller.errorMessage!),
                                backgroundColor: Colors.red,
                              ),
                            );
                          } else if (mounted &&
                              controller.successMessage != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(controller.successMessage!),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEC4899),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    "Apply",
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: controller.isProcessing
                      ? null
                      : () async {
                          final code = _couponController.text.trim();
                          final ok = await controller.activateFreeTrial(code);
                          if (mounted && ok) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(controller.successMessage ??
                                    "Free Trial activated!"),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } else if (mounted &&
                              controller.errorMessage != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(controller.errorMessage!),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6EE7B7),
                    foregroundColor: const Color(0xFF065F46),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    "Free Trial",
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: controller.isProcessing
                      ? null
                      : () async {
                          final code = _couponController.text.trim();
                          final ok = await controller.redeemExtraDays(code);
                          if (mounted && ok) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(controller.successMessage ??
                                    "Extra days redeemed!"),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } else if (mounted &&
                              controller.errorMessage != null) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(controller.errorMessage!),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF93C5FD),
                    foregroundColor: const Color(0xFF1E40AF),
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text(
                    "Extra Days",
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── PLANS LIST VIEW ──────────────────────────────────────────
  Widget _buildPlansList(
      SubscriptionController controller, List<SubscriptionPlan> plans) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: plans.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (context, index) {
        return _buildPlanCard(context, controller, plans[index]);
      },
    );
  }

  // ── SAMPLE PLANS (Matching Screenshot 100%) ──────────────────
  Widget _buildDefaultSamplePlans(SubscriptionController controller) {
    final samplePlans = [
      SubscriptionPlan(
        id: 'plan_1',
        name: 'Plan 1 (1-Year)',
        price: 9500,
        originalPrice: 14000,
        duration: 365,
        features: ['Single Salon, Multiple User Access', '1 Year Subscription Plan'],
        isActive: true,
      ),
      SubscriptionPlan(
        id: 'plan_growth',
        name: 'Growth plan',
        price: 33000,
        originalPrice: 45000,
        duration: 365,
        features: [
          '1 year vip access, 30 primium leads, 3 month social media in peak season, 2 Ai reel, 15 posters for promotion.',
          'No guarantee',
          '+7 days free',
          '+1 months free',
        ],
        isActive: true,
      ),
      SubscriptionPlan(
        id: 'plan_2',
        name: 'Plan 2 (2-Year)',
        price: 14999,
        originalPrice: 22000,
        duration: 730,
        features: ['Single Salon, Multiple User Access', '2 Year Subscription Plan'],
        isActive: true,
      ),
      SubscriptionPlan(
        id: 'plan_3',
        name: 'Plan 3 (Mega Fest 3-Year Offer)',
        price: 17999,
        originalPrice: 44000,
        duration: 1095,
        features: ['Single Salon, Multiple User Access', '3 Year Mega Fest Offer'],
        isActive: true,
      ),
    ];

    return _buildPlansList(controller, samplePlans);
  }

  // ── SINGLE PLAN CARD ITEM ───────────────────────────────────
  Widget _buildPlanCard(
      BuildContext context, SubscriptionController controller, SubscriptionPlan plan) {
    final isSelected = controller.currentSubscription?.plan.id == plan.id;
    final isMegaOffer = plan.name.contains('Mega Fest');

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFFEC4899)
                  : Colors.purple.shade100,
              width: isSelected ? 2 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Column(
            children: [
              if (isMegaOffer) const SizedBox(height: 6),

              // Title
              Text(
                plan.name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 2),

              Text(
                plan.duration >= 1095
                    ? "3 Years Subscription"
                    : plan.duration >= 730
                        ? "2 Years Subscription"
                        : "1 Year Subscription",
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade500,
                ),
              ),
              const SizedBox(height: 12),

              // Original Strikethrough Price
              if (plan.originalPrice != null)
                Text(
                  "₹${plan.originalPrice!.toStringAsFixed(0)}",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade400,
                    decoration: TextDecoration.lineThrough,
                  ),
                ),

              // Price
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    "₹${plan.price.toStringAsFixed(0)}",
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF752FED),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    plan.duration >= 1095
                        ? "/3 years"
                        : plan.duration >= 730
                            ? "/2 years"
                            : "/1 year",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Features
              Column(
                children: plan.features.map((feat) {
                  final isBadge = feat.startsWith('+');
                  if (isBadge) {
                    return Container(
                      margin: const EdgeInsets.only(bottom: 4),
                      padding:
                          const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDCFCE7),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        feat,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF16A34A),
                        ),
                      ),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      feat,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 16),

              // Change Plan Button
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: controller.isProcessing
                      ? null
                      : () async {
                          final messenger = ScaffoldMessenger.of(context);
                          final ok = await controller.purchasePlan(plan.id);
                          if (ok) {
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                    "Subscribed to ${plan.name} successfully 🎉"),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isSelected
                        ? const Color(0xFFEC4899)
                        : const Color(0xFFF3F4F6),
                    foregroundColor: isSelected ? Colors.white : Colors.black87,
                    elevation: isSelected ? 2 : 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    isSelected ? "Current Plan" : "Change Plan",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? Colors.white : const Color(0xFF4B5563),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Mega Fest Offer Badge
        if (isMegaOffer)
          Positioned(
            top: -10,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF9333EA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  "Mega Fest Offer",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ── ABOUT SUBSCRIPTIONS CARD ────────────────────────────────
  Widget _buildAboutCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDBEAFE)),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: Color(0xFF2563EB), size: 20),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "About Subscriptions",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E40AF),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "Your subscription will automatically renew at the end of each billing period. You can cancel anytime from your settings. Cancellations take effect at the end of the current billing period.",
                  style: TextStyle(
                    fontSize: 11,
                    color: Color(0xFF1E3A8A),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];
    return months[month - 1];
  }
}
