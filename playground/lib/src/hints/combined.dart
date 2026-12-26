import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../hints.dart';
import '../hosts/bar.dart';

/// The hints of the combined chart properties.
final combinedHints = <String, PropertyHint>{
  'CombinedAxisChartData.charts': PropertyHint(
    sample: '[BarChartData(barGroups: ...), LineChartData(lineBarsData: ...)]',
    presets: [
      Preset(
        '[BarChartData(barGroups: ...), ScatterChartData(scatterSpots: [ScatterSpot(1, 6), ScatterSpot(4, 6)])]',
        [
          BarChartData(barGroups: sampleGroups()),
          ScatterChartData(
            scatterSpots: [ScatterSpot(1, 6), ScatterSpot(4, 6)],
          ),
        ],
      ),
    ],
  ),
  'CombinedAxisChartData.titlesData': const PropertyHint(
    sample: 'FlTitlesData(topTitles: AxisTitles(), rightTitles: AxisTitles(), leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 28, interval: 1)), bottomTitles: AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 24)))',
    presets: [Preset('FlTitlesData(show: false)', FlTitlesData(show: false))],
  ),
  'CombinedAxisChartData.gridData': const PropertyHint(
    sample: 'FlGridData(drawVerticalLine: false, horizontalInterval: 1)',
    presets: [Preset('FlGridData(show: false)', FlGridData(show: false))],
  ),
  'CombinedAxisChartData.borderData': PropertyHint(
    sample: 'FlBorderData(show: false)',
    presets: [
      Preset(
        'FlBorderData(border: Border.all(color: Colors.white24))',
        FlBorderData(border: Border.all(color: Colors.white24)),
      ),
    ],
  ),
  'CombinedAxisChartData.rangeAnnotations': PropertyHint(
    presets: [
      Preset(
        'RangeAnnotations(verticalRangeAnnotations: [VerticalRangeAnnotation(x1: 1.5, x2: 3.5, color: Colors.white10)])',
        RangeAnnotations(
          verticalRangeAnnotations: [
            VerticalRangeAnnotation(x1: 1.5, x2: 3.5, color: Colors.white10),
          ],
        ),
      ),
    ],
  ),
  'CombinedAxisChartData.extraLinesData': PropertyHint(
    presets: [
      Preset(
        'ExtraLinesData(horizontalLines: [HorizontalLine(y: 4.5, color: Colors.amber, dashArray: [6, 4])])',
        ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: 4.5,
              color: Colors.amber,
              dashArray: const [6, 4],
            ),
          ],
        ),
      ),
    ],
  ),
  'CombinedAxisChartData.minX': const PropertyHint(min: -3, max: 0),
  'CombinedAxisChartData.maxX': const PropertyHint(min: 6, max: 12),
  'CombinedAxisChartData.minY': const PropertyHint(min: -3, max: 0),
  'CombinedAxisChartData.maxY': const PropertyHint(min: 6, max: 12),
  'CombinedAxisChartData.clipData': const PropertyHint(
    requires: {'maxY': 4.0},
    presets: [Preset('FlClipData.all()', FlClipData.all())],
  ),
  'CombinedAxisChartData.rotationQuarterTurns': const PropertyHint(
    min: 0,
    max: 3,
  ),
};
