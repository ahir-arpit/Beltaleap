import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math' as math;
import '../controller/token_usage_controller.dart';
import '../model/token_usage_model.dart';
import 'token_usage_details_screen.dart';

class TokenLogsScreen extends StatefulWidget {
  const TokenLogsScreen({super.key});

  @override
  State<TokenLogsScreen> createState() => _TokenLogsScreenState();
}

class _TokenLogsScreenState extends State<TokenLogsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TokenUsageController>().fetchTokenAnalytics();
    });
  }

  final NumberFormat _numFmt = NumberFormat('#,##0');

  Future<void> _selectDate(BuildContext context, bool isStart) async {
    final controller = context.read<TokenUsageController>();
    final initial = isStart
        ? (controller.startDate ?? DateTime.now())
        : (controller.endDate ?? DateTime.now());

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2025, 1, 1),
      lastDate: DateTime(2030, 12, 31),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(primary: Color(0xFF9333EA)),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      if (isStart) {
        controller.setStartDate(picked);
      } else {
        controller.setEndDate(picked);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<TokenUsageController>();
    final data = controller.data;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF9333EA),
        elevation: 0,
        centerTitle: false,
        title: const Text(
          'Token Analytics & Logs',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => controller.fetchTokenAnalytics(),
          color: const Color(0xFF9333EA),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Filter Header Card
                _buildFilterCard(context, controller),
                const SizedBox(height: 16),

                if (controller.isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 60),
                    child: Center(child: CircularProgressIndicator(color: Color(0xFF9333EA))),
                  )
                else if (controller.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: Text(
                        controller.errorMessage!,
                        style: const TextStyle(color: Colors.redAccent, fontSize: 14),
                      ),
                    ),
                  )
                else if (data != null) ...[
                  // 4 Top Metric Cards (Summary)
                  _buildSummaryCards(data.summary),
                  const SizedBox(height: 16),

                  // Charts Row (Usage Over Time & Usage by Endpoint)
                  _buildChartsSection(data),
                  const SizedBox(height: 16),

                  // Usage by Owner Table
                  _buildUsageByOwnerCard(context, data.usageByOwner),
                  const SizedBox(height: 16),

                  // Usage by Endpoint Table
                  _buildUsageByEndpointCard(data.usageByEndpoint),
                  const SizedBox(height: 16),

                  // Detailed Logs Table
                  _buildDetailedLogsCard(context, controller, data.detailedLogs),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterCard(BuildContext context, TokenUsageController controller) {
    return Container(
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
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isNarrow = constraints.maxWidth < 750;

          final startDateStr = controller.startDate != null
              ? DateFormat('dd-MM-yyyy').format(controller.startDate!)
              : 'dd-mm-yyyy';

          final endDateStr = controller.endDate != null
              ? DateFormat('dd-MM-yyyy').format(controller.endDate!)
              : 'dd-mm-yyyy';

          Widget startDateWidget = InkWell(
            onTap: () => _selectDate(context, true),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFCBD5E1)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16, color: Color(0xFF64748B)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      startDateStr,
                      style: TextStyle(
                        fontSize: 13,
                        color: controller.startDate != null ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );

          Widget endDateWidget = InkWell(
            onTap: () => _selectDate(context, false),
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFCBD5E1)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16, color: Color(0xFF64748B)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      endDateStr,
                      style: TextStyle(
                        fontSize: 13,
                        color: controller.endDate != null ? const Color(0xFF0F172A) : const Color(0xFF94A3B8),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          );

          Widget endpointDropdownWidget = Container(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFCBD5E1)),
              borderRadius: BorderRadius.circular(10),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: controller.endpoints.contains(controller.selectedEndpoint)
                    ? controller.selectedEndpoint
                    : controller.endpoints.first,
                isExpanded: true,
                style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A)),
                items: controller.endpoints.map((ep) {
                  return DropdownMenuItem(value: ep, child: Text(ep));
                }).toList(),
                onChanged: (val) {
                  if (val != null) controller.setSelectedEndpoint(val);
                },
              ),
            ),
          );

          Widget actionButtonsWidget = Row(
            children: [
              ElevatedButton(
                onPressed: () => controller.applyFilters(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF9333EA),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                child: const Text('Apply Filters', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () => controller.resetFilters(),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text('Reset', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
              ),
            ],
          );

          if (isNarrow) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(child: startDateWidget),
                    const SizedBox(width: 10),
                    Expanded(child: endDateWidget),
                  ],
                ),
                const SizedBox(height: 10),
                endpointDropdownWidget,
                const SizedBox(height: 10),
                actionButtonsWidget,
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: startDateWidget),
              const SizedBox(width: 10),
              Expanded(child: endDateWidget),
              const SizedBox(width: 10),
              Expanded(child: endpointDropdownWidget),
              const SizedBox(width: 10),
              actionButtonsWidget,
            ],
          );
        },
      ),
    );
  }

  Widget _buildSummaryCards(TokenSummary summary) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 650;
        final count = isNarrow ? 2 : 4;
        final ratio = isNarrow ? 1.65 : 2.2;

        return GridView.count(
          crossAxisCount: count,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: ratio,
          children: [
            _buildMetricCard('Total Input Tokens', _numFmt.format(summary.totalInputTokens), const Color(0xFF2563EB)),
            _buildMetricCard('Total Output Tokens', _numFmt.format(summary.totalOutputTokens), const Color(0xFF16A34A)),
            _buildMetricCard('Total Tokens', _numFmt.format(summary.totalTokens), const Color(0xFF9333EA)),
            _buildMetricCard('Thoughts Tokens', _numFmt.format(summary.thoughtsTokens), const Color(0xFFEA580C)),
          ],
        );
      },
    );
  }

  Widget _buildMetricCard(String title, String val, Color bgColor) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: bgColor.withOpacity(0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white70),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              val,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartsSection(TokenUsageData data) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isNarrow = constraints.maxWidth < 800;

        if (isNarrow) {
          return Column(
            children: [
              _buildLineChartCard(data.tokenUsageOverTime),
              const SizedBox(height: 16),
              _buildBarChartCard(data.usageByEndpoint),
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildLineChartCard(data.tokenUsageOverTime)),
            const SizedBox(width: 16),
            Expanded(child: _buildBarChartCard(data.usageByEndpoint)),
          ],
        );
      },
    );
  }

  double _niceNumber(double value) {
    if (value <= 1000) {
      return (value / 100).ceil() * 100;
    }
    if (value <= 10000) {
      return (value / 1000).ceil() * 1000;
    }
    if (value <= 100000) {
      return (value / 5000).ceil() * 5000;
    }
    if (value <= 1000000) {
      return (value / 50000).ceil() * 50000;
    }
    return (value / 100000).ceil() * 100000;
  }

  double _getYInterval(double maxY) {
    return maxY / 4;
  }

  int _getXInterval(int count) {
    if (count <= 6) return 1;
    if (count <= 12) return 2;
    if (count <= 18) return 3;
    if (count <= 24) return 4;
    if (count <= 31) return 5;
    return (count / 6).ceil();
  }

  String _formatTokens(double value) {
    if (value >= 1000000000) {
      return '${(value / 1000000000).toStringAsFixed(1)}B';
    }
    if (value >= 1000000) {
      return '${(value / 1000000).toStringAsFixed(1)}M';
    }
    if (value >= 1000) {
      final k = value / 1000;
      if (k == k.roundToDouble()) {
        return '${k.toInt()}K';
      }
      return '${k.toStringAsFixed(1)}K';
    }
    return value.toInt().toString();
  }

  String _shortEndpointName(String endpoint) {
    final clean = endpoint.trim().toLowerCase();
    switch (clean) {
      case 'ai-chat':
      case 'aichat':
      case 'chat':
        return 'AI Chat';
      case 'recommended-offers':
      case 'offers':
        return 'Offers';
      case 'growth-tips':
      case 'growth':
        return 'Growth';
      case 'generate-message':
      case 'messages':
      case 'message':
        return 'Messages';
      case 'personalized-offer':
      case 'personalized':
        return 'Personalized';
      case 'service-recommendations':
      case 'services':
        return 'Services';
      default:
        return endpoint;
    }
  }

  Widget _buildLineChartCard(List<TokenUsageOverTime> list) {
    if (list.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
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
        child: const SizedBox(
          height: 200,
          child: Center(child: Text('No trend data available', style: TextStyle(color: Color(0xFF94A3B8)))),
        ),
      );
    }

    double maxValue = 0;
    for (final item in list) {
      maxValue = math.max(maxValue, item.inputTokens.toDouble());
      maxValue = math.max(maxValue, item.outputTokens.toDouble());
      maxValue = math.max(maxValue, item.totalTokens.toDouble());
    }

    final maxY = maxValue == 0 ? 1000.0 : _niceNumber(maxValue * 1.15);
    final yInterval = _getYInterval(maxY);
    final xInterval = _getXInterval(list.length);
    final maxX = list.length <= 1 ? 1.0 : (list.length - 1).toDouble();

    return Container(
      padding: const EdgeInsets.all(20),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Token Usage Over Time',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              Row(
                children: [
                  _chartLegendDot('Input', const Color(0xFF10B981)),
                  const SizedBox(width: 8),
                  _chartLegendDot('Output', const Color(0xFFF59E0B)),
                  const SizedBox(width: 8),
                  _chartLegendDot('Total', const Color(0xFF8B5CF6)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: maxX,
                minY: 0,
                maxY: maxY,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: yInterval,
                ),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: xInterval.toDouble(),
                      getTitlesWidget: (value, meta) {
                        final index = value.round();
                        if (index < 0 || index >= list.length) {
                          return const SizedBox.shrink();
                        }
                        String label = list[index].date;
                        final dt = DateTime.tryParse(label);
                        if (dt != null) {
                          label = DateFormat('dd MMM').format(dt);
                        }
                        return SideTitleWidget(
                          meta: meta,
                          child: Text(
                            label,
                            style: const TextStyle(fontSize: 8, color: Color(0xFF64748B)),
                          ),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 45,
                      interval: yInterval,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          _formatTokens(value),
                          style: const TextStyle(fontSize: 9, color: Color(0xFF64748B)),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(
                      list.length,
                      (index) => FlSpot(index.toDouble(), list[index].inputTokens.toDouble()),
                    ),
                    isCurved: true,
                    color: const Color(0xFF10B981),
                    barWidth: 2,
                    dotData: const FlDotData(show: true),
                  ),
                  LineChartBarData(
                    spots: List.generate(
                      list.length,
                      (index) => FlSpot(index.toDouble(), list[index].outputTokens.toDouble()),
                    ),
                    isCurved: true,
                    color: const Color(0xFFF59E0B),
                    barWidth: 2,
                    dotData: const FlDotData(show: true),
                  ),
                  LineChartBarData(
                    spots: List.generate(
                      list.length,
                      (index) => FlSpot(index.toDouble(), list[index].totalTokens.toDouble()),
                    ),
                    isCurved: true,
                    color: const Color(0xFF8B5CF6),
                    barWidth: 2,
                    dotData: const FlDotData(show: true),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chartLegendDot(String label, Color color) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B))),
      ],
    );
  }

  Widget _buildBarChartCard(List<EndpointUsage> list) {
    if (list.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(20),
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
        child: const SizedBox(
          height: 200,
          child: Center(child: Text('No endpoint data available', style: TextStyle(color: Color(0xFF94A3B8)))),
        ),
      );
    }

    final maxValue = list
        .map((e) => e.totalTokens.toDouble())
        .reduce((a, b) => math.max(a, b));

    final maxY = maxValue == 0 ? 1000.0 : _niceNumber(maxValue * 1.15);
    final yInterval = _getYInterval(maxY);

    return Container(
      padding: const EdgeInsets.all(20),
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
          const Text(
            'Usage by Endpoint',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: BarChart(
              BarChartData(
                minY: 0,
                maxY: maxY,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: yInterval,
                ),
                borderData: FlBorderData(show: false),
                barGroups: List.generate(
                  list.length,
                  (index) {
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: list[index].totalTokens.toDouble(),
                          color: const Color(0xFF818CF8),
                          width: 20,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 45,
                      interval: yInterval,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          _formatTokens(value),
                          style: const TextStyle(fontSize: 9, color: Color(0xFF64748B)),
                        );
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 42,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= list.length) {
                          return const SizedBox.shrink();
                        }
                        return SideTitleWidget(
                          meta: meta,
                          child: SizedBox(
                            width: 50,
                            child: Text(
                              _shortEndpointName(list[index].endpoint),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 8, color: Color(0xFF64748B)),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildMobileMetricPill(String label, String value, {bool isHighlighted = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w600,
            color: isHighlighted ? const Color(0xFF9333EA) : const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }

  Widget _buildUsageByOwnerCard(BuildContext context, List<OwnerUsage> list) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3E8FF), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4C1D95).withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: Text(
              'Usage by Owner',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1E1B4B)),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final isNarrow = constraints.maxWidth < 650;
              if (isNarrow) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Column(
                    children: list.map((owner) {
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFBF7FF),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFF3E8FF)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        owner.ownerName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        softWrap: false,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF1F2937),
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        owner.email,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        softWrap: false,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF6B7280),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => TokenUsageDetailsScreen(
                                          ownerId: owner.ownerId,
                                          ownerName: owner.ownerName,
                                          ownerEmail: owner.email,
                                        ),
                                      ),
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF3B0764),
                                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                                    minimumSize: const Size(0, 30),
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  child: const Text('View', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const Divider(height: 1, color: Color(0xFFE9D5FF)),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(child: _buildMobileMetricPill('Requests', _numFmt.format(owner.requests))),
                                Expanded(child: _buildMobileMetricPill('Input', _numFmt.format(owner.inputTokens))),
                                Expanded(child: _buildMobileMetricPill('Output', _numFmt.format(owner.outputTokens))),
                                Expanded(child: _buildMobileMetricPill('Total', _numFmt.format(owner.totalTokens), isHighlighted: true)),
                              ],
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                );
              }

              return ClipRRect(
                borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(16), bottomRight: Radius.circular(16)),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowHeight: 44,
                    dataRowMinHeight: 52,
                    dataRowMaxHeight: 56,
                    horizontalMargin: 20,
                    columnSpacing: 28,
                    headingRowColor: WidgetStateProperty.all(const Color(0xFFFBF7FF)),
                    columns: const [
                      DataColumn(label: Text('OWNER', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                      DataColumn(label: Text('EMAIL', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                      DataColumn(label: Text('REQUESTS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                      DataColumn(label: Text('INPUT TOKENS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                      DataColumn(label: Text('OUTPUT TOKENS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                      DataColumn(label: Text('TOTAL TOKENS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                      DataColumn(label: Text('ACTIONS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                    ],
                    rows: list.map((owner) {
                      return DataRow(
                        cells: [
                          DataCell(Text(owner.ownerName, maxLines: 1, overflow: TextOverflow.ellipsis, softWrap: false, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1F2937)))),
                          DataCell(Text(owner.email, maxLines: 1, overflow: TextOverflow.ellipsis, softWrap: false, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7280)))),
                          DataCell(Text(_numFmt.format(owner.requests), style: const TextStyle(fontSize: 13, color: Color(0xFF1F2937)))),
                          DataCell(Text(_numFmt.format(owner.inputTokens), style: const TextStyle(fontSize: 13, color: Color(0xFF1F2937)))),
                          DataCell(Text(_numFmt.format(owner.outputTokens), style: const TextStyle(fontSize: 13, color: Color(0xFF1F2937)))),
                          DataCell(Text(_numFmt.format(owner.totalTokens), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1F2937)))),
                          DataCell(
                            ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => TokenUsageDetailsScreen(
                                      ownerId: owner.ownerId,
                                      ownerName: owner.ownerName,
                                      ownerEmail: owner.email,
                                    ),
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF3B0764),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                minimumSize: const Size(0, 32),
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              child: const Text('View', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                            ),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  String formatEndpointName(String value) {
    if (value.trim().isEmpty) return '-';

    return value
        .split('-')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1)}',
        )
        .join('-');
  }

  Widget _buildEndpointUsageMobile(EndpointUsage item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            formatEndpointName(item.endpoint),
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _endpointValue(
                  'Requests',
                  _numFmt.format(item.requestCount),
                ),
              ),
              Expanded(
                child: _endpointValue(
                  'Input',
                  _numFmt.format(item.inputTokens),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _endpointValue(
                  'Output',
                  _numFmt.format(item.outputTokens),
                ),
              ),
              Expanded(
                child: _endpointValue(
                  'Total',
                  _numFmt.format(item.totalTokens),
                  isBold: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _endpointValue(String label, String value, {bool isBold = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isBold ? const Color(0xFF9333EA) : const Color(0xFF0F172A),
          ),
        ),
      ],
    );
  }

  Widget _buildUsageByEndpointCard(List<EndpointUsage> list) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF3E8FF), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF4C1D95).withOpacity(0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 18, 20, 14),
            child: Text(
              'Usage by Endpoint',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFF1E1B4B)),
            ),
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 700) {
                return Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      return _buildEndpointUsageMobile(list[index]);
                    },
                  ),
                );
              }

              return ClipRRect(
                borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(16), bottomRight: Radius.circular(16)),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    headingRowHeight: 44,
                    dataRowMinHeight: 52,
                    dataRowMaxHeight: 56,
                    horizontalMargin: 20,
                    columnSpacing: 28,
                    headingRowColor: WidgetStateProperty.all(const Color(0xFFFBF7FF)),
                    columns: const [
                      DataColumn(label: Text('ENDPOINT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                      DataColumn(label: Text('REQUESTS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                      DataColumn(label: Text('INPUT TOKENS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                      DataColumn(label: Text('OUTPUT TOKENS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                      DataColumn(label: Text('TOTAL TOKENS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7280), letterSpacing: 0.5))),
                    ],
                    rows: list.map((item) {
                      return DataRow(
                        cells: [
                          DataCell(Text(formatEndpointName(item.endpoint), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF1F2937)))),
                          DataCell(Text(_numFmt.format(item.requestCount), style: const TextStyle(fontSize: 13, color: Color(0xFF1F2937)))),
                          DataCell(Text(_numFmt.format(item.inputTokens), style: const TextStyle(fontSize: 13, color: Color(0xFF1F2937)))),
                          DataCell(Text(_numFmt.format(item.outputTokens), style: const TextStyle(fontSize: 13, color: Color(0xFF1F2937)))),
                          DataCell(Text(_numFmt.format(item.totalTokens), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1F2937)))),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedLogsCard(BuildContext context, TokenUsageController controller, List<DetailedTokenLog> fullList) {
    final paginatedList = controller.paginatedDetailedLogs;
    final totalCount = fullList.length;
    final currentPage = controller.currentPage;
    final totalPages = controller.totalPages;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Detailed Logs',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              if (totalCount > 0)
                Text(
                  'Total: $totalCount logs',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                ),
            ],
          ),
          const SizedBox(height: 16),

          if (fullList.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 30),
              child: Center(
                child: Text(
                  'No token usage logs found',
                  style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                ),
              ),
            )
          else ...[
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                headingRowHeight: 40,
                dataRowMinHeight: 44,
                dataRowMaxHeight: 52,
                horizontalMargin: 12,
                columnSpacing: 18,
                headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
                columns: const [
                  DataColumn(label: Text('DATE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
                  DataColumn(label: Text('OWNER', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
                  DataColumn(label: Text('ENDPOINT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
                  DataColumn(label: Text('MODEL', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
                  DataColumn(label: Text('INPUT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
                  DataColumn(label: Text('OUTPUT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
                  DataColumn(label: Text('TOTAL', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
                  DataColumn(label: Text('THOUGHTS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
                  DataColumn(label: Text('STATUS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
                ],
                rows: paginatedList.map((log) {
                  final isSuccess = log.status.toLowerCase() == 'success';
                  return DataRow(
                    cells: [
                      DataCell(Text(log.date, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)))),
                      DataCell(Text(log.ownerName, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 12, color: Color(0xFF0F172A)))),
                      DataCell(Text(log.endpoint, style: const TextStyle(fontSize: 12, color: Color(0xFF334155)))),
                      DataCell(Text(log.model, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)))),
                      DataCell(Text(_numFmt.format(log.inputTokens), style: const TextStyle(fontSize: 12, color: Color(0xFF334155)))),
                      DataCell(Text(_numFmt.format(log.outputTokens), style: const TextStyle(fontSize: 12, color: Color(0xFF334155)))),
                      DataCell(Text(_numFmt.format(log.totalTokens), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0F172A)))),
                      DataCell(Text(_numFmt.format(log.thoughtsTokens), style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)))),
                      DataCell(
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: isSuccess ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            isSuccess ? 'Success' : 'Error',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: isSuccess ? const Color(0xFF15803D) : const Color(0xFFB91C1C),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),

            const SizedBox(height: 16),

            // Pagination controls row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Page $currentPage of $totalPages',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                ),
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: currentPage > 1 ? () => controller.setPage(currentPage - 1) : null,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        minimumSize: const Size(0, 32),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                      child: const Text('Previous', style: TextStyle(fontSize: 11)),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: currentPage < totalPages ? () => controller.setPage(currentPage + 1) : null,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        minimumSize: const Size(0, 32),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                      ),
                      child: const Text('Next', style: TextStyle(fontSize: 11)),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
