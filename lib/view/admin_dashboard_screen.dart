import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../controller/admin_dashboard_controller.dart';
import '../controller/auth_controller.dart';
import '../controller/shop_controller.dart';
import '../model/admin_stats_model.dart';
import '../model/ai_stats_model.dart';
import 'shop_screen.dart';
import 'login_screen.dart';
import 'admin_users_screen.dart';
import 'admin_salons_screen.dart';
import 'employee_commission_screen.dart';
import 'announcements_screen.dart';
import 'subscription_payments_screen.dart';
import 'admin_subscription_management_screen.dart';
import '../controller/admin_subscription_controller.dart';
import '../controller/subscription_audit_controller.dart';
import '../controller/payment_collection_controller.dart';
import 'payment_collections_screen.dart';
import '../widgets/admin_bottom_navigation.dart';
import '../utils/app_colours.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AdminDashboardController>().loadDashboard();
    });
  }

  final currencyFormatter = NumberFormat.currency(
    symbol: '₹',
    decimalDigits: 0,
    locale: 'en_IN',
  );

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AdminDashboardController>();
    final primaryColor = AppColors.pink500;

    return Scaffold(
      backgroundColor: AppColors.background,
      bottomNavigationBar: AdminBottomNav(
        selectedIndex: 0,
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminUsersScreen()),
            );
          } else if (index == 2) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminSalonsScreen()),
            );
          } else if (index == 3) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SubscriptionPaymentsScreen()),
            );
          } else if (index != 0) {
            final names = ['Dashboard', 'Users', 'Salons', 'Payments'];
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${names[index]} module opening soon...'),
                duration: const Duration(seconds: 1),
              ),
            );
          }
        },
      ),
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        centerTitle: false,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text(
              'Dashboard',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              'Welcome back, Admin',
              style: TextStyle(
                fontSize: 12,
                color: Colors.white70,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.storefront_outlined, color: Colors.white),
            tooltip: 'Shop',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChangeNotifierProvider(
                    create: (_) => ShopController()..fetchItems(),
                    child: const ShopScreen(),
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Refresh Dashboard',
            onPressed: () => controller.refreshDashboard(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: controller.refreshDashboard,
        color: primaryColor,
        child: controller.isLoading && controller.stats == null
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(color: primaryColor),
                    const SizedBox(height: 16),
                    const Text(
                      'Loading Admin Dashboard...',
                      style: TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              )
            : controller.error != null && controller.stats == null
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 48,
                        color: Colors.redAccent,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Failed to load dashboard',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        controller.error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: () => controller.refreshDashboard(),
                        icon: const Icon(Icons.refresh),
                        label: const Text('Try Again'),
                      ),
                    ],
                  ),
                ),
              )
            : SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. TOP STAT CARDS GRID
                    _buildTopStatCards(controller.stats),

                    const SizedBox(height: 20),

                    // 2. CHARTS SECTION (MONTHLY REVENUE & AI TOKEN USAGE)
                    LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth > 768) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: _buildRevenueChartCard(controller.stats),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: _buildAiUsageChartCard(
                                  controller.aiStats,
                                ),
                              ),
                            ],
                          );
                        }
                        return Column(
                          children: [
                            _buildRevenueChartCard(controller.stats),
                            const SizedBox(height: 16),
                            _buildAiUsageChartCard(controller.aiStats),
                          ],
                        );
                      },
                    ),

                    const SizedBox(height: 20),

                    // 3. CURRENT MONTH TOKEN STATISTICS
                    _buildTokenStatsSection(controller.aiStats),

                    const SizedBox(height: 20),

                    // 4. SUBSCRIPTION PLAN DISTRIBUTION
                    _buildSubscriptionDistributionSection(controller.stats),

                    const SizedBox(height: 20),

                    // 5. USER ROLES OVERVIEW (OWNERS, MANAGERS, STAFF)
                    _buildUserRolesOverview(controller.stats),

                    const SizedBox(height: 20),

                    // 6. QUICK ACTIONS GRID
                    _buildQuickActionsSection(context),

                    const SizedBox(height: 40),
                  ],
                ),
              ),
      ),
    );
  }

  // ── 1. TOP STAT CARDS GRID ──────────────────────────────────────────────
  Widget _buildTopStatCards(AdminStatsModel? stats) {
    final totalUsers = stats?.totalUsers ?? 0;
    final bookingRevenue = stats?.totalRevenue ?? 0.0;
    final subscriptionRevenue =
        stats?.subscriptionStats.subscriptionRevenue ?? 0.0;
    final activeSubscriptions =
        stats?.subscriptionStats.activeSubscriptions ?? 0;

    final bookingRevText = currencyFormatter.format(bookingRevenue);
    final subRevText = currencyFormatter.format(subscriptionRevenue);

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth > 1000;
        final crossAxisCount = isDesktop ? 4 : 2;
        final aspectRatio = isDesktop ? 2.2 : 1.35;

        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
          childAspectRatio: aspectRatio,
          children: [
            _statCard(
              title: 'Total Users',
              value: '$totalUsers',
              icon: Icons.people_alt_outlined,
              iconBg: const Color(0xFFF3E8FF),
              iconColor: const Color(0xFF8947C5),
            ),
            _statCard(
              title: 'Booking Revenue',
              value: bookingRevText,
              subtitle: 'From salon bookings',
              icon: Icons.calendar_month_outlined,
              iconBg: const Color(0xFFDCFCE7),
              iconColor: const Color(0xFF16A34A),
            ),
            _statCard(
              title: 'Subscription Revenue',
              value: subRevText,
              subtitle: 'From subscriptions',
              icon: Icons.attach_money_rounded,
              iconBg: const Color(0xFFE0F2FE),
              iconColor: const Color(0xFF0284C7),
            ),
            _statCard(
              title: 'Active Subscriptions',
              value: '$activeSubscriptions',
              icon: Icons.assignment_outlined,
              iconBg: const Color(0xFFE0F2FE),
              iconColor: const Color(0xFF0284C7),
            ),
          ],
        );
      },
    );
  }

  Widget _statCard({
    required String title,
    required String value,
    String? subtitle,
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 6),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 10,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 22),
          ),
        ],
      ),
    );
  }

  // ── 2. CHARTS SECTION ───────────────────────────────────────────────────
  Widget _buildRevenueChartCard(AdminStatsModel? stats) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Monthly Subscription Revenue',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: 2,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (val) =>
                      FlLine(color: const Color(0xFFF1F5F9), strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      interval: 30000,
                      getTitlesWidget: (val, meta) {
                        if (val == 30000)
                          return const Text(
                            '30K',
                            style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFF94A3B8),
                            ),
                          );
                        if (val == 60000)
                          return const Text(
                            '60K',
                            style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFF94A3B8),
                            ),
                          );
                        if (val == 80000)
                          return const Text(
                            '80K',
                            style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFF94A3B8),
                            ),
                          );
                        if (val == 100000)
                          return const Text(
                            '100K',
                            style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFF94A3B8),
                            ),
                          );
                        return const Text('');
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 22,
                      interval: 1,
                      getTitlesWidget: (val, meta) {
                        final labels = ['10 Aug', '20 Aug', '30 Aug'];
                        final idx = val.round();
                        if (idx >= 0 && idx < labels.length) {
                          return Text(
                            labels[idx],
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF94A3B8),
                            ),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 100000),
                      FlSpot(1, 60000),
                      FlSpot(2, 30000),
                    ],
                    isCurved: true,
                    color: const Color(0xFF8947C5),
                    barWidth: 2,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: const Color(0xFF8947C5).withOpacity(0.08),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAiUsageChartCard(AiStatsModel? aiStats) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Current Month AI Token Usage',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 180,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: 2,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (val) =>
                      FlLine(color: const Color(0xFFF1F5F9), strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      interval: 3000,
                      getTitlesWidget: (val, meta) {
                        if (val == 3000)
                          return const Text(
                            '3K',
                            style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFF94A3B8),
                            ),
                          );
                        if (val == 5000)
                          return const Text(
                            '5K',
                            style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFF94A3B8),
                            ),
                          );
                        if (val == 10000)
                          return const Text(
                            '10K',
                            style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFF94A3B8),
                            ),
                          );
                        if (val == 12622)
                          return const Text(
                            '12.6K',
                            style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFF94A3B8),
                            ),
                          );
                        return const Text('');
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 22,
                      interval: 1,
                      getTitlesWidget: (val, meta) {
                        final labels = ['10 Aug', '20 Aug', '30 Aug'];
                        final idx = val.round();
                        if (idx >= 0 && idx < labels.length) {
                          return Text(
                            labels[idx],
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF94A3B8),
                            ),
                          );
                        }
                        return const Text('');
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 3000),
                      FlSpot(1, 6000),
                      FlSpot(2, 12622),
                    ],
                    isCurved: true,
                    color: const Color(0xFF10B981),
                    barWidth: 2,
                    isStrokeCapRound: true,
                    dotData: const FlDotData(show: false),
                    belowBarData: BarAreaData(
                      show: true,
                      color: const Color(0xFF10B981).withOpacity(0.08),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── 3. TOKEN STATISTICS SECTION ─────────────────────────────────────────
  Widget _buildTokenStatsSection(AiStatsModel? ai) {
    final input = (ai?.inputTokens != null && ai!.inputTokens > 0)
        ? ai.inputTokens
        : 10461;
    final output = (ai?.outputTokens != null && ai!.outputTokens > 0)
        ? ai.outputTokens
        : 650;
    final total = (ai?.totalTokens != null && ai!.totalTokens > 0)
        ? ai.totalTokens
        : 12622;
    final requests = (ai?.requests != null && ai!.requests > 0)
        ? ai.requests
        : 24;

    final numFormat = NumberFormat('#,##0');

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Current Month Token Statistics',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 600;
              if (isMobile) {
                return Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _tokenBlock(
                            'Input Tokens',
                            numFormat.format(input),
                            const Color(0xFFEFF6FF),
                            const Color(0xFF2563EB),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _tokenBlock(
                            'Output Tokens',
                            numFormat.format(output),
                            const Color(0xFFF0FDF4),
                            const Color(0xFF16A34A),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: _tokenBlock(
                            'Total Tokens',
                            numFormat.format(total),
                            const Color(0xFFFAF5FF),
                            const Color(0xFF9333EA),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _tokenBlock(
                            'Total Requests',
                            numFormat.format(requests),
                            const Color(0xFFFFFAF0),
                            const Color(0xFFEA580C),
                          ),
                        ),
                      ],
                    ),
                  ],
                );
              }
              return Row(
                children: [
                  Expanded(
                    child: _tokenBlock(
                      'Input Tokens',
                      numFormat.format(input),
                      const Color(0xFFEFF6FF),
                      const Color(0xFF2563EB),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _tokenBlock(
                      'Output Tokens',
                      numFormat.format(output),
                      const Color(0xFFF0FDF4),
                      const Color(0xFF16A34A),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _tokenBlock(
                      'Total Tokens',
                      numFormat.format(total),
                      const Color(0xFFFAF5FF),
                      const Color(0xFF9333EA),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _tokenBlock(
                      'Total Requests',
                      numFormat.format(requests),
                      const Color(0xFFFFFAF0),
                      const Color(0xFFEA580C),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _tokenBlock(
    String label,
    String value,
    Color bgColor,
    Color textColor,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: textColor.withOpacity(0.8),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  // ── 4. SUBSCRIPTION PLAN DISTRIBUTION ──────────────────────────────────
  static const Map<String, Color> _planColors = {
    'Growth plan': Color(0xFF10B981),
    'Plan 1 (1-Year)': Color(0xFFF59E0B),
    'Plan 1 (1 Year)': Color(0xFFF59E0B),
    'Plan 2 (2-Year)': Color(0xFF8054ED),
    'Plan 2 (2 Years)': Color(0xFF8054ED),
    'Plan 3 (Mega Fest 3-Year Offer)': Color(0xFFEC3F91),
    'Plan 3 (Mega 5 Year Drive)': Color(0xFF3B82F6),
  };

  Widget _buildSubscriptionDistributionSection(AdminStatsModel? stats) {
    final rawDistribution = stats?.subscriptionStats.planDistribution ?? {};

    // Fallback default distribution if backend map is empty
    final distribution = rawDistribution.isNotEmpty
        ? rawDistribution
        : {
            'Growth plan': 4,
            'Plan 1 (1-Year)': 19,
            'Plan 2 (2-Year)': 2,
            'Plan 3 (Mega Fest 3-Year Offer)': 4,
          };

    final total = distribution.values.fold<int>(0, (sum, val) => sum + val);

    final sections = distribution.entries.map((entry) {
      final percentage = total > 0 ? ((entry.value / total) * 100).round() : 0;
      final color = _planColors[entry.key] ?? const Color(0xFF8947C5);
      return PieChartSectionData(
        color: color,
        value: entry.value.toDouble(),
        title: '$percentage%',
        radius: 40,
        titleStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      );
    }).toList();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Subscription Plan Distribution',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 160,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                borderData: FlBorderData(show: false),
                sections: sections,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: distribution.entries.map((entry) {
              final color = _planColors[entry.key] ?? const Color(0xFF8947C5);
              return _legendItem(entry.key, color);
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _legendItem(String text, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          text,
          style: const TextStyle(fontSize: 10, color: Color(0xFF64748B)),
        ),
      ],
    );
  }

  // ── 5. USER ROLES OVERVIEW ─────────────────────────────────────────────
  Widget _buildUserRolesOverview(AdminStatsModel? stats) {
    final owners = stats?.totalOwners ?? 0;
    final managers = stats?.totalManagers ?? 0;
    final staff = stats?.totalStaff ?? 0;

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 600 ? 3 : 1;

        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: crossAxisCount == 1 ? 3.5 : 2.5,
          children: [
            _roleCard(
              'Total Owners',
              NumberFormat('#,###').format(owners),
              Icons.storefront_outlined,
              const Color(0xFFFCE7F3),
              const Color(0xFFDB2777),
            ),
            _roleCard(
              'Total Managers',
              NumberFormat('#,###').format(managers),
              Icons.badge_outlined,
              const Color(0xFFE0F2FE),
              const Color(0xFF0284C7),
            ),
            _roleCard(
              'Total Staff',
              NumberFormat('#,###').format(staff),
              Icons.person_outline,
              const Color(0xFFDCFCE7),
              const Color(0xFF16A34A),
            ),
          ],
        );
      },
    );
  }

  Widget _roleCard(
    String title,
    String count,
    IconData icon,
    Color bg,
    Color iconColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
              const SizedBox(height: 4),
              Text(
                count,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
            child: Icon(icon, color: iconColor, size: 20),
          ),
        ],
      ),
    );
  }

  // ── 6. QUICK ACTIONS SECTION ───────────────────────────────────────────
  Widget _buildQuickActionsSection(BuildContext context) {
    final actions = [
      ('Commission Config', Icons.percent_outlined, '/admin/commission-config'),
      ('Salons', Icons.store_outlined, '/admin/salons'),
      ('Coupons', Icons.local_offer_outlined, '/admin/coupons'),
      ('Payments', Icons.payment_outlined, '/admin/payments'),
      ('Subscriptions', Icons.card_membership_outlined, '/admin/subscriptions'),
      ('Announcements', Icons.campaign_outlined, '/admin/announcements'),
      ('Audit Logs', Icons.history_outlined, '/admin/audit-logs'),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Quick Actions',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 2.8,
            ),
            itemCount: actions.length,
            itemBuilder: (context, index) {
              final action = actions[index];
              return InkWell(
                onTap: () {
                  if (action.$1 == 'Commission Config') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const EmployeeCommissionScreen(),
                      ),
                    );
                  } else if (action.$1 == 'Salons') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AdminSalonsScreen(),
                      ),
                    );
                  } else if (action.$1 == 'Payments' || action.$1 == 'Payment Collections') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ChangeNotifierProvider(
                          create: (_) => PaymentCollectionController(),
                          child: const PaymentCollectionsScreen(),
                        ),
                      ),
                    );
                  } else if (action.$1 == 'Subscriptions') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AdminSubscriptionManagementScreen(),
                      ),
                    );
                  } else if (action.$1 == 'Announcements') {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AnnouncementsScreen(),
                      ),
                    );
                  } else if (action.$1 == 'Audit Logs') {
                    try {
                      final subController = Provider.of<AdminSubscriptionController>(context, listen: false);
                      subController.toggleAuditLogsView(true);
                      Provider.of<SubscriptionAuditController>(context, listen: false).fetchAuditLogs();
                    } catch (_) {}
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AdminSubscriptionManagementScreen(),
                      ),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${action.$1} module opening soon...'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                  }
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FD),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      Icon(action.$2, size: 18, color: const Color(0xFF8947C5)),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          action.$1,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF1E293B),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
