import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:salon_app/controller/auth_controller.dart';
import 'package:salon_app/controller/working_controller.dart';
import 'package:salon_app/controller/order_controller.dart';
import 'package:salon_app/controller/shop_controller.dart';
import 'package:salon_app/view/ai_menter_screen.dart';
import 'package:salon_app/controller/business_controller.dart';
import 'package:salon_app/view/business_info.dart';
import 'package:salon_app/view/calender_view.dart';
import 'package:salon_app/view/cart_screen.dart';
import 'package:salon_app/view/change_passwordsetting.dart';
import 'package:salon_app/view/client_view.dart';
import 'package:salon_app/view/login_screen.dart';
import 'package:salon_app/view/order_management_screen.dart';
import 'package:salon_app/utils/permission_guard.dart';
import 'package:salon_app/widgets/permission_dialogs.dart';
import 'package:salon_app/view/shop_screen.dart';
import 'package:salon_app/view/portfolieo_screeen.dart';
import 'package:salon_app/view/profile_screen.dart';
import 'package:salon_app/view/review_screen.dart';
import 'package:salon_app/view/service_screen.dart';
import 'package:salon_app/view/working_hour_view.dart';
import 'package:salon_app/controller/support_controller.dart';
import 'package:salon_app/view/support_tickets_screen.dart';
import 'package:salon_app/controller/subscription_controller.dart';

import 'package:salon_app/view/subscription_screen.dart';

import 'package:salon_app/controller/profile_controller.dart';
import 'package:salon_app/view/admin_dashboard_screen.dart';
import 'package:salon_app/view/admin_users_screen.dart';
import 'package:salon_app/view/admin_salons_screen.dart';

import 'package:salon_app/widgets/bottom_navigation.dart';
import 'package:salon_app/widgets/admin_bottom_navigation.dart';
import 'package:salon_app/view/home_view.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final int _selectedTab = 5;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProfileController>().getProfile();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final role = auth.user?.role.toLowerCase().trim() ?? '';
    final isAdminUser = auth.isAdmin || role == 'admin' || role == 'superadmin';
    final isOwnerUser =
        (auth.user?.isOwner ?? true) && role != 'staff' && role != 'manager';

    return Scaffold(
      extendBody: true,
      bottomNavigationBar: isAdminUser
          ? AdminBottomNav(
              selectedIndex: 4,
              onTap: (i) {
                if (i == 0) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdminDashboardScreen(),
                    ),
                  );
                } else if (i == 1) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => const AdminUsersScreen()),
                  );
                } else if (i == 2) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdminSalonsScreen(),
                    ),
                  );
                }
              },
            )
          : BottomNav(
              selectedIndex: _selectedTab,
              onTap: (i) {
                switch (i) {
                  case 0:
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const HomeView()),
                    );
                    break;
                  case 1:
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const CalendarView()),
                    );
                    break;
                  case 2:
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const ClientsView()),
                    );
                    break;
                  case 3:
                    final user = context.read<AuthController>().user;
                    if (user != null) {
                      final allowed = checkPermission(
                        context: context,
                        user: user,
                        permission: AppPermissions.canUseAIMentor,
                        adminControl: AdminControls.aiMentor,
                        deniedMessage:
                            'You do not have permission to use AI Mentor',
                        disabledMessage: 'AI Mentor has been disabled',
                      );
                      if (!allowed) break;
                    }
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            const AiMentorScreen(initialSelectedIndex: 3),
                      ),
                    );
                    break;
                  case 4:
                    final user = context.read<AuthController>().user;
                    if (user != null) {
                      final allowed = checkPermission(
                        context: context,
                        user: user,
                        permission: AppPermissions.canAccessShop,
                        deniedMessage:
                            'You do not have permission to access the shop',
                        disabledMessage: 'Shop access has been disabled',
                      );
                      if (!allowed) break;
                    }
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider(
                          create: (_) => ShopController(),
                          child: const ShopScreen(),
                        ),
                      ),
                    );
                    break;
                  case 5:
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    );
                    break;
                }
              },
            ),
      backgroundColor: const Color(0xFFA467DC),

      body: SafeArea(
        bottom: false,
        child: isAdminUser
            ? _buildAdminSettingsView(context, auth)
            : Stack(
                children: [
                  SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(12, 8, 12, 100),
                    child: Column(
                      children: [
                        // Header Card
                        _buildHeaderCard(),
                        const SizedBox(height: 12),

                        // Manage Section (Owner Only)
                        if (!isAdminUser && isOwnerUser) ...[
                          _buildManageCard(),
                          const SizedBox(height: 12),
                        ],

                        // Account Section
                        _buildSectionCard(
                          title: 'Account',
                          children: [
                            _buildSettingsItem(
                              icon: Icons.account_circle_outlined,
                              iconColor: const Color(0xFFEC4899),
                              iconBgColor: const Color(0xFFFCE7F3),
                              title: 'Edit Profile',
                              subtitle: 'Update personal info',
                              hoverColor: const Color(0xFFFDF2F8),
                              arrowColor: const Color(0xFFEC4899),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ProfileScreen(),
                                  ),
                                );
                              },
                            ),
                            _buildSettingsItem(
                              icon: Icons.vpn_key_outlined,
                              iconColor: const Color(0xFF9333EA),
                              iconBgColor: const Color(0xFFF3E8FF),
                              title: 'Change Password',
                              subtitle: 'Update security',
                              hoverColor: const Color(0xFFFAF5FF),
                              arrowColor: const Color(0xFF9333EA),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ChangePasswordScreen(),
                                  ),
                                );
                              },
                            ),
                            if (!isAdminUser && isOwnerUser)
                              _buildSettingsItem(
                                icon: Icons.monetization_on_outlined,
                                iconColor: const Color(0xFFD97706),
                                iconBgColor: const Color(0xFFFEF3C7),
                                title: 'Subscription',
                                subtitle: 'Manage your plan',
                                hoverColor: const Color(0xFFFFFBEB),
                                arrowColor: const Color(0xFFD97706),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ChangeNotifierProvider(
                                        create: (_) => SubscriptionController(),
                                        child: const SubscriptionScreen(),
                                      ),
                                    ),
                                  );
                                },
                              ),

                            _buildSettingsItem(
                              icon: Icons.headset_mic_outlined,
                              iconColor: const Color(0xFF16A34A),
                              iconBgColor: const Color(0xFFDCFCE7),
                              title: 'Support',
                              subtitle: 'Get help & support',
                              hoverColor: const Color(0xFFF0FDF4),
                              arrowColor: const Color(0xFF16A34A),
                              onTap: () {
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
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Business Section
                        _buildSectionCard(
                          title: 'Business',
                          titleIcon: Icons.storefront_outlined,
                          children: [
                            _buildSettingsItem(
                              icon: Icons.storefront_rounded,
                              iconColor: const Color(0xFFEC4899),
                              iconBgColor: const Color(0xFFFCE7F3),
                              title: 'Edit Business',
                              subtitle: 'Business details & settings',
                              hoverColor: const Color(0xFFFDF2F8),
                              arrowColor: const Color(0xFFEC4899),
                              onTap: () {
                                context
                                    .read<BusinessController>()
                                    .getBusinessProfile();
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const BusinessInfoScreen(isPink: true),
                                  ),
                                );
                              },
                            ),
                            if (context.watch<AuthController>().isAdmin)
                              _buildSettingsItem(
                                icon: Icons.admin_panel_settings_outlined,
                                iconColor: const Color(0xFF8947C5),
                                iconBgColor: const Color(0xFFF3E8FF),
                                title: 'Admin Dashboard',
                                subtitle: 'System metrics & control',
                                hoverColor: const Color(0xFFFAF5FF),
                                arrowColor: const Color(0xFF8947C5),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const AdminDashboardScreen(),
                                    ),
                                  );
                                },
                              ),
                            if ((context
                                        .watch<AuthController>()
                                        .user
                                        ?.role
                                        .toLowerCase()
                                        .trim() ??
                                    'owner') ==
                                'owner')
                              _buildSettingsItem(
                                icon: Icons.info_outline,
                                iconColor: const Color(0xFF2563EB),
                                iconBgColor: const Color(0xFFDBEAFE),
                                title: 'Business Info',
                                subtitle: 'Salon details',
                                hoverColor: const Color(0xFFEFF6FF),
                                arrowColor: const Color(0xFF2563EB),
                                onTap: () {
                                  context
                                      .read<BusinessController>()
                                      .getBusinessProfile();
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const BusinessInfoScreen(
                                        isPink: false,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            _buildSettingsItem(
                              icon: Icons.star_border,
                              iconColor: const Color(0xFF4338CA),
                              iconBgColor: const Color(0xFFE0E7FF),
                              title: 'Review QR Code',
                              subtitle: 'Get customer reviews',
                              hoverColor: const Color(0xFFEEF2FF),
                              arrowColor: const Color(0xFF4338CA),
                              onTap: () async {
                                final bCtrl = context.read<BusinessController>();
                                if (bCtrl.businessModel == null) {
                                  await bCtrl.getBusinessProfile();
                                }
                                final user = context.read<AuthController>().user;
                                final business = bCtrl.businessModel;

                                final String bId = (user?.effectiveBusinessId != null &&
                                        user!.effectiveBusinessId.isNotEmpty)
                                    ? user.effectiveBusinessId
                                    : ((business?.id != null && business!.id!.isNotEmpty)
                                        ? business.id!
                                        : '');

                                final String bName = (business?.businessName != null &&
                                        business!.businessName!.isNotEmpty)
                                    ? business.businessName!
                                    : (user?.salonName.isNotEmpty == true
                                        ? user!.salonName
                                        : 'Our Salon');

                                if (!context.mounted) return;
                                if (bId.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Unable to load business details. Please try again.',
                                      ),
                                    ),
                                  );
                                  return;
                                }

                                debugPrint('USER ID => ${user?.id}');
                                debugPrint('BUSINESS ID => $bId');
                                debugPrint('SHARE URL => https://beautyleapai.netlify.app/review/$bId');

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ReviewQRScreen(
                                      businessId: bId,
                                      businessName: bName,
                                    ),
                                  ),
                                );
                              },
                            ),
                            _buildSettingsItem(
                              icon: Icons.image_outlined,
                              iconColor: const Color(0xFF9333EA),
                              iconBgColor: const Color(0xFFF3E8FF),
                              title: 'Share Portfolio',
                              subtitle: 'Portfolio QR code',
                              hoverColor: const Color(0xFFFAF5FF),
                              arrowColor: const Color(0xFF9333EA),
                              onTap: () async {
                                final bCtrl = context.read<BusinessController>();
                                if (bCtrl.businessModel == null) {
                                  await bCtrl.getBusinessProfile();
                                }
                                final user = context.read<AuthController>().user;
                                final business = bCtrl.businessModel;

                                final String bId = (user?.effectiveBusinessId != null &&
                                        user!.effectiveBusinessId.isNotEmpty)
                                    ? user.effectiveBusinessId
                                    : ((business?.id != null && business!.id!.isNotEmpty)
                                        ? business.id!
                                        : '');

                                if (!context.mounted) return;
                                if (bId.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                        'Unable to load business details. Please try again.',
                                      ),
                                    ),
                                  );
                                  return;
                                }

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        PortfolioQRScreen(businessId: bId),
                                  ),
                                );
                              },
                            ),
                            if ((context
                                        .watch<AuthController>()
                                        .user
                                        ?.role
                                        .toLowerCase()
                                        .trim() ??
                                    'owner') ==
                                'owner')
                              _buildSettingsItem(
                                icon: Icons.access_time,
                                iconColor: const Color(0xFF16A34A),
                                iconBgColor: const Color(0xFFDCFCE7),
                                title: 'Working Hours',
                                subtitle: 'Operating hours',
                                hoverColor: const Color(0xFFF0FDFA),
                                arrowColor: const Color(0xFF16A34A),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          ChangeNotifierProvider(
                                            create: (context) =>
                                                WorkingHoursController(),
                                            child: const WorkingHoursView(),
                                          ),
                                    ),
                                  );
                                },
                              ),
                            if ((context
                                            .watch<AuthController>()
                                            .user
                                            ?.role
                                            .toLowerCase()
                                            .trim() ??
                                        'owner') !=
                                    'owner' &&
                                ((context
                                            .watch<AuthController>()
                                            .user
                                            ?.isManager ??
                                        false) ||
                                    (context
                                            .watch<AuthController>()
                                            .user
                                            ?.isStaff ??
                                        false) ||
                                    (context
                                            .watch<AuthController>()
                                            .user
                                            ?.hasPermission(
                                              AppPermissions.canAddService,
                                            ) ??
                                        false)))
                              _buildSettingsItem(
                                icon: Icons.design_services_outlined,
                                iconColor: const Color(0xFF2563EB),
                                iconBgColor: const Color(0xFFDBEAFE),
                                title: 'Services',
                                subtitle: 'Manage services & packages',
                                hoverColor: const Color(0xFFEFF6FF),
                                arrowColor: const Color(0xFF2563EB),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const ServicesProductScreen(
                                            initialSelectedIndex: 5,
                                          ),
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),



                        // About Section
                        _buildAboutCard(),
                        const SizedBox(height: 12),

                        // Logout Button
                        _buildLogoutButton(),
                      ],
                    ),
                  ),

                  // Bottom Navigation Bar
                ],
              ),
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF9333EA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.settings, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Settings',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'serif',
                ),
              ),
              Text(
                'Manage your account',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildManageCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.segment, color: Color(0xFFEC4899), size: 18),
              SizedBox(width: 6),
              Text(
                'Manage',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildManageGridTile(
                  title: 'Manage Orders',
                  icon: Icons.assignment_outlined,
                  iconColor: const Color(0xFFEA580C),
                  iconBgColor: const Color(0xFFFFEDD5),
                  cardBgColor: const Color(0xFFFFF7ED),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider(
                          create: (_) => OrderController(),
                          child: const OrderManagementScreen(),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildManageGridTile(
                  title: 'My Shop',
                  icon: Icons.shopping_bag_outlined,
                  iconColor: const Color(0xFF9333EA),
                  iconBgColor: const Color(0xFFF3E8FF),
                  cardBgColor: const Color(0xFFFAF5FF),
                  onTap: () {
                    final user = context.read<AuthController>().user;
                    if (user != null) {
                      final allowed = checkPermission(
                        context: context,
                        user: user,
                        permission: AppPermissions.canAccessShop,
                        deniedMessage:
                            'You do not have permission to access the shop',
                        disabledMessage: 'Shop access has been disabled',
                      );
                      if (!allowed) return;
                    }

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider(
                          create: (_) => ShopController(),
                          child: const ShopScreen(),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _buildManageGridTile(
                  title: 'Services',
                  icon: Icons.inbox_outlined,
                  iconColor: const Color(0xFF2563EB),
                  iconBgColor: const Color(0xFFDBEAFE),
                  cardBgColor: const Color(0xFFEFF6FF),
                  onTap: () {
                    final user = context.read<AuthController>().user;
                    if (user != null) {
                      final allowed = checkPermission(
                        context: context,
                        user: user,
                        permission: AppPermissions.canAddService,
                        deniedMessage:
                            'You do not have permission to access services',
                        disabledMessage: 'Services access has been disabled',
                      );
                      if (!allowed) return;
                    }

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ServicesProductScreen(
                          initialSelectedIndex: 5,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildManageGridTile(
                  title: 'Cart',
                  icon: Icons.shopping_cart_outlined,
                  iconColor: const Color(0xFF16A34A),
                  iconBgColor: const Color(0xFFDCFCE7),
                  cardBgColor: const Color(0xFFF0FDF4),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CartScreen()),
                    );
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildManageGridTile({
    required String title,
    required IconData icon,
    required Color iconColor,
    required Color iconBgColor,
    required Color cardBgColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: cardBgColor,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    IconData titleIcon = Icons.account_circle_outlined,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(titleIcon, color: const Color(0xFFEC4899), size: 16),
              const SizedBox(width: 6),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }

  Widget _buildSettingsItem({
    IconData? icon,
    Widget? customIcon,
    required Color iconColor,
    required Color iconBgColor,
    required String title,
    required String subtitle,
    required Color hoverColor,
    required Color arrowColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        hoverColor: hoverColor,
        splashColor: hoverColor,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: customIcon ?? Icon(icon, color: iconColor, size: 16),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1F2937),
                      ),
                    ),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: const Color(0xFF9CA3AF),
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAboutCard() {
    final authUser = context.watch<AuthController>().user;
    final profileUser = context.watch<ProfileController>().profileModel;

    final String? roleStr =
        (authUser?.role != null && authUser!.role.isNotEmpty)
        ? authUser.role
        : profileUser?.role;

    final rawRole = (roleStr != null && roleStr.isNotEmpty) ? roleStr : 'owner';
    final roleBadge =
        rawRole[0].toUpperCase() + rawRole.substring(1).toLowerCase();

    String memberSince = 'N/A';
    if (authUser?.parsedCreatedAt != null) {
      memberSince = DateFormat('MMM yyyy').format(authUser!.parsedCreatedAt!);
    } else if (authUser?.createdAt != null && authUser!.createdAt!.isNotEmpty) {
      try {
        final dt = DateTime.parse(authUser.createdAt!);
        memberSince = DateFormat('MMM yyyy').format(dt);
      } catch (_) {}
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.info_outline, color: Color(0xFFEC4899), size: 16),
              SizedBox(width: 6),
              Text(
                'About',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _buildAboutRow('Version', null, '1.0.0'),
          const SizedBox(height: 8),
          _buildAboutRow('Account Type', roleBadge, null),
          const SizedBox(height: 8),
          _buildAboutRow('Member Since', null, memberSince),
        ],
      ),
    );
  }

  Widget _buildAboutRow(String label, String? badge, String? value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: Color(0xFF4B5563),
          ),
        ),
        if (badge != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFEC4899), Color(0xFF9333EA)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              badge,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        if (value != null)
          Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF1F2937),
            ),
          ),
      ],
    );
  }

  Widget _buildLogoutButton() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.red.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text("Logout"),
                content: const Text("Are you sure you want to logout?"),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                    },
                    child: const Text("No"),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red, // Yes button red background
                      foregroundColor: Colors.white,
                    ),

                    onPressed: () {
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (route) => false,
                      );
                    },
                    child: const Text("Yes"),
                  ),
                ],
              ),
            );
          },
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: const [
                Icon(Icons.logout, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text(
                  'Logout',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAdminSettingsView(
    BuildContext context,
    AuthController authController,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF9333EA), Color(0xFFC084FC)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Settings",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  "Manage your account settings",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Privacy Pill Tab
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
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
            alignment: Alignment.center,
            child: const Text(
              "Privacy",
              style: TextStyle(
                color: Color(0xFF9333EA),
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Privacy & Security Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Privacy & Security",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),

                // Change Password Tile
                InkWell(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ChangePasswordScreen(),
                      ),
                    );
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.2)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.key_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Change Password",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                "Update your password",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: Colors.white70),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Logout Tile
                InkWell(
                  onTap: () async {
                    await authController.logout();
                    if (context.mounted) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                        (route) => false,
                      );
                    }
                  },
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFFE11D48).withOpacity(0.6),
                          const Color(0xFFBE123C).withOpacity(0.7),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.redAccent.withOpacity(0.4),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.logout_rounded,
                            color: Colors.white,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 14),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Logout",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                "Sign out of your account",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.chevron_right, color: Colors.white70),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
