import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../controller/salesperson_dashboard_controller.dart';
import '../model/salesperson_dashboard_model.dart';
import '../widgets/salesperson_bottom_navigation.dart';
import 'salesperson_profile_screen.dart';
import 'salesperson_referrals_screen.dart';
import 'salesperson_register_owner_screen.dart';

class SalespersonCommissionScreen extends StatefulWidget {
  const SalespersonCommissionScreen({super.key});

  @override
  State<SalespersonCommissionScreen> createState() =>
      _SalespersonCommissionScreenState();
}

class _SalespersonCommissionScreenState
    extends State<SalespersonCommissionScreen> {
  final currencyFormatter = NumberFormat.currency(
    symbol: '₹',
    decimalDigits: 0,
    locale: 'en_IN',
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctrl = context.read<SalespersonDashboardController>();
      if (ctrl.dashboardData == null && !ctrl.isLoading) {
        ctrl.fetchDashboard();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFA467DC),
      extendBody: true,
      bottomNavigationBar: SalespersonBottomNav(
        selectedIndex: 1,
        onTap: (index) {
          if (index == 0) {
            Navigator.popUntil(context, (route) => route.isFirst);
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const SalespersonRegisterOwnerScreen(),
              ),
            );
          } else if (index == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const SalespersonReferralsScreen(),
              ),
            );
          } else if (index == 4) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const SalespersonProfileScreen(),
              ),
            );
          }
        },
      ),
      body: SafeArea(
        bottom: false,
        child: Consumer<SalespersonDashboardController>(
          builder: (context, controller, child) {
            if (controller.isLoading) {
              return const Center(
                child: CircularProgressIndicator(color: Colors.white),
              );
            }

            if (controller.error != null && controller.dashboardData == null) {
              return Center(
                child: Container(
                  margin: const EdgeInsets.all(20),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        color: Colors.redAccent,
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        controller.error!,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          color: Colors.grey.shade800,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => controller.fetchDashboard(),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF7E22CE),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text('Retry', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ),
              );
            }

            final data = controller.dashboardData;
            final stats = data?.stats;

            return RefreshIndicator(
              onRefresh: controller.refresh,
              color: const Color(0xFF7E22CE),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Header Card
                    _buildHeaderCard(),
                    const SizedBox(height: 16),

                    // 2. Four Stat Tiles Grid
                    _buildStatTilesGrid(data?.commissionPercentage ?? 0, stats),
                    const SizedBox(height: 16),

                    // 3. Two Charts Section
                    _buildChartsSection(data?.monthlyData ?? []),
                    const SizedBox(height: 16),

                    // 4. Payment Type Distribution Card
                    _buildPaymentTypeDistributionCard(data?.paymentTypeData),
                    const SizedBox(height: 16),

                    // 5. Monthly Details Section
                    _buildMonthlyDetailsCard(data?.monthlyData ?? []),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  // ── 1. HEADER CARD ──────────────────────────────────────────────
  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF7E22CE),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Commission Distribution',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Your Commission Dashboard',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.white.withOpacity(0.8),
            ),
          ),
        ],
      ),
    );
  }

  // ── 2. FOUR STAT TILES GRID ─────────────────────────────────────
  Widget _buildStatTilesGrid(double rate, DashboardStats? stats) {
    final totalComm = stats?.totalCommission ?? 0.0;
    final currentMonth = stats?.currentMonthCommission ?? 0.0;
    final collection = stats?.totalCollection ?? stats?.totalCollections ?? 0.0;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSingleTile(
                label: 'Rate',
                value: '${rate.toStringAsFixed(0)}%',
                subtitle: 'Ask admin',
                valueColor: const Color(0xFF7E22CE),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSingleTile(
                label: 'Total Comm',
                value: currencyFormatter.format(totalComm),
                valueColor: const Color(0xFF16A34A),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildSingleTile(
                label: 'Current Month',
                value: currencyFormatter.format(currentMonth),
                valueColor: const Color(0xFF2563EB),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSingleTile(
                label: 'Collection',
                value: currencyFormatter.format(collection),
                valueColor: const Color(0xFFEA580C),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSingleTile({
    required String label,
    required String value,
    String? subtitle,
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: const Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: const Color(0xFF9CA3AF),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── 3. CHARTS SECTION ──────────────────────────────────────────
  Widget _buildChartsSection(List<MonthlyData> monthlyData) {
    return Column(
      children: [
        // Card 1: Monthly Commission Line Chart
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Monthly Commission',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 180,
                child: _buildCommissionLineChart(monthlyData),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Card 2: Collection vs Commission Chart
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(18),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Collection vs Commission',
                style: GoogleFonts.poppins(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: const Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                height: 180,
                child: _buildCollectionVsCommissionChart(monthlyData),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildCommissionLineChart(List<MonthlyData> monthlyData) {
    final defaultMonths = ['Apr 26', 'May 26', 'Jun 26', 'Jul 26', 'Aug 26', 'Sep 26'];
    final labels = monthlyData.isNotEmpty
        ? monthlyData.map((m) => m.month).toList()
        : defaultMonths;

    final spots = monthlyData.isNotEmpty
        ? monthlyData
            .asMap()
            .entries
            .map((e) => FlSpot(e.key.toDouble(), e.value.commission))
            .toList()
        : List.generate(defaultMonths.length, (i) => FlSpot(i.toDouble(), 0));

    double maxY = 4;
    for (final s in spots) {
      if (s.y > maxY) maxY = s.y;
    }
    maxY = (maxY * 1.25).clamp(4, double.infinity);

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 4,
          getDrawingHorizontalLine: (val) => FlLine(
            color: const Color(0xFFF3F4F6),
            strokeWidth: 1,
            dashArray: [4, 4],
          ),
        ),
        titlesData: FlTitlesData(
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: maxY / 4,
              getTitlesWidget: (val, meta) {
                if (val < 0) return const SizedBox.shrink();
                return Text(
                  val >= 1000 ? '${(val / 1000).toStringAsFixed(0)}k' : '${val.toInt()}',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: const Color(0xFF9CA3AF),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              getTitlesWidget: (val, meta) {
                final idx = val.toInt();
                if (idx < 0 || idx >= labels.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    labels[idx],
                    style: GoogleFonts.poppins(
                      fontSize: 9,
                      color: const Color(0xFF9CA3AF),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: (labels.length - 1).toDouble(),
        minY: 0,
        maxY: maxY,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: const Color(0xFF16A34A),
            barWidth: 2,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) =>
                  FlDotCirclePainter(
                radius: 3,
                color: const Color(0xFF16A34A),
                strokeWidth: 1,
                strokeColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCollectionVsCommissionChart(List<MonthlyData> monthlyData) {
    final defaultMonths = ['Apr 26', 'May 26', 'Jun 26', 'Jul 26', 'Aug 26', 'Sep 26'];
    final labels = monthlyData.isNotEmpty
        ? monthlyData.map((m) => m.month).toList()
        : defaultMonths;

    final collSpots = monthlyData.isNotEmpty
        ? monthlyData
            .asMap()
            .entries
            .map((e) => FlSpot(e.key.toDouble(), e.value.collection))
            .toList()
        : List.generate(defaultMonths.length, (i) => FlSpot(i.toDouble(), 0));

    final commSpots = monthlyData.isNotEmpty
        ? monthlyData
            .asMap()
            .entries
            .map((e) => FlSpot(e.key.toDouble(), e.value.commission))
            .toList()
        : List.generate(defaultMonths.length, (i) => FlSpot(i.toDouble(), 0));

    double maxY = 4;
    for (final s in collSpots) {
      if (s.y > maxY) maxY = s.y;
    }
    maxY = (maxY * 1.25).clamp(4, double.infinity);

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY / 4,
          getDrawingHorizontalLine: (val) => FlLine(
            color: const Color(0xFFF3F4F6),
            strokeWidth: 1,
            dashArray: [4, 4],
          ),
        ),
        titlesData: FlTitlesData(
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              interval: maxY / 4,
              getTitlesWidget: (val, meta) {
                if (val < 0) return const SizedBox.shrink();
                return Text(
                  val >= 1000 ? '${(val / 1000).toStringAsFixed(0)}k' : '${val.toInt()}',
                  style: GoogleFonts.poppins(
                    fontSize: 10,
                    color: const Color(0xFF9CA3AF),
                  ),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: 1,
              getTitlesWidget: (val, meta) {
                final idx = val.toInt();
                if (idx < 0 || idx >= labels.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    labels[idx],
                    style: GoogleFonts.poppins(
                      fontSize: 9,
                      color: const Color(0xFF9CA3AF),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: (labels.length - 1).toDouble(),
        minY: 0,
        maxY: maxY,
        lineBarsData: [
          // Line 1: Collections (Purple)
          LineChartBarData(
            spots: collSpots,
            isCurved: true,
            color: const Color(0xFF9333EA),
            barWidth: 2,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
          ),
          // Line 2: Commission (Green)
          LineChartBarData(
            spots: commSpots,
            isCurved: true,
            color: const Color(0xFF16A34A),
            barWidth: 2,
            isStrokeCapRound: true,
            dotData: const FlDotData(show: false),
          ),
        ],
      ),
    );
  }

  // ── 4. PAYMENT TYPE DISTRIBUTION CARD ─────────────────────────────
  Widget _buildPaymentTypeDistributionCard(PaymentTypeData? paymentTypeData) {
    final cash = paymentTypeData?.cash ?? 0.0;
    final online = paymentTypeData?.online ?? 0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment Type Distribution',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 16),
          _buildPaymentDistributionRow(
            label: 'Cash',
            amount: cash,
            color: const Color(0xFF7E22CE),
          ),
          const SizedBox(height: 12),
          _buildPaymentDistributionRow(
            label: 'Online',
            amount: online,
            color: const Color(0xFF10B981),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentDistributionRow({
    required String label,
    required double amount,
    required Color color,
  }) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF4B5563),
          ),
        ),
        const Spacer(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              currencyFormatter.format(amount),
              style: GoogleFonts.poppins(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: const Color(0xFF1F2937),
              ),
            ),
            Text(
              '0 collections',
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: const Color(0xFF9CA3AF),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ── 5. MONTHLY DETAILS CARD ────────────────────────────────────
  Widget _buildMonthlyDetailsCard(List<MonthlyData> monthlyData) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Monthly Details',
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 14),

          // Table Header
          Row(
            children: [
              Expanded(
                flex: 2,
                child: Text(
                  'Month',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'Coll',
                  textAlign: TextAlign.right,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  'Comm',
                  textAlign: TextAlign.right,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  '#',
                  textAlign: TextAlign.right,
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF6B7280),
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 16),

          if (monthlyData.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'No monthly records available',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    color: const Color(0xFF9CA3AF),
                  ),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: monthlyData.length,
              separatorBuilder: (_, __) => Divider(
                height: 16,
                color: Colors.grey.shade100,
              ),
              itemBuilder: (context, index) {
                final item = monthlyData[index];
                return Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Text(
                        item.month,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFF374151),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        currencyFormatter.format(item.collection),
                        textAlign: TextAlign.right,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFF374151),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 2,
                      child: Text(
                        currencyFormatter.format(item.commission),
                        textAlign: TextAlign.right,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF16A34A),
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        '${item.count}',
                        textAlign: TextAlign.right,
                        style: GoogleFonts.poppins(
                          fontSize: 12,
                          color: const Color(0xFF374151),
                        ),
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
}
