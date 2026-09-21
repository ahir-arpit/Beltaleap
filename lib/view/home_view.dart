import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:salon_app/controller/dashboard_controller.dart';
import 'package:salon_app/controller/client_controller.dart';
import 'package:salon_app/model/client_model.dart';
import 'package:salon_app/model/booking_model.dart' hide ClientModel;
import 'package:salon_app/controller/auth_controller.dart';
import 'package:salon_app/services/api_services.dart';
import 'package:salon_app/controller/review_controller.dart';
import 'package:salon_app/utils/app_colours.dart';
import 'package:salon_app/view/ai_menter_screen.dart';
import 'package:salon_app/view/booking_view.dart';
import 'package:salon_app/view/calender_view.dart';

import 'package:salon_app/view/client_view.dart';
import 'package:salon_app/view/create_invoice.dart';
import 'package:salon_app/view/invoice_view.dart';
import 'package:salon_app/utils/language_dialog.dart';
import 'package:salon_app/controller/language_controller.dart';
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
import 'package:salon_app/view/service_screen.dart';
import 'package:salon_app/view/support_tickets_screen.dart';
import 'package:salon_app/controller/support_controller.dart';
import 'package:salon_app/widgets/bottom_navigation.dart';
import 'package:salon_app/utils/permission_guard.dart';
import 'package:salon_app/widgets/permission_dialogs.dart';
import 'package:salon_app/services/booking_request_service.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int _selectedTab = 0;
  int _pendingRequestsCount = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DashboardController>().loadDashboard();
      context.read<ClientController>().loadClients();
      _fetchPendingRequestsCount();
    });
  }

  Future<void> _fetchPendingRequestsCount() async {
    try {
      final service = BookingRequestService();
      final pending = await service.getPendingRequests();
      if (mounted) {
        setState(() {
          _pendingRequestsCount = pending.length;
        });
      }
    } catch (_) {}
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
      extendBody: true,
      backgroundColor: AppColors.background,
      body: Consumer<DashboardController>(
        builder: (context, ctrl, _) {
          return RefreshIndicator(
            onRefresh: () async {
              await ctrl.refresh();
              if (context.mounted) {
                await context.read<ClientController>().loadClients();
                await _fetchPendingRequestsCount();
              }
            },
            color: AppColors.purple500,
            child: CustomScrollView(
              slivers: [
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _HeaderDelegate(
                    user: ctrl.user,
                    pendingRequestsCount: _pendingRequestsCount,
                    onRequestModalDismissed: _fetchPendingRequestsCount,
                  ),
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
                        const SizedBox(height: 8),
                        _QuickActions(),
                        const SizedBox(height: 8),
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
            final user = context.read<AuthController>().user;
            if (user != null) {
              final allowed = checkPermission(
                context: context,
                user: user,
                permission: AppPermissions.canUseCalendarAI,
                adminControl: AdminControls.calendarAI,
                deniedMessage: 'You do not have permission to access Calendar AI',
                disabledMessage: 'Calendar AI features have been disabled',
              );
              if (!allowed) return;
            }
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
  final int pendingRequestsCount;
  final VoidCallback? onRequestModalDismissed;

  _HeaderDelegate({
    required this.user,
    this.pendingRequestsCount = 0,
    this.onRequestModalDismissed,
  });

  @override
  double get minExtent => 90;

  @override
  double get maxExtent => 130;

  @override
  bool shouldRebuild(_HeaderDelegate old) =>
      old.user != user || old.pendingRequestsCount != pendingRequestsCount;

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
                  child: Text(
                    context.watch<LanguageController>().isMarathi ? '🇮🇳' : '🇬🇧',
                    style: const TextStyle(fontSize: 18),
                  ),
                  onTap: () => showLanguageSelectionDialog(context),
                ),
                const SizedBox(width: 8),
                // ── Notification icon — opens Booking Requests Modal ──
                _HeaderBtn(
                  icon: Icons.notifications_none_rounded,
                  badgeCount: pendingRequestsCount,
                  onTap: () {
                    final currentUser = context.read<AuthController>().user;
                    if (currentUser != null) {
                      final allowed = checkPermission(
                        context: context,
                        user: currentUser,
                        permission: AppPermissions.canViewBookingRequests,
                        deniedMessage: 'You do not have permission to view booking requests',
                        disabledMessage: 'Booking request viewing has been disabled',
                      );
                      if (!allowed) return;
                    }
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
                    ).then((_) {
                      if (onRequestModalDismissed != null) {
                        onRequestModalDismissed!();
                      }
                    });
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
  final int badgeCount;

  const _HeaderBtn({
    this.icon,
    this.child,
    required this.onTap,
    this.badgeCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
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
          if (badgeCount > 0)
            Positioned(
              top: -2,
              right: -2,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444),
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.white, width: 1.5),
                ),
                constraints: const BoxConstraints(
                  minWidth: 18,
                  minHeight: 18,
                ),
                child: Center(
                  child: Text(
                    badgeCount > 99 ? '99+' : '$badgeCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      height: 1,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ── Revenue Card ─────────────────────────────────────────────
class _RevenueCard extends StatefulWidget {
  final DashboardController ctrl;
  const _RevenueCard({required this.ctrl});

  @override
  State<_RevenueCard> createState() => _RevenueCardState();
}

class _RevenueCardState extends State<_RevenueCard> {
  String _selectedFilterLabel = 'Today';
  String _selectedFilterKey = 'today';
  double? _filteredRevenue;
  double? _filteredPercentChange;
  bool _isFetchingFilter = false;

  DateTime? _customStartDate;
  String _customDateInputText = 'dd-mm-yyyy';

  final List<Map<String, String>> _filterOptions = [
    {'label': 'Today', 'key': 'today', 'sub': 'from yesterday'},
    {'label': 'Yesterday', 'key': 'yesterday', 'sub': 'from previous day'},
    {'label': 'This Week', 'key': 'thisWeek', 'sub': 'from last week'},
    {'label': 'This Month', 'key': 'thisMonth', 'sub': 'from last month'},
    {'label': 'This Year', 'key': 'thisYear', 'sub': 'from last year'},
    {'label': 'Custom Date', 'key': 'custom', 'sub': 'growth'},
  ];

  Future<void> _fetchRevenueForCustomDate(DateTime picked) async {
    setState(() {
      _customStartDate = picked;
      _customDateInputText = DateFormat('dd-MM-yyyy').format(picked);
      _isFetchingFilter = true;
    });

    try {
      final date = DateFormat('yyyy-MM-dd').format(picked);
      debugPrint('CUSTOM REVENUE DATE => $date');

      double revenue = 0.0;
      double growth = 0.0;
      bool fetchedSuccess = false;

      // 1. Primary: GET /api/dashboard/revenue?filter=custom&date=YYYY-MM-DD
      try {
        final data = await ApiService.fetchRevenueData(
          filter: 'custom',
          date: date,
        );
        debugPrint('CUSTOM REVENUE RESPONSE => $data');

        final totalVal = (data['total'] as num?)?.toDouble() ??
            (data['revenue'] as num?)?.toDouble() ??
            double.tryParse(data['total']?.toString() ?? '');
        if (totalVal != null) {
          revenue = totalVal;
          growth = (data['growth'] as num?)?.toDouble() ??
              (data['percentChange'] as num?)?.toDouble() ??
              0.0;
          fetchedSuccess = true;
        }
      } catch (e) {
        debugPrint('fetchRevenueData error => $e');
      }

      // 2. Secondary: GET /api/dashboard/all-revenue (Transactions breakdown)
      if (!fetchedSuccess || revenue == 0.0) {
        try {
          final data = await ApiService.fetchAllRevenue();
          final monthlyData = data['monthlyData'] as List? ?? [];
          double transRevenue = 0.0;
          bool foundAnyTrans = false;

          for (final month in monthlyData) {
            if (month is! Map) continue;
            final transactions = month['transactions'] as List? ?? [];
            for (final transaction in transactions) {
              if (transaction is! Map) continue;
              final rawDate = transaction['date']?.toString();
              if (rawDate == null || rawDate.isEmpty) continue;
              final transactionDate = DateTime.tryParse(rawDate);
              if (transactionDate == null) continue;

              final localDate = transactionDate.toLocal();
              final transactionDateString =
                  DateFormat('yyyy-MM-dd').format(localDate);

              if (transactionDateString != date) continue;

              final status =
                  transaction['status']?.toString().toLowerCase().trim();
              if (status != null && status != 'paid') continue;

              final amount = (transaction['amount'] as num?)?.toDouble() ??
                  double.tryParse(transaction['amount']?.toString() ?? '') ??
                  0.0;

              transRevenue += amount;
              foundAnyTrans = true;
            }
          }

          if (foundAnyTrans) {
            revenue = transRevenue;
            growth = 0.0;
            fetchedSuccess = true;
          }
        } catch (e) {
          debugPrint('fetchAllRevenue error => $e');
        }
      }

      // 3. Fallback: Manual invoice fallback calculation
      if (!fetchedSuccess || revenue == 0.0) {
        try {
          final invoices = await ApiService.fetchInvoices();
          double sum = 0.0;
          for (final inv in invoices) {
            if (inv is Map) {
              final map = Map<String, dynamic>.from(inv);
              final rawDate =
                  map['createdAt']?.toString() ?? map['date']?.toString();
              if (rawDate != null && rawDate.isNotEmpty) {
                bool matches = false;
                if (rawDate.startsWith(date) || rawDate.contains(date)) {
                  matches = true;
                } else {
                  final dt = DateTime.tryParse(rawDate);
                  if (dt != null) {
                    final utcStr = DateFormat('yyyy-MM-dd').format(dt.toUtc());
                    final locStr = DateFormat('yyyy-MM-dd').format(dt);
                    if (utcStr == date || locStr == date) matches = true;
                  }
                }

                if (matches) {
                  double getVal(dynamic v) {
                    if (v is num) return v.toDouble();
                    if (v != null) {
                      final p = double.tryParse(v.toString());
                      if (p != null) return p;
                    }
                    return 0.0;
                  }

                  double val = getVal(map['total']);
                  if (val <= 0) val = getVal(map['subtotal']);
                  if (val <= 0) val = getVal(map['amountPaid']);
                  if (val <= 0 && map['items'] is List) {
                    for (final item in map['items']) {
                      if (item is Map) {
                        val += getVal(item['total'] ?? item['price']);
                      }
                    }
                  }
                  sum += val;
                }
              }
            }
          }
          if (sum > 0) {
            revenue = sum;
            growth = 100.0;
          }
        } catch (_) {}
      }

      debugPrint('FINAL REVENUE [$date] => ₹$revenue, growth => $growth%');

      if (mounted) {
        setState(() {
          _filteredRevenue = revenue;
          _filteredPercentChange = growth;
        });
      }
    } catch (e) {
      debugPrint('Custom date revenue error: $e');
    } finally {
      if (mounted) setState(() => _isFetchingFilter = false);
    }
  }

  Future<void> _pickCustomDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _customStartDate ?? DateTime(2026, 9, 1),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF9333EA),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked == null) return;
    await _fetchRevenueForCustomDate(picked);
  }

  Future<void> _selectFilter(Map<String, String> option) async {
    if (option['key'] == 'custom') {
      final dateToUse = _customStartDate ?? DateTime(2026, 9, 1);
      setState(() {
        _selectedFilterLabel = 'Custom Date';
        _selectedFilterKey = 'custom';
      });
      await _fetchRevenueForCustomDate(dateToUse);
      return;
    } else {
      setState(() {
        _selectedFilterLabel = option['label']!;
        _selectedFilterKey = option['key']!;
        _isFetchingFilter = true;
      });
    }

    double extractRevenue(Map<String, dynamic> map) {
      final candidates = [
        map['total'],
        map['revenue'],
        map['totalRevenue'],
        map['totalAmount'],
        map['amount'],
        if (map['data'] is Map) map['data']['total'],
        if (map['data'] is Map) map['data']['revenue'],
        if (map['data'] is Map) map['data']['totalRevenue'],
      ];
      for (final c in candidates) {
        if (c != null && c is num) return c.toDouble();
      }
      return 0.0;
    }

    double extractPercent(Map<String, dynamic> map) {
      final candidates = [
        map['percentChange'],
        map['growth'],
        map['percentage'],
        if (map['data'] is Map) map['data']['percentChange'],
        if (map['data'] is Map) map['data']['growth'],
      ];
      for (final c in candidates) {
        if (c != null && c is num) return c.toDouble();
      }
      return 0.0;
    }

    try {
      final data = await ApiService.fetchRevenueData(filter: _selectedFilterKey);
      if (mounted) {
        setState(() {
          _filteredRevenue = extractRevenue(data);
          _filteredPercentChange = extractPercent(data);
        });
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isFetchingFilter = false);
    }
  }

  void _showFilterSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: _filterOptions.map((opt) {
              final isSelected = opt['label'] == _selectedFilterLabel ||
                  opt['key'] == _selectedFilterKey;
              return InkWell(
                onTap: () {
                  Navigator.pop(ctx);
                  _selectFilter(opt);
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  margin: const EdgeInsets.only(bottom: 6),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF9333EA)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    opt['label']!,
                    style: TextStyle(
                      color:
                          isSelected ? Colors.white : const Color(0xFF374151),
                      fontSize: 14,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.w500,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
    final stats = widget.ctrl.stats;
    final currentRevenue = _filteredRevenue ??
        (_selectedFilterKey == 'today'
            ? stats.todayRevenue
            : stats.monthlyRevenue);
    final currentPercent = _filteredPercentChange ?? stats.percentChange;
    final currentSub = _filterOptions.firstWhere(
      (o) => o['key'] == _selectedFilterKey,
      orElse: () => _filterOptions[0],
    )['sub']!;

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
                  GestureDetector(
                    onTap: _showFilterSheet,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _selectedFilterLabel,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.keyboard_arrow_down,
                          color: Colors.white.withOpacity(0.9),
                          size: 18,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  if (_isFetchingFilter)
                    const SizedBox(
                      height: 32,
                      width: 32,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      ),
                    )
                  else
                    Text(
                      fmt.format(currentRevenue),
                      style: GoogleFonts.montserrat(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  Text(
                    '${currentPercent >= 0 ? '+' : ''}${currentPercent.toStringAsFixed(1)}% $currentSub',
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
          if (_selectedFilterKey == 'custom') ...[
            const SizedBox(height: 12),
            GestureDetector(
              onTap: _pickCustomDate,
              child: Container(
                width: double.infinity,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _customDateInputText,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const Icon(
                      Icons.calendar_today_outlined,
                      color: Colors.white,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
          ],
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

  void _showCelebrationDialog(
    BuildContext context,
    List<ClientModel> birthdays,
    List<ClientModel> anniversaries,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.cake, color: Color(0xFFEC4899), size: 24),
                  const SizedBox(width: 10),
                  const Text(
                    "Today's Celebrations",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              ...birthdays.map((c) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFFCE7F3),
                      child: Icon(Icons.cake, color: Color(0xFFEC4899)),
                    ),
                    title: Text(
                      '${c.name} 🎂',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    subtitle: const Text(
                      'Birthday Today',
                      style: TextStyle(
                        color: Color(0xFFEC4899),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.call, color: Color(0xFFEC4899)),
                      onPressed: () async {
                        final uri = Uri.parse('tel:${c.phone}');
                        if (await canLaunchUrl(uri)) await launchUrl(uri);
                      },
                    ),
                  )),
              ...anniversaries.map((c) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: Color(0xFFFFE4E6),
                      child: Icon(Icons.favorite, color: Color(0xFFF43F5E)),
                    ),
                    title: Text(
                      '${c.name} 💍',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    subtitle: const Text(
                      'Anniversary Today',
                      style: TextStyle(
                        color: Color(0xFFF43F5E),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.call, color: Color(0xFFF43F5E)),
                      onPressed: () async {
                        final uri = Uri.parse('tel:${c.phone}');
                        if (await canLaunchUrl(uri)) await launchUrl(uri);
                      },
                    ),
                  )),
            ],
          ),
        );
      },
    );
  }

  Widget _buildCountBadge({
    required IconData icon,
    required Color color,
    required int count,
  }) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 13,
          ),
        ),
        if (count > 1)
          Positioned(
            top: -4,
            right: -4,
            child: Container(
              padding: const EdgeInsets.all(2),
              constraints: const BoxConstraints(
                minWidth: 14,
                minHeight: 14,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: color, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.2),
                    blurRadius: 2,
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: color,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    height: 1,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthController>().user;
    final clientCtrl = context.watch<ClientController>();
    final fmt = NumberFormat.currency(locale: 'en_IN', symbol: '₹');
    final s = ctrl.stats;

    final birthdays = clientCtrl.todaysBirthdays;
    final anniversaries = clientCtrl.todaysAnniversaries;
    final hasCelebration = birthdays.isNotEmpty || anniversaries.isNotEmpty;

    Widget? celebrationBadge;
    if (hasCelebration) {
      celebrationBadge = GestureDetector(
        onTap: () => _showCelebrationDialog(context, birthdays, anniversaries),
        child: Padding(
          padding: const EdgeInsets.only(top: 4, right: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (birthdays.isNotEmpty)
                _buildCountBadge(
                  icon: Icons.cake,
                  color: const Color(0xFFEC4899),
                  count: birthdays.length,
                ),
              if (birthdays.isNotEmpty && anniversaries.isNotEmpty)
                const SizedBox(width: 8),
              if (anniversaries.isNotEmpty)
                _buildCountBadge(
                  icon: Icons.favorite,
                  color: const Color(0xFFF43F5E),
                  count: anniversaries.length,
                ),
            ],
          ),
        ),
      );
    }

    final statCards = <Widget>[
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
        onTap: () {
          final user = context.read<AuthController>().user;
          if (user != null) {
            final allowed = checkPermission(
              context: context,
              user: user,
              permission: AppPermissions.canManageReviews,
              deniedMessage: 'You do not have permission to manage reviews',
              disabledMessage: 'Review management has been disabled',
            );
            if (!allowed) return;
          }
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider(
                create: (_) => ReviewController(),
                child: const ReviewListScreen(),
              ),
            ),
          );
        },
      ),
      StatCard(
        icon: Icons.calendar_today_outlined,
        label: "Today's Bookings",
        value:
            '${ctrl.todayBookings.isNotEmpty ? ctrl.todayBookings.length : s.todayBookings}',
        subtitle: 'appointments',
        trailing: celebrationBadge,
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const BookingView(initialSelectedIndex: 3),
          ),
        ),
      ),
    ];

    final rows = <Widget>[];
    for (int i = 0; i < statCards.length; i += 2) {
      if (i > 0) rows.add(const SizedBox(height: 6));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: statCards[i]),
              const SizedBox(width: 6),
              Expanded(
                child: (i + 1 < statCards.length)
                    ? statCards[i + 1]
                    : const SizedBox(),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: rows,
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
    {'icon': Icons.support_agent_rounded, 'label': 'Support'},
    {'icon': Icons.design_services_outlined, 'label': 'Services'},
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
      } else if (label == 'Services') {
        allowed = user?.canAccess(AppPermissions.canAddService) ?? true;
      } else if (label == 'Support') {
        allowed = true;
      }

      if (allowed) {
        availableActions.add(action);
      }
    }

    if (availableActions.isEmpty) {
      return const SizedBox.shrink();
    }

    final actionRows = <Widget>[];
    for (int i = 0; i < availableActions.length; i += 4) {
      final chunk = availableActions.sublist(
        i,
        i + 4 > availableActions.length ? availableActions.length : i + 4,
      );
      if (i > 0) actionRows.add(const SizedBox(height: 8));
      actionRows.add(
        Row(
          children: [
            for (int j = 0; j < 4; j++) ...[
              if (j > 0) const SizedBox(width: 6),
              Expanded(
                child: j < chunk.length
                    ? _buildActionTile(context, chunk[j])
                    : const SizedBox(),
              ),
            ],
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2, left: 6, right: 6),
          child: Text(
            'Quick Actions',
            style: GoogleFonts.playfairDisplay(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Column(
          mainAxisSize: MainAxisSize.min,
          children: actionRows,
        ),
      ],
    );
  }

  Widget _buildActionTile(BuildContext context, Map<String, dynamic> action) {
    return GestureDetector(
      onTap: () {
        if (action['label'] == 'Add Client') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ClientsView(initialSelectedIndex: 2),
            ),
          );
        } else if (action['label'] == 'Manage Bookings') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const BookingView(initialSelectedIndex: 3),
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
        } else if (action['label'] == 'Support') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider(
                create: (_) => SupportController(),
                child: const SupportTicketsScreen(),
              ),
            ),
          );
        } else if (action['label'] == 'Services') {
          final user = context.read<AuthController>().user;
          if (user != null) {
            final allowed = checkPermission(
              context: context,
              user: user,
              permission: AppPermissions.canAddService,
              deniedMessage: 'You do not have permission to manage services',
              disabledMessage: 'Service management has been disabled',
            );
            if (!allowed) return;
          }

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ServicesProductScreen(),
            ),
          );
        }
      },
      child: Container(
        height: 72,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              action['icon'] as IconData,
              color: AppColors.purple500,
              size: 21,
            ),
            const SizedBox(height: 3),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  action['label'] as String,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.black87,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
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
              final phone = item.client.phone.isNotEmpty
                  ? item.client.phone
                  : item.clientPhone;
              final clientName = item.clientName.isNotEmpty
                  ? item.clientName
                  : (item.client.name.isNotEmpty ? item.client.name : 'Client');
              final serviceName = item.service.isNotEmpty
                  ? item.service
                  : 'General Service';
              final statusColor = _getStatusColor(item.status);
              final statusBgColor = _getStatusBgColor(item.status);

              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF752FED).withOpacity(0.08),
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
                                  clientName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    color: Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  serviceName,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.grey[700],
                                  ),
                                ),
                                if (phone.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    phone,
                                    style: TextStyle(
                                      color: Colors.grey[500],
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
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
                                  color: statusBgColor,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  item.status.toUpperCase(),
                                  style: TextStyle(
                                    color: statusColor,
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    // Action Buttons Row (Call, Status, Delete)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: Colors.grey.withOpacity(0.12),
                          ),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              _buildCardActionButton(
                                icon: Icons.phone_rounded,
                                label: 'Call',
                                textColor: const Color(0xFF2563EB),
                                onTap: () async {
                                  if (phone.isNotEmpty) {
                                    final uri = Uri.parse('tel:$phone');
                                    if (await canLaunchUrl(uri)) {
                                      await launchUrl(uri);
                                    }
                                  }
                                },
                              ),
                              const SizedBox(width: 16),
                              _buildCardActionButton(
                                icon: Icons.sync_rounded,
                                label: 'Status',
                                textColor: const Color(0xFF752FED),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const BookingView(
                                        initialSelectedIndex: 0,
                                      ),
                                    ),
                                  );
                                },
                              ),
                              const SizedBox(width: 16),
                              _buildCardActionButton(
                                icon: Icons.delete_outline_rounded,
                                label: 'Delete',
                                textColor: const Color(0xFFDC2626),
                                onTap: () =>
                                    _showDeleteDialog(context, item, ctrl),
                              ),
                            ],
                          ),
                          Icon(
                            Icons.chevron_right_rounded,
                            color: Colors.grey[400],
                            size: 18,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
      ],
    );
  }

  Widget _buildCardActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? textColor,
  }) {
    final finalColor = textColor ?? Colors.grey[700]!;
    return GestureDetector(
      onTap: onTap,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: finalColor, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: finalColor,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteDialog(
    BuildContext context,
    BookingModel item,
    DashboardController ctrl,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Appointment'),
        content: Text(
          'Are you sure you want to delete appointment for ${item.clientName.isNotEmpty ? item.clientName : item.client.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              await ctrl.cancelBooking(item.id);
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'completed':
        return const Color(0xFF15803D);
      case 'scheduled':
        return const Color(0xFF0F766E);
      case 'pending':
        return const Color(0xFFB45309);
      case 'cancelled':
        return const Color(0xFFB91C1C);
      default:
        return const Color(0xFF752FED);
    }
  }

  Color _getStatusBgColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'completed':
        return const Color(0xFFDCFCE7);
      case 'scheduled':
        return const Color(0xFFCCFBF1);
      case 'pending':
        return const Color(0xFFFEF3C7);
      case 'cancelled':
        return const Color(0xFFFEE2E2);
      default:
        return const Color(0xFF752FED).withOpacity(0.12);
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
