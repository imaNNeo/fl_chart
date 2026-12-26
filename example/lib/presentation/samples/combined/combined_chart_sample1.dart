import 'package:fl_chart/fl_chart.dart';
import 'package:fl_chart_app/presentation/resources/app_resources.dart';
import 'package:material_ui/material_ui.dart';

class CombinedChartSample1 extends StatelessWidget {
  const CombinedChartSample1({super.key});

  static const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun'];
  static const _rain = [82.0, 64.0, 71.0, 48.0, 39.0, 21.0];
  static const _average = [90.0, 78.0, 66.0, 57.0, 44.0, 30.0];

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1.4,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 72, 24, 12),
        child: CombinedAxisChart(
          CombinedAxisChartData(
            minY: 0,
            maxY: 100,
            charts: [_bars, _line],
            borderData: FlBorderData(show: false),
            gridData: FlGridData(
              drawVerticalLine: false,
              getDrawingHorizontalLine: (value) => const FlLine(
                color: AppColors.mainGridLineColor,
                strokeWidth: 1,
              ),
            ),
            titlesData: FlTitlesData(
              topTitles: const AxisTitles(),
              rightTitles: const AxisTitles(),
              leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: true, reservedSize: 36),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 32,
                  getTitlesWidget: (value, meta) => SideTitleWidget(
                    meta: meta,
                    child: Text(_months[value.toInt()]),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  BarChartData get _bars => BarChartData(
        barGroups: [
          for (final (month, rain) in _rain.indexed)
            BarChartGroupData(
              x: month,
              barRods: [
                BarChartRodData(
                  toY: rain,
                  width: 22,
                  color: AppColors.contentColorBlue,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
              ],
            ),
        ],
        barTouchData: const BarTouchData(enabled: false),
      );

  LineChartData get _line => LineChartData(
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (final (month, average) in _average.indexed)
                FlSpot(month.toDouble(), average),
            ],
            color: AppColors.contentColorOrange,
            barWidth: 3,
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            showOnTopOfTheChartBoxArea: true,
            getTooltipItems: (spots) => [
              for (final spot in spots)
                LineTooltipItem(
                  '${_rain[spot.spotIndex].toInt()} mm',
                  const TextStyle(color: AppColors.contentColorBlue),
                  children: [
                    TextSpan(
                      text: '\naverage ${spot.y.toInt()} mm',
                      style:
                          const TextStyle(color: AppColors.contentColorOrange),
                    ),
                  ],
                ),
            ],
          ),
        ),
      );
}
