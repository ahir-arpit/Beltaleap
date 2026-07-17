
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class RevenueChart extends StatelessWidget {
  final List<double> values;

  const RevenueChart({super.key, required this.values});

  @override
  Widget build(BuildContext context) {
    final maxVal = values.isEmpty ? 1.0
        : values.reduce((a, b) => a > b ? a : b).clamp(1.0, double.infinity);

    return SizedBox(
      height: 32,
      child: BarChart(
        BarChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(values.length, (i) {
            final pct = values[i] / maxVal;
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: pct.clamp(0.05, 1.0),
                  color: Colors.white.withOpacity(0.5),
                  width: 6,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(3)),
                ),
              ],
            );
          }),
          maxY: 1.0,
        ),
      ),
    );
  }
}