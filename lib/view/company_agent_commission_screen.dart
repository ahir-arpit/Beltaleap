import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../controller/company_agent_dashboard_controller.dart';
import '../model/company_agent_dashboard_model.dart';
import 'company_agent_register_owner_screen.dart';
import 'company_agent_referrals_screen.dart';
import 'company_agent_profile_screen.dart';
import '../widgets/company_agent_bottom_navigation.dart';

class CompanyAgentCommissionScreen extends StatefulWidget {
  const CompanyAgentCommissionScreen({super.key});

  @override
  State<CompanyAgentCommissionScreen> createState() =>
      _CompanyAgentCommissionScreenState();
}

class _CompanyAgentCommissionScreenState
    extends State<CompanyAgentCommissionScreen> {
  final currencyFormatter = NumberFormat.currency(
    symbol: '₹',
    decimalDigits: 0,
    locale: 'en_IN',
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctrl = context.read<CompanyAgentDashboardController>();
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
      bottomNavigationBar: CompanyAgentBottomNav(
        selectedIndex: 1,
        onTap: (index) {
          if (index == 0) {
            Navigator.popUntil(context, (route) => route.isFirst);
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const CompanyAgentRegisterOwnerScreen(),
              ),
            );
          } else if (index == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const CompanyAgentReferralsScreen(),
              ),
            );
          } else if (index == 4) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (_) => const CompanyAgentProfileScreen(),
              ),
            );
          }
        },
      ),
      body: SafeArea(
        bottom: false,
        child: Consumer<CompanyAgentDashboardController>(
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

                  // 3. Two Charts Row / Column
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
    required Color valueColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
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
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 11,
              color: const Color(0xFF6B7280),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }

  // ── 3. CHARTS SECTION ───────────────────────────────────────────
  Widget _buildChartsSection(List<MonthlyData> monthlyData) {
    final isWide = MediaQuery.of(context).size.width > 600;

    final monthlyCommissionCard = _buildSingleChartCard(
      title: 'Monthly Commission',
      child: _buildLineChart(
        monthlyData: monthlyData,
        lines: [
          ChartLineSpec(
            getValue: (m) => m.commission,
            color: const Color(0xFF16A34A),
          ),
        ],
      ),
    );

    final collectionVsCommissionCard = _buildSingleChartCard(
      title: 'Collection vs Commission',
      child: _buildLineChart(
        monthlyData: monthlyData,
        lines: [
          ChartLineSpec(
            getValue: (m) => m.collection,
            color: const Color(0xFF2563EB),
          ),
          ChartLineSpec(
            getValue: (m) => m.commission,
            color: const Color(0xFF16A34A),
          ),
        ],
      ),
    );

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: monthlyCommissionCard),
          const SizedBox(width: 12),
          Expanded(child: collectionVsCommissionCard),
        ],
      );
    }

    return Column(
      children: [
        monthlyCommissionCard,
        const SizedBox(height: 16),
        collectionVsCommissionCard,
      ],
    );
  }

  Widget _buildSingleChartCard({
    required String title,
    required Widget child,
  }) {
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
            title,
            style: GoogleFonts.poppins(
              fontSize: 15,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(height: 170, child: child),
        ],
      ),
    );
  }

  Widget _buildLineChart({
    required List<MonthlyData> monthlyData,
    required List<ChartLineSpec> lines,
  }) {
    final defaultMonths = ['Apr 26', 'May 26', 'Jun 26', 'Jul 26', 'Aug 26', 'Sep 26'];
    final List<String> labels = monthlyData.isNotEmpty
        ? monthlyData.map((m) => m.month).toList()
        : defaultMonths;

    double maxY = 4;

    final List<LineChartBarData> barDataList = [];

    for (final line in lines) {
      final List<FlSpot> spots = [];
      for (int i = 0; i < labels.length; i++) {
        double val = 0.0;
        if (monthlyData.isNotEmpty && i < monthlyData.length) {
          val = line.getValue(monthlyData[i]);
        }
        spots.add(FlSpot(i.toDouble(), val));
        if (val > maxY) maxY = val;
      }

      barDataList.add(
        LineChartBarData(
          spots: spots,
          isCurved: false,
          color: line.color,
          barWidth: 2,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: true,
            getDotPainter: (spot, percent, barData, index) =>
                FlDotCirclePainter(
              radius: 3,
              color: line.color,
              strokeWidth: 1,
              strokeColor: Colors.white,
            ),
          ),
          belowBarData: BarAreaData(
            show: true,
            color: line.color.withOpacity(0.08),
          ),
        ),
      );
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          horizontalInterval: maxY / 4 > 0 ? maxY / 4 : 1,
          getDrawingHorizontalLine: (val) => FlLine(
            color: const Color(0xFFE5E7EB),
            strokeWidth: 1,
            dashArray: [4, 4],
          ),
          getDrawingVerticalLine: (val) => FlLine(
            color: const Color(0xFFE5E7EB),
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
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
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
              reservedSize: 24,
              getTitlesWidget: (value, meta) {
                final idx = value.toInt();
                if (idx >= 0 && idx < labels.length) {
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      labels[idx],
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: const Color(0xFF6B7280),
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        minX: 0,
        maxX: (labels.length - 1).toDouble(),
        minY: 0,
        maxY: maxY * 1.1,
        lineBarsData: barDataList,
      ),
    );
  }

  // ── 4. PAYMENT TYPE DISTRIBUTION CARD ────────────────────────────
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

  // ── 5. MONTHLY DETAILS CARD ──────────────────────────────────────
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
          const SizedBox(height: 16),
          // Table Header
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Expanded(
                  flex: 3,
                  child: Text(
                    'Month',
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Coll',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Text(
                    'Comm',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ),
                Expanded(
                  flex: 2,
                  child: Text(
                    '#',
                    textAlign: TextAlign.right,
                    style: GoogleFonts.poppins(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF6B7280),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          if (monthlyData.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  'No monthly details available',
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
              separatorBuilder: (_, __) => const Divider(height: 12),
              itemBuilder: (context, index) {
                final item = monthlyData[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: Text(
                          item.month,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF1F2937),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          currencyFormatter.format(item.collection),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: const Color(0xFF2563EB),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Text(
                          currencyFormatter.format(item.commission),
                          textAlign: TextAlign.center,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: const Color(0xFF16A34A),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Text(
                          '${item.count}',
                          textAlign: TextAlign.right,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: const Color(0xFF4B5563),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class ChartLineSpec {
  final double Function(MonthlyData) getValue;
  final Color color;

  ChartLineSpec({required this.getValue, required this.color});
}
