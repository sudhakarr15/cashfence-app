import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import 'insights_engine.dart';

const _chartColors = [
  Color(0xFF1E88E5),
  Color(0xFF43A047),
  Color(0xFFF4511E),
  Color(0xFF8E24AA),
  Color(0xFFFDD835),
];

class InsightsCharts extends StatelessWidget {
  final InsightsSummary summary;

  const InsightsCharts({
    super.key,
    required this.summary,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Spending distribution',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),

        _PieChart(summary: summary),

        const SizedBox(height: 32),

        const Text(
          'Monthly cost comparison',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),

        _BarChart(summary: summary),
      ],
    );
  }
}

/// 🔹 PIE CHART
class _PieChart extends StatelessWidget {
  final InsightsSummary summary;

  const _PieChart({required this.summary});

  @override
  Widget build(BuildContext context) {
    final total = summary.totalMonthlySpend;

    if (total <= 0) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 220,
      child: PieChart(
        PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: 40,
          sections: List.generate(
            summary.subscriptions.length,
            (index) {
              final sub = summary.subscriptions[index];
              final percent =
                  (sub.monthlyCost / total) * 100;

              return PieChartSectionData(
                value: sub.monthlyCost,
                title: '${percent.toStringAsFixed(0)}%',
                color:
                    _chartColors[index % _chartColors.length],
                radius: 60,
                titleStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

/// 🔹 BAR CHART
class _BarChart extends StatelessWidget {
  final InsightsSummary summary;

  const _BarChart({required this.summary});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 260,
      child: BarChart(
        BarChartData(
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 ||
                      index >= summary.subscriptions.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      summary.subscriptions[index].name,
                      style: const TextStyle(fontSize: 10),
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                },
              ),
            ),
          ),
          barGroups: List.generate(
            summary.subscriptions.length,
            (index) {
              final sub = summary.subscriptions[index];
              return BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(
                    toY: sub.monthlyCost,
                    width: 18,
                    color: _chartColors[
                        index % _chartColors.length],
                    borderRadius: BorderRadius.circular(6),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
