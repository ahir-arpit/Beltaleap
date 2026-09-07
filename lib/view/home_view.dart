import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:salon_app/controller/dashboard_controller.dart';
import 'package:salon_app/controller/auth_controller.dart';
import 'package:salon_app/controller/review_controller.dart';
import 'package:salon_app/utils/app_colours.dart';
import 'package:salon_app/view/ai_menter_screen.dart';
import 'package:salon_app/view/booking_view.dart';
import 'package:salon_app/view/calender_view.dart';

import 'package:salon_app/view/client_view.dart';
import 'package:salon_app/view/create_invoice.dart';
import 'package:salon_app/view/invoice_view.dart';
import 'package:salon_app/view/profile_screen.dart';
import 'package:salon_app/view/revenue_chart.dart';
import 'package:salon_app/view/revenue_view.dart';
import 'package:salon_app/view/review_list_screen.dart';
import 'package:salon_app/view/schedule_booking_view.dart';
import 'package:salon_app/widgets/voice_commands_sheet.dart';
import 'package:salon_app/widgets/booking_requests_modal.dart';
import 'package:salon_app/widgets/announcement_banner_carousel.dart';
import 'package:salon_app/view/setting_scrreen.dart';
import 'package:salon_app/view/shop_screen.dart';
import 'package:salon_app/controller/shop_controller.dart';
import 'package:salon_app/view/staff_view.dart';
import 'package:salon_app/view/stat_card.dart';
import 'package:salon_app/widgets/bottom_navigation.dart';
import 'package:salon_app/utils/permission_guard.dart';
import 'package:salon_app/widgets/permission_dialogs.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardController>().loadDashboard();
    });
  }

  void _goToClients(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ClientsView(initialSelectedIndex: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Consumer<DashboardController>(
        builder: (context, ctrl, _) {
          return RefreshIndicator(
            onRefresh: ctrl.refresh,
            color: AppColors.purple500,
            child: CustomScrollView(
              slivers: [
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _HeaderDelegate(user: ctrl.user),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 8, 100),
                  sliver: SliverList(
                    delegate: SliverChildListDelegate([
                      if (ctrl.isLoading)
                        const _LoadingCard()
                      else if (ctrl.error != null)
                        _ErrorCard(message: ctrl.error!, onRetry: ctrl.refresh)
                      else ...[
                        if (context.watch<AuthController>().user?.isOwner ?? false) ...[
                          const AnnouncementBannerCarousel(),
                          const SizedBox(height: 8),
                        ],
                        if (context.watch<AuthController>().user?.hasPermission('canViewMonthlyRevenue') ?? true) ...[
                          _RevenueCard(ctrl: ctrl),
                          const SizedBox(height: 8),
                        ],
                        _StatsGrid(ctrl: ctrl),
                        const SizedBox(height: 16),
                        _QuickActions(),
                        const SizedBox(height: 16),
                        _TodaySchedule(ctrl: ctrl),
                      ],
                    ]),
                  ),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: BottomNav(
        selectedIndex: _selectedTab,
        onTap: (i) {
          // Calendar
          if (i == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => CalendarView(initialSelectedIndex: 1),
              ),
            );
            return;
          }

          // Clients
          if (i == 2) {
            _goToClients(context);
            return;
          }

          // AI Mentor ✅
          if (i == 3) {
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

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => AiMentorScreen(initialSelectedIndex: 3),
              ),
            );
            return;
          }

          // Shop
          if (i == 4) {
            final user = context.read<AuthController>().user;
            if (user != null) {
              final allowed = checkPermission(
                context: context,
                user: user,
                permission: AppPermissions.canAccessShop,
                deniedMessage: 'You do not have permission to access the shop',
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
            return;
          }

          // setting screen

          if (i == 5) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SettingsScreen()),
            );
            return;
          }

          setState(() => _selectedTab = i);
        },
      ),
    );
  }
}

// ── Header Delegate ──────────────────────────────────────────
class _HeaderDelegate extends SliverPersistentHeaderDelegate {
  final dynamic user;
  // Removed notificationCount — UI only

  _HeaderDelegate({required this.user});

  @override
  double get minExtent => 90;

  @override
  double get maxExtent => 130;

  @override
  bool shouldRebuild(_HeaderDelegate old) => old.user != user;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return SizedBox(
      height: maxExtent,
      child: Container(
        decoration: BoxDecoration(gradient: AppColors.headerGradient),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,

                    children: [
                      Text(
                        'Welcome back,',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 11,
                        ),
                      ),
                      Text(
                        user?.name ?? 'Owner',
                        style: GoogleFonts.playfairDisplay(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                _HeaderBtn(
                  icon: Icons.mic_none_rounded,
                  onTap: () => VoiceCommandsSheet.show(context),
                ),
                const SizedBox(width: 8),
                _HeaderBtn(
                  child: const Text('🇬🇧', style: TextStyle(fontSize: 18)),
                  onTap: () {},
                ),
                const SizedBox(width: 8),
                // ── Notification icon — opens Booking Requests Modal ──
                _HeaderBtn(
                  icon: Icons.notifications_none_rounded,
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (dialogCtx) => BookingRequestsModal(
                        onViewAllBookings: () {
                          Navigator.pop(dialogCtx);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const BookingView(initialSelectedIndex: 0),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ProfileScreen()),
                    );
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: AppColors.avatarGradient,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 2,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        user?.name?.isNotEmpty == true
                            ? user.name[0].toUpperCase()
                            : 'U',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeaderBtn extends StatelessWidget {
  final IconData? icon;
  final Widget? child;
  final VoidCallback onTap;

  const _HeaderBtn({this.icon, this.child, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          shape: BoxShape.circle,
        ),
        child: Center(
          child: child ?? Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}

// ── Revenue Card ─────────────────────────────────────────────
class _RevenueCard extends StatelessWidget {
  final DashboardController ctrl;
  const _RevenueCard({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
    final stats = ctrl.stats;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.cardGradient,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Today',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    fmt.format(stats.todayRevenue),
                    style: GoogleFonts.montserrat(
                      color: Colors.white,
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${stats.percentChange >= 0 ? '+' : ''}${stats.percentChange.toStringAsFixed(1)}% from yesterday',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.currency_rupee,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          RevenueChart(values: stats.revenueChart),
        ],
      ),
    );
  }
}

// ── Stats Grid ───────────────────────────────────────────────
class _StatsGrid extends StatelessWidget {
  final DashboardController ctrl;
  const _StatsGrid({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;
    final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
    final s = ctrl.stats;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 8,
      crossAxisSpacing: 8,
      childAspectRatio: 1.6,
      children: [
        if (user?.hasPermission(AppPermissions.canViewMonthlyRevenue) == true)
          StatCard(
            icon: Icons.currency_rupee,
            label: 'Monthly Revenue',
            value: fmt.format(s.monthlyRevenue),
            subtitle: s.currentMonth,
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => RevenueView(initialSelectedIndex: 1),
              ),
            ),
          ),
        StatCard(
          icon: Icons.people_outline_rounded,
          label: 'Total Clients',
          value: '${s.totalClients}',
          subtitle: 'clients',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ClientsView(initialSelectedIndex: 2),
            ),
          ),
        ),
        StatCard(
          icon: Icons.star_rounded,
          label: 'Rating',
          value: s.rating.toStringAsFixed(1),
          subtitle: '${s.reviewCount} reviews',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider(
                create: (_) => ReviewController(),
                child: const ReviewListScreen(),
              ),
            ),
          ),
        ),
        StatCard(
          icon: Icons.calendar_today_outlined,
          label: "Today's Bookings",
          value:
              '${ctrl.todayBookings.isNotEmpty ? ctrl.todayBookings.length : s.todayBookings}',
          subtitle: 'appointments',
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const BookingView(initialSelectedIndex: 3),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Quick Actions ────────────────────────────────────────────
class _QuickActions extends StatelessWidget {
  final actions = const [
    {'icon': Icons.person_add_alt_1, 'label': 'Add Client'},
    {'icon': Icons.calendar_today, 'label': 'New Booking'},
    {'icon': Icons.people, 'label': 'Staff'},
    {'icon': Icons.receipt_long, 'label': 'Create Invoice'},
    {'icon': Icons.event_note, 'label': 'Manage Bookings'},
    {'icon': Icons.shopping_bag_outlined, 'label': 'All Bills'},
  ];

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;

    final List<Map<String, dynamic>> availableActions = [];

    for (final action in actions) {
      final label = action['label'] as String;
      bool allowed = true;

      if (label == 'Add Client') {
        allowed = user?.canAccess(AppPermissions.canAddClient) ?? true;
      } else if (label == 'New Booking' || label == 'Manage Bookings') {
        allowed = user?.canAccess(AppPermissions.canViewBookings) ?? true;
      } else if (label == 'Staff') {
        allowed = user?.canAccess(AppPermissions.canManageEmployees, adminControl: AdminControls.staffManagement) ?? true;
      } else if (label == 'Create Invoice') {
        allowed = user?.canAccess(AppPermissions.canBillClient, adminControl: AdminControls.canCreateInvoice) ?? true;
      } else if (label == 'All Bills') {
        allowed = user?.canAccess(AppPermissions.canBillClient, adminControl: AdminControls.canViewInvoice) ?? true;
      }

      if (allowed) {
        availableActions.add(action);
      }
    }

    if (availableActions.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 14, left: 6, right: 6),
          child: Text(
            'Quick Actions',
            style: GoogleFonts.playfairDisplay(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        SizedBox(height: 8),

        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: availableActions.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 6,
            mainAxisSpacing: 6,
            childAspectRatio: 0.92,
          ),
          itemBuilder: (context, index) {
            final action = availableActions[index];

            return GestureDetector(
              onTap: () {
                // ADD CLIENT
                if (action['label'] == 'Add Client') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ClientsView(initialSelectedIndex: 2),
                    ),
                  );
                }
                // MANAGE BOOKINGS
                else if (action['label'] == 'Manage Bookings') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          const BookingView(initialSelectedIndex: 3),
                    ),
                  );
                } else if (action['label'] == 'New Booking') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ScheduleBookingView(),
                    ),
                  );
                } else if (action['label'] == 'Calendar') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CalendarView(initialSelectedIndex: 1),
                    ),
                  );
                } else if (action['label'] == 'AI Mentor') {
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

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => AiMentorScreen(initialSelectedIndex: 3),
                    ),
                  );
                } else if (action['label'] == 'Create Invoice') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => CreateInvoiceView()),
                  );
                } else if (action['label'] == 'Staff') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => EmployeeManagementView()),
                  );
                } else if (action['label'] == 'All Bills') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => InvoicesView()),
                  );
                }
              },
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      action['icon'] as IconData,
                      color: AppColors.purple500,
                      size: 24,
                    ),
                    const SizedBox(height: 4),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        action['label'] as String,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

// ── Today's Schedule ─────────────────────────────────────────
class _TodaySchedule extends StatelessWidget {
  final DashboardController ctrl;
  const _TodaySchedule({required this.ctrl});

  @override
  Widget build(BuildContext context) {
    final bookings = ctrl.todayBookings;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Today's Schedule",
              style: GoogleFonts.playfairDisplay(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const BookingView(initialSelectedIndex: 0),
                  ),
                );
              },
              child: Text(
                'View All',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (bookings.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: Column(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  color: Colors.white.withOpacity(0.8),
                  size: 36,
                ),
                const SizedBox(height: 10),
                const Text(
                  'No Schedule For Today',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'All upcoming appointments will appear here.',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: bookings.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = bookings[index];
              return Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF752FED).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            item.time.isNotEmpty ? item.time : 'Today',
                            style: const TextStyle(
                              color: Color(0xFF752FED),
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          if (item.totalDuration > 0)
                            Text(
                              '${item.totalDuration}m',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 11,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.clientName.isNotEmpty
                                ? item.clientName
                                : 'Client',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            item.service.isNotEmpty
                                ? item.service
                                : 'General Service',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '₹${item.totalPrice.toStringAsFixed(0)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Color(0xFF752FED),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: _getStatusColor(
                              item.status,
                            ).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            item.status.toUpperCase(),
                            style: TextStyle(
                              color: _getStatusColor(item.status),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'completed':
        return Colors.green[700]!;
      case 'pending':
        return Colors.orange[800]!;
      case 'cancelled':
        return Colors.red[700]!;
      default:
        return const Color(0xFF752FED);
    }
  }
}

// ── Loading / Error ───────────────────────────────────────────
class _LoadingCard extends StatelessWidget {
  const _LoadingCard();
  @override
  Widget build(BuildContext context) => const Center(
    child: Padding(
      padding: EdgeInsets.all(48),
      child: CircularProgressIndicator(color: Colors.white),
    ),
  );
}

class _ErrorCard extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorCard({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.red.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.withOpacity(0.4)),
      ),
      child: Column(
        children: [
          const Icon(Icons.error_outline, color: Colors.white, size: 32),
          const SizedBox(height: 8),
          Text(
            message,
            style: const TextStyle(color: Colors.white),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          ElevatedButton(
            onPressed: onRetry,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.white),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
