import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../controller/token_usage_controller.dart';
import '../model/token_usage_model.dart';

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

  void _showOwnerDetailsModal(BuildContext context, OwnerUsage owner) {
    showDialog(
      context: context,
      builder: (ctx) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            width: 480,
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      owner.ownerName,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => Navigator.pop(ctx),
                    ),
                  ],
                ),
                Text(
                  owner.email,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 16),
                const Divider(height: 1, color: Color(0xFFE2E8F0)),
                const SizedBox(height: 16),
                _buildOwnerStatRow('Total Requests', _numFmt.format(owner.requests)),
                const SizedBox(height: 8),
                _buildOwnerStatRow('Input Tokens', _numFmt.format(owner.inputTokens)),
                const SizedBox(height: 8),
                _buildOwnerStatRow('Output Tokens', _numFmt.format(owner.outputTokens)),
                const SizedBox(height: 8),
                _buildOwnerStatRow('Total Tokens', _numFmt.format(owner.totalTokens), isBold: true),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(ctx),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF9333EA),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Close', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOwnerStatRow(String label, String val, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 13, color: const Color(0xFF475569), fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        Text(val, style: TextStyle(fontSize: 14, color: isBold ? const Color(0xFF9333EA) : const Color(0xFF0F172A), fontWeight: isBold ? FontWeight.bold : FontWeight.w600)),
      ],
    );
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
                  _buildDetailedLogsCard(data.detailedLogs),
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

  Widget _buildLineChartCard(List<TokenUsageOverTime> list) {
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
            child: list.isEmpty
                ? const Center(child: Text('No trend data available', style: TextStyle(color: Color(0xFF94A3B8))))
                : LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: true, drawVerticalLine: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (val, meta) {
                              final index = val.toInt();
                              if (index >= 0 && index < list.length) {
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(list[index].date, style: const TextStyle(fontSize: 10, color: Color(0xFF64748B))),
                                );
                              }
                              return const SizedBox();
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: list.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.inputTokens.toDouble())).toList(),
                          isCurved: true,
                          color: const Color(0xFF10B981),
                          barWidth: 2,
                          dotData: const FlDotData(show: true),
                        ),
                        LineChartBarData(
                          spots: list.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.outputTokens.toDouble())).toList(),
                          isCurved: true,
                          color: const Color(0xFFF59E0B),
                          barWidth: 2,
                          dotData: const FlDotData(show: true),
                        ),
                        LineChartBarData(
                          spots: list.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.totalTokens.toDouble())).toList(),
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
            child: list.isEmpty
                ? const Center(child: Text('No endpoint data available', style: TextStyle(color: Color(0xFF94A3B8))))
                : BarChart(
                    BarChartData(
                      gridData: const FlGridData(show: true, drawVerticalLine: false),
                      titlesData: FlTitlesData(
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (val, meta) {
                              final index = val.toInt();
                              if (index >= 0 && index < list.length) {
                                return Padding(
                                  padding: const EdgeInsets.only(top: 6),
                                  child: Text(
                                    list[index].endpoint,
                                    style: const TextStyle(fontSize: 9, color: Color(0xFF64748B)),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }
                              return const SizedBox();
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: list.asMap().entries.map((e) {
                        return BarChartGroupData(
                          x: e.key,
                          barRods: [
                            BarChartRodData(
                              toY: e.value.totalTokens.toDouble(),
                              color: const Color(0xFF818CF8),
                              width: 24,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsageByOwnerCard(BuildContext context, List<OwnerUsage> list) {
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
          const Text(
            'Usage by Owner',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 40,
              dataRowMinHeight: 48,
              dataRowMaxHeight: 52,
              horizontalMargin: 12,
              columnSpacing: 24,
              headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
              columns: const [
                DataColumn(label: Text('OWNER', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
                DataColumn(label: Text('EMAIL', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
                DataColumn(label: Text('REQUESTS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
                DataColumn(label: Text('INPUT TOKENS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
                DataColumn(label: Text('OUTPUT TOKENS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
                DataColumn(label: Text('TOTAL TOKENS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
                DataColumn(label: Text('ACTIONS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
              ],
              rows: list.map((owner) {
                return DataRow(
                  cells: [
                    DataCell(Text(owner.ownerName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF0F172A)))),
                    DataCell(Text(owner.email, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)))),
                    DataCell(Text(_numFmt.format(owner.requests), style: const TextStyle(fontSize: 12, color: Color(0xFF334155)))),
                    DataCell(Text(_numFmt.format(owner.inputTokens), style: const TextStyle(fontSize: 12, color: Color(0xFF334155)))),
                    DataCell(Text(_numFmt.format(owner.outputTokens), style: const TextStyle(fontSize: 12, color: Color(0xFF334155)))),
                    DataCell(Text(_numFmt.format(owner.totalTokens), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF9333EA)))),
                    DataCell(
                      ElevatedButton(
                        onPressed: () => _showOwnerDetailsModal(context, owner),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF9333EA),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          minimumSize: const Size(0, 30),
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                        child: const Text('View', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsageByEndpointCard(List<EndpointUsage> list) {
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
          const Text(
            'Usage by Endpoint',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowHeight: 40,
              dataRowMinHeight: 44,
              dataRowMaxHeight: 48,
              horizontalMargin: 12,
              columnSpacing: 24,
              headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
              columns: const [
                DataColumn(label: Text('ENDPOINT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
                DataColumn(label: Text('REQUESTS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
                DataColumn(label: Text('INPUT TOKENS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
                DataColumn(label: Text('OUTPUT TOKENS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
                DataColumn(label: Text('TOTAL TOKENS', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF475569)))),
              ],
              rows: list.map((item) {
                return DataRow(
                  cells: [
                    DataCell(Text(item.endpoint, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0F172A)))),
                    DataCell(Text(_numFmt.format(item.requests), style: const TextStyle(fontSize: 12, color: Color(0xFF334155)))),
                    DataCell(Text(_numFmt.format(item.inputTokens), style: const TextStyle(fontSize: 12, color: Color(0xFF334155)))),
                    DataCell(Text(_numFmt.format(item.outputTokens), style: const TextStyle(fontSize: 12, color: Color(0xFF334155)))),
                    DataCell(Text(_numFmt.format(item.totalTokens), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF9333EA)))),
                  ],
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailedLogsCard(List<DetailedTokenLog> list) {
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
          const Text(
            'Detailed Logs',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 16),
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
              rows: list.map((log) {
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
        ],
      ),
    );
  }
}
