import 'package:flutter/material.dart';
import 'package:liquid_bottom_nav_bar/liquid_bottom_nav_bar.dart';
import 'package:provider/provider.dart';
import '../view/setting_scrreen.dart';
import '../view/shop_screen.dart';
import '../view/support_tickets_screen.dart';
import '../controller/support_controller.dart';
import '../view/admin_agent_staff_screen.dart';
import '../view/team_performance_screen.dart';
import '../view/employee_commission_screen.dart';
import '../view/admin_subscription_management_screen.dart';
import '../view/subscription_plans_screen.dart';
import '../view/subscription_payments_screen.dart';
import '../controller/payment_collection_controller.dart';
import '../view/payment_collections_screen.dart';
import '../view/token_logs_screen.dart';
import '../view/announcements_screen.dart';
import '../view/coupon_management_screen.dart';
import '../controller/subscription_audit_controller.dart';
import '../utils/app_colours.dart';

class AdminBottomNav extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const AdminBottomNav({
    required this.selectedIndex,
    required this.onTap,
    super.key,
  });

  static const items = <LiquidNavItem>[
    LiquidNavItem(
      icon: Icons.bar_chart_outlined,
      activeIcon: Icons.bar_chart_rounded,
      label: 'Dashboard',
    ),
    LiquidNavItem(
      icon: Icons.people_outline_rounded,
      activeIcon: Icons.people_rounded,
      label: 'Users',
    ),
    LiquidNavItem(
      icon: Icons.storefront_outlined,
      activeIcon: Icons.storefront_rounded,
      label: 'Salons',
    ),
    LiquidNavItem(
      icon: Icons.payment_outlined,
      activeIcon: Icons.payment_rounded,
      label: 'Payments',
    ),
    LiquidNavItem(
      icon: Icons.menu_rounded,
      activeIcon: Icons.menu_rounded,
      label: 'More',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final validIndex = (selectedIndex >= 0 && selectedIndex < items.length) ? selectedIndex : 0;

    return Container(
      color: Colors.transparent,
      child: SafeArea(
        top: false,
        bottom: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: LiquidBottomNavBar(
            currentIndex: validIndex,
            items: items,
            onTap: (index) {
              if (index == 4) {
                _showMoreBottomSheet(context);
              } else {
                onTap(index);
              }
            },
            onDrag: (index) {
              if (index == 4) {
                _showMoreBottomSheet(context);
              } else {
                onTap(index);
              }
            },
            showLabel: true,
            height: 65,
            blurSigma: 12,
            style: LiquidNavStyle(
              containerColor: Colors.white.withOpacity(0.25),
              liquidColor: AppColors.pink500,
              activeIconColor: Colors.white,
              inactiveIconColor: Colors.white.withOpacity(0.9),
              borderRadius: const BorderRadius.all(Radius.circular(32)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showMoreBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Drag handle bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(
                      Icons.apps_rounded,
                      color: Color(0xFF8947C5),
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'More Admin Options',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                const Divider(color: Color(0xFFF1F5F9)),
                const SizedBox(height: 8),

                // Scrollable menu options list
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        _buildMoreTile(
                          ctx: ctx,
                          icon: Icons.person_add_alt_1_outlined,
                          iconColor: const Color(0xFF0EA5E9),
                          bgColor: const Color(0xFFF0F9FF),
                          title: 'Agent / Staff Reg',
                          subtitle: 'Register & manage agents and staff',
                          onTap: () {
                            Navigator.pop(ctx);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AdminAgentStaffScreen(),
                              ),
                            );
                          },
                        ),
                        _buildMoreTile(
                          ctx: ctx,
                          icon: Icons.analytics_outlined,
                          iconColor: const Color(0xFF8B5CF6),
                          bgColor: const Color(0xFFF5F3FF),
                          title: 'Team Performance',
                          subtitle: 'Track team metrics & analytics',
                          onTap: () {
                            Navigator.pop(ctx);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const TeamPerformanceScreen(),
                              ),
                            );
                          },
                        ),
                        _buildMoreTile(
                          ctx: ctx,
                          icon: Icons.percent_outlined,
                          iconColor: const Color(0xFF10B981),
                          bgColor: const Color(0xFFECFDF5),
                          title: 'Commission Config',
                          subtitle: 'Manage employee commission rates & stats',
                          onTap: () {
                            Navigator.pop(ctx);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const EmployeeCommissionScreen(),
                              ),
                            );
                          },
                        ),
                        _buildMoreTile(
                          ctx: ctx,
                          icon: Icons.account_balance_wallet_outlined,
                          iconColor: const Color(0xFF10B981),
                          bgColor: const Color(0xFFECFDF5),
                          title: 'Payment Collections',
                          subtitle: 'Manage & collect payment records',
                          onTap: () {
                            Navigator.pop(ctx);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ChangeNotifierProvider(
                                  create: (_) => PaymentCollectionController(),
                                  child: const PaymentCollectionsScreen(),
                                ),
                              ),
                            );
                          },
                        ),
                        _buildMoreTile(
                          ctx: ctx,
                          icon: Icons.payments_outlined,
                          iconColor: const Color(0xFF8947C5),
                          bgColor: const Color(0xFFF3E8FF),
                          title: 'Subscription Payments',
                          subtitle: 'View subscription payment transactions',
                          onTap: () {
                            Navigator.pop(ctx);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const SubscriptionPaymentsScreen(),
                              ),
                            );
                          },
                        ),
                        _buildMoreTile(
                          ctx: ctx,
                          icon: Icons.shopping_bag_outlined,
                          iconColor: const Color(0xFFEC4899),
                          bgColor: const Color(0xFFFCE7F3),
                          title: 'Shop',
                          subtitle: 'Manage shop products & inventory',
                          onTap: () {
                            Navigator.pop(ctx);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ShopScreen(hideBottomNav: true),
                              ),
                            );
                          },
                        ),
                        _buildMoreTile(
                          ctx: ctx,
                          icon: Icons.local_offer_outlined,
                          iconColor: const Color(0xFFF59E0B),
                          bgColor: const Color(0xFFFFFBEB),
                          title: 'Coupons',
                          subtitle: 'Discount codes & promotional offers',
                          onTap: () {
                            Navigator.pop(ctx);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const AdminCouponManagementScreen(
                                      initialView: 0,
                                    ),
                              ),
                            );
                          },
                        ),

                        _buildMoreTile(
                          ctx: ctx,
                          icon: Icons.card_membership_outlined,
                          iconColor: const Color(0xFF3B82F6),
                          bgColor: const Color(0xFFEFF6FF),
                          title: 'Subscriptions',
                          subtitle: 'Manage active subscriptions & users',
                          onTap: () {
                            Navigator.pop(ctx);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const AdminSubscriptionManagementScreen(),
                              ),
                            );
                          },
                        ),
                        _buildMoreTile(
                          ctx: ctx,
                          icon: Icons.workspace_premium_outlined,
                          iconColor: const Color(0xFF6366F1),
                          bgColor: const Color(0xFFEEF2FF),
                          title: 'Subscription Plans',
                          subtitle: 'Configure subscription packages & pricing',
                          onTap: () {
                            Navigator.pop(ctx);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SubscriptionPlansScreen(),
                              ),
                            );
                          },
                        ),
                        _buildMoreTile(
                          ctx: ctx,
                          icon: Icons.generating_tokens_outlined,
                          iconColor: const Color(0xFF9333EA),
                          bgColor: const Color(0xFFF3E8FF),
                          title: 'Token Logs',
                          subtitle: 'Track token usage & credit activity',
                          onTap: () {
                            Navigator.pop(ctx);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const TokenLogsScreen(),
                              ),
                            );
                          },
                        ),
                        _buildMoreTile(
                          ctx: ctx,
                          icon: Icons.campaign_outlined,
                          iconColor: const Color(0xFF059669),
                          bgColor: const Color(0xFFD1FAE5),
                          title: 'Announcements',
                          subtitle: 'System notices & broadcasts',
                          onTap: () {
                            Navigator.pop(ctx);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AnnouncementsScreen(),
                              ),
                            );
                          },
                        ),
                        _buildMoreTile(
                          ctx: ctx,
                          icon: Icons.support_agent_outlined,
                          iconColor: const Color(0xFF0284C7),
                          bgColor: const Color(0xFFE0F2FE),
                          title: 'Support',
                          subtitle: 'Helpdesk & customer support tickets',
                          onTap: () {
                            Navigator.pop(ctx);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ChangeNotifierProvider(
                                  create: (_) => SupportController(),
                                  child: const SupportTicketsScreen(),
                                ),
                              ),
                            );
                          },
                        ),
                        _buildMoreTile(
                          ctx: ctx,
                          icon: Icons.history_outlined,
                          iconColor: const Color(0xFF8947C5),
                          bgColor: const Color(0xFFFAF5FF),
                          title: 'Audit Logs',
                          subtitle: 'System activity & security logs',
                          onTap: () {
                            Navigator.pop(ctx);
                            try {
                              Provider.of<SubscriptionAuditController>(
                                context,
                                listen: false,
                              ).fetchAuditLogs();
                            } catch (_) {}
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const AdminSubscriptionManagementScreen(
                                      initialShowAuditLogs: true,
                                    ),
                              ),
                            );
                          },
                        ),
                        _buildMoreTile(
                          ctx: ctx,
                          icon: Icons.settings_outlined,
                          iconColor: const Color(0xFF64748B),
                          bgColor: const Color(0xFFF8FAFC),
                          title: 'Settings',
                          subtitle: 'Admin app settings & preferences',
                          onTap: () {
                            Navigator.pop(ctx);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const SettingsScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 12),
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
  }

  Widget _buildMoreTile({
    required BuildContext ctx,
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    required String title,
    required String subtitle,
    Color? titleColor,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: titleColor ?? const Color(0xFF0F172A),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: Color(0xFFCBD5E1),
        size: 18,
      ),
    );
  }
}
