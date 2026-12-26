import 'package:fl_chart/fl_chart.dart';

import '../hosts.dart';
import '../theme.dart';
import 'bar.dart';

/// The host of the combined chart.
final combinedHosts = <String, Host>{
  'CombinedAxisChartData': Host(
    instance: sampleCombinedChart,
    build: (data) => CombinedAxisChart(data as CombinedAxisChartData),
    note: 'Hover or touch the bars and the line.',
  ),
};

CombinedAxisChartData sampleCombinedChart() => CombinedAxisChartData(
  charts: [
    BarChartData(barGroups: sampleGroups()),
    LineChartData(
      lineBarsData: [
        LineChartBarData(
          spots: [
            for (final group in sampleGroups())
              FlSpot(group.x.toDouble(), group.barRods.first.toY / 2),
          ],
          color: AppColors.secondary,
          barWidth: 3,
        ),
      ],
    ),
  ],
  titlesData: const FlTitlesData(
    topTitles: AxisTitles(),
    rightTitles: AxisTitles(),
    leftTitles: AxisTitles(
      sideTitles: SideTitles(showTitles: true, reservedSize: 28, interval: 1),
    ),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(showTitles: true, reservedSize: 24),
    ),
  ),
  gridData: const FlGridData(drawVerticalLine: false, horizontalInterval: 1),
  borderData: FlBorderData(show: false),
  minY: 0,
  maxY: 7,
);
