// coverage:ignore-file
import 'dart:ui';

import 'package:equatable/equatable.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/widgets.dart';

/// [CombinedAxisChart] needs this class to render itself.
///
/// It holds the [charts] and everything that they share, including the axes,
/// titles, grid, border, ...
class CombinedAxisChartData extends AxisChartData with Equatable {
  /// [CombinedAxisChart] draws the [charts] on top of each other, the first one
  /// is at the bottom. All of them use the same x and y axis.
  ///
  /// The titles, grid, border, background and range annotations come from this
  /// class, those of the [charts] are not used.
  /// Each chart keeps its own touch data (for example
  /// [LineChartData.lineTouchData]), [extraLinesData] and [clipData].
  ///
  /// If you don't provide [minX], [maxX], [minY] and [maxY], they are calculated
  /// from the [charts]. Each group of a [BarChartData] is drawn at its
  /// [BarChartGroupData.x], [BarChartData.alignment] is not used.
  CombinedAxisChartData({
    List<AxisChartData>? charts,
    FlTitlesData? titlesData,
    super.gridData,
    super.borderData,
    super.rangeAnnotations,
    super.extraLinesData,
    double? minX,
    double? maxX,
    super.baselineX,
    double? minY,
    double? maxY,
    super.baselineY,
    super.clipData,
    super.backgroundColor,
    super.rotationQuarterTurns,
  })  : assert(
          charts == null || !charts.any((e) => e is CombinedAxisChartData),
          'A CombinedAxisChart can not be a part of another one',
        ),
        charts = charts ?? const [],
        super(
          titlesData: titlesData ?? const FlTitlesData(topTitles: AxisTitles()),
          minX: minX ?? double.nan,
          maxX: maxX ?? double.nan,
          minY: minY ?? double.nan,
          maxY: maxY ?? double.nan,
        );

  /// The charts to draw, from the bottom to the top. You can use
  /// [BarChartData], [LineChartData], [ScatterChartData] and
  /// [CandlestickChartData].
  final List<AxisChartData> charts;

  /// Copies current [CombinedAxisChartData] to a new [CombinedAxisChartData],
  /// and replaces provided values.
  CombinedAxisChartData copyWith({
    List<AxisChartData>? charts,
    FlTitlesData? titlesData,
    FlGridData? gridData,
    FlBorderData? borderData,
    RangeAnnotations? rangeAnnotations,
    ExtraLinesData? extraLinesData,
    double? minX,
    double? maxX,
    double? baselineX,
    double? minY,
    double? maxY,
    double? baselineY,
    FlClipData? clipData,
    Color? backgroundColor,
    int? rotationQuarterTurns,
  }) =>
      CombinedAxisChartData(
        charts: charts ?? this.charts,
        titlesData: titlesData ?? this.titlesData,
        gridData: gridData ?? this.gridData,
        borderData: borderData ?? this.borderData,
        rangeAnnotations: rangeAnnotations ?? this.rangeAnnotations,
        extraLinesData: extraLinesData ?? this.extraLinesData,
        minX: minX ?? this.minX,
        maxX: maxX ?? this.maxX,
        baselineX: baselineX ?? this.baselineX,
        minY: minY ?? this.minY,
        maxY: maxY ?? this.maxY,
        baselineY: baselineY ?? this.baselineY,
        clipData: clipData ?? this.clipData,
        backgroundColor: backgroundColor ?? this.backgroundColor,
        rotationQuarterTurns: rotationQuarterTurns ?? this.rotationQuarterTurns,
      );

  /// Lerps a [BaseChartData] based on [t] value, check [Tween.lerp].
  ///
  /// It doesn't lerp the [charts], because each of them has its own animation.
  @override
  CombinedAxisChartData lerp(BaseChartData a, BaseChartData b, double t) {
    if (a is CombinedAxisChartData && b is CombinedAxisChartData) {
      return CombinedAxisChartData(
        charts: b.charts,
        titlesData: FlTitlesData.lerp(a.titlesData, b.titlesData, t),
        gridData: FlGridData.lerp(a.gridData, b.gridData, t),
        borderData: FlBorderData.lerp(a.borderData, b.borderData, t),
        rangeAnnotations:
            RangeAnnotations.lerp(a.rangeAnnotations, b.rangeAnnotations, t),
        extraLinesData:
            ExtraLinesData.lerp(a.extraLinesData, b.extraLinesData, t),
        minX: lerpDouble(a.minX, b.minX, t),
        maxX: lerpDouble(a.maxX, b.maxX, t),
        baselineX: lerpDouble(a.baselineX, b.baselineX, t),
        minY: lerpDouble(a.minY, b.minY, t),
        maxY: lerpDouble(a.maxY, b.maxY, t),
        baselineY: lerpDouble(a.baselineY, b.baselineY, t),
        clipData: b.clipData,
        backgroundColor: Color.lerp(a.backgroundColor, b.backgroundColor, t),
        rotationQuarterTurns: b.rotationQuarterTurns,
      );
    } else {
      throw Exception('Illegal State');
    }
  }

  /// Used for equality check, see [Equatable].
  @override
  List<Object?> get props => [charts, ...super.props];
}

/// It lerps a [CombinedAxisChartData] to another [CombinedAxisChartData] (handles animation for updating values)
class CombinedAxisChartDataTween extends Tween<CombinedAxisChartData> {
  CombinedAxisChartDataTween({
    required CombinedAxisChartData begin,
    required CombinedAxisChartData end,
  }) : super(begin: begin, end: end);

  /// Lerps a [CombinedAxisChartData] based on [t] value, check [Tween.lerp].
  @override
  CombinedAxisChartData lerp(double t) => begin!.lerp(begin!, end!, t);
}
