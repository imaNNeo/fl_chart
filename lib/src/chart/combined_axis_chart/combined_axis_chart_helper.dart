import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:fl_chart/src/chart/bar_chart/bar_chart_helper.dart';
import 'package:fl_chart/src/chart/line_chart/line_chart_helper.dart';
import 'package:flutter/widgets.dart';

typedef _AxisRange = (double minX, double maxX, double minY, double maxY);

/// Contains anything that helps CombinedAxisChart works
class CombinedAxisChartHelper {
  /// Calculates the smallest [minX], [maxX], [minY], and [maxY] values that
  /// show all of the [charts].
  _AxisRange calculateMaxAxisValues(List<AxisChartData> charts) {
    final groupsX = calculateBarGroupsX(charts);
    final ranges = [
      for (final chart in charts)
        if (_calculateRange(chart, groupsX) case final range?) range,
    ];
    if (ranges.isEmpty) {
      return (0, 0, 0, 0);
    }
    return ranges.reduce(
      (a, b) => (
        min(a.$1, b.$1),
        max(a.$2, b.$2),
        min(a.$3, b.$3),
        max(a.$4, b.$4),
      ),
    );
  }

  /// Calculates the sorted x values of the bar groups of all [charts].
  List<double> calculateBarGroupsX(List<AxisChartData> charts) => {
        for (final chart in charts)
          if (chart is BarChartData)
            for (final group in chart.barGroups) group.x.toDouble(),
      }.toList()
        ..sort();

  _AxisRange? _calculateRange(AxisChartData chart, List<double> groupsX) {
    switch (chart) {
      case BarChartData():
        if (chart.barGroups.isEmpty) {
          return null;
        }
        // Half of the distance between two groups is free around each group
        var margin = groupsX.length == 1 ? 0.5 : double.infinity;
        for (var i = 1; i < groupsX.length; i++) {
          margin = min(margin, (groupsX[i] - groupsX[i - 1]) / 2);
        }
        final ownX = chart.barGroups.map((group) => group.x);
        final (minY, maxY) =
            BarChartHelper().calculateMaxAxisValues(chart.barGroups);
        return (
          chart.xRange?.$1 ?? ownX.reduce(min) - margin,
          chart.xRange?.$2 ?? ownX.reduce(max) + margin,
          chart.minY.isNaN ? minY : chart.minY,
          chart.maxY.isNaN ? maxY : chart.maxY,
        );
      case LineChartData():
        if (!chart.lineBarsData.any((barData) => barData.hasValidSpots)) {
          return null;
        }
        final (minX, maxX, minY, maxY) =
            LineChartHelper().calculateMaxAxisValues(chart.lineBarsData);
        return (
          chart.minX.isNaN ? minX : chart.minX,
          chart.maxX.isNaN ? maxX : chart.maxX,
          chart.minY.isNaN ? minY : chart.minY,
          chart.maxY.isNaN ? maxY : chart.maxY,
        );
      case ScatterChartData(scatterSpots: []):
      case CandlestickChartData(candlestickSpots: []):
        return null;
      default:
        return (chart.minX, chart.maxX, chart.minY, chart.maxY);
    }
  }

  /// Copies the [chart] with the axes of [data], and without the grid, range
  /// annotations and background, which [data] draws for all of the charts. The
  /// [chart] doesn't draw the border, but it clips itself to it.
  AxisChartData shareAxes(AxisChartData chart, CombinedAxisChartData data) {
    const gridData = FlGridData(show: false);
    const rangeAnnotations = RangeAnnotations();
    const backgroundColor = Color(0x00000000);
    return switch (chart) {
      BarChartData() => chart.copyWith(
          xRange: (data.minX, data.maxX),
          minY: data.minY,
          maxY: data.maxY,
          gridData: gridData,
          rangeAnnotations: rangeAnnotations,
          backgroundColor: backgroundColor,
          borderData: data.borderData,
          rotationQuarterTurns: data.rotationQuarterTurns,
        ),
      LineChartData() => chart.copyWith(
          minX: data.minX,
          maxX: data.maxX,
          minY: data.minY,
          maxY: data.maxY,
          gridData: gridData,
          rangeAnnotations: rangeAnnotations,
          backgroundColor: backgroundColor,
          borderData: data.borderData,
          rotationQuarterTurns: data.rotationQuarterTurns,
        ),
      ScatterChartData() => chart.copyWith(
          minX: data.minX,
          maxX: data.maxX,
          minY: data.minY,
          maxY: data.maxY,
          gridData: gridData,
          backgroundColor: backgroundColor,
          borderData: data.borderData,
          rotationQuarterTurns: data.rotationQuarterTurns,
        ),
      CandlestickChartData() => chart.copyWith(
          minX: data.minX,
          maxX: data.maxX,
          minY: data.minY,
          maxY: data.maxY,
          gridData: gridData,
          rangeAnnotations: rangeAnnotations,
          backgroundColor: backgroundColor,
          borderData: data.borderData,
          rotationQuarterTurns: data.rotationQuarterTurns,
        ),
      _ => chart,
    };
  }

  /// Finds the first [FlTouchData.longPressDuration] of the [charts] that are
  /// not disabled.
  Duration? findLongPressDuration(List<AxisChartData> charts) => charts
      .map<FlTouchData<BaseTouchResponse>?>(
        (chart) => switch (chart) {
          BarChartData() => chart.barTouchData,
          LineChartData() => chart.lineTouchData,
          ScatterChartData() => chart.scatterTouchData,
          CandlestickChartData() => chart.candlestickTouchData,
          _ => null,
        },
      )
      .nonNulls
      .where((touchData) => touchData.enabled)
      .map((touchData) => touchData.longPressDuration)
      .nonNulls
      .firstOrNull;
}
