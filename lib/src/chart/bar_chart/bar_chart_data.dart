// coverage:ignore-file
import 'dart:math';
import 'dart:ui';

import 'package:equatable/equatable.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:fl_chart/src/extensions/color_extension.dart';
import 'package:fl_chart/src/utils/lerp.dart';
import 'package:fl_chart/src/utils/utils.dart';
import 'package:flutter/widgets.dart';

/// [BarChart] needs this class to render itself.
///
/// It holds data needed to draw a bar chart,
/// including bar lines, colors, spaces, touches, ...
class BarChartData extends AxisChartData with Equatable {
  /// [BarChart] draws some [barGroups] and aligns them using [alignment],
  /// if [alignment] is [BarChartAlignment.center], you can define [groupsSpace]
  /// to apply space between them.
  ///
  /// It draws some titles on left, top, right, bottom sides per each axis number,
  /// you can modify [titlesData] to have your custom titles,
  /// you can restrict the y axis using [minY], and [maxY] values.
  ///
  /// It draws a color as a background behind everything you can set it using [backgroundColor],
  /// then a grid over it, you can customize it using [gridData],
  /// and it draws 4 borders around your chart, you can customize it using [borderData].
  ///
  /// You can annotate some regions with a highlight color using [rangeAnnotations].
  ///
  /// You can modify [barTouchData] to customize touch behaviors and responses.
  ///
  /// Horizontal lines are drawn with [extraLinesData]. Vertical lines will not be painted if received.
  /// Please see issue #1149 (https://github.com/imaNNeo/fl_chart/issues/1149) for vertical lines.
  BarChartData({
    List<BarChartGroupData>? barGroups,
    double? groupsSpace,
    BarChartAlignment? alignment,
    FlTitlesData? titlesData,
    BarTouchData? barTouchData,
    double? maxY,
    double? minY,
    super.baselineY,
    FlGridData? gridData,
    super.borderData,
    RangeAnnotations? rangeAnnotations,
    super.backgroundColor,
    ExtraLinesData? extraLinesData,
    super.rotationQuarterTurns,
    this.errorIndicatorData = const FlErrorIndicatorData(),
  })  : barGroups = barGroups ?? const [],
        groupsSpace = groupsSpace ?? 16,
        alignment = alignment ?? BarChartAlignment.spaceEvenly,
        barTouchData = barTouchData ?? const BarTouchData(),
        super(
          titlesData: titlesData ??
              const FlTitlesData(
                topTitles: AxisTitles(),
              ),
          gridData: gridData ?? const FlGridData(),
          rangeAnnotations: rangeAnnotations ?? const RangeAnnotations(),
          extraLinesData: extraLinesData ?? const ExtraLinesData(),
          minX: 0,
          maxX: 1,
          maxY: maxY ?? double.nan,
          minY: minY ?? double.nan,
        );

  /// [BarChart] draws [barGroups] that each of them contains a list of [BarChartRodData].
  final List<BarChartGroupData> barGroups;

  /// Apply space between the [barGroups].
  ///
  /// It is used only when [alignment] is [BarChartAlignment.start],
  /// [BarChartAlignment.center] or [BarChartAlignment.end] (the other
  /// alignments spread the groups in the free space).
  final double groupsSpace;

  /// Arrange the [barGroups], see [BarChartAlignment].
  final BarChartAlignment alignment;

  /// Handles touch behaviors and responses.
  final BarTouchData barTouchData;

  /// Holds data for showing error (threshold) indicators on the spots in
  /// the different [BarChartGroupData.barRods]
  final FlErrorIndicatorData<BarChartSpotErrorRangeCallbackInput>
      errorIndicatorData;

  /// Copies current [BarChartData] to a new [BarChartData],
  /// and replaces provided values.
  BarChartData copyWith({
    List<BarChartGroupData>? barGroups,
    double? groupsSpace,
    BarChartAlignment? alignment,
    FlTitlesData? titlesData,
    RangeAnnotations? rangeAnnotations,
    BarTouchData? barTouchData,
    FlGridData? gridData,
    FlBorderData? borderData,
    double? maxY,
    double? minY,
    double? baselineY,
    Color? backgroundColor,
    ExtraLinesData? extraLinesData,
    int? rotationQuarterTurns,
    FlErrorIndicatorData<BarChartSpotErrorRangeCallbackInput>?
        errorIndicatorData,
  }) =>
      BarChartData(
        barGroups: barGroups ?? this.barGroups,
        groupsSpace: groupsSpace ?? this.groupsSpace,
        alignment: alignment ?? this.alignment,
        titlesData: titlesData ?? this.titlesData,
        rangeAnnotations: rangeAnnotations ?? this.rangeAnnotations,
        barTouchData: barTouchData ?? this.barTouchData,
        gridData: gridData ?? this.gridData,
        borderData: borderData ?? this.borderData,
        maxY: maxY ?? this.maxY,
        minY: minY ?? this.minY,
        baselineY: baselineY ?? this.baselineY,
        backgroundColor: backgroundColor ?? this.backgroundColor,
        extraLinesData: extraLinesData ?? this.extraLinesData,
        rotationQuarterTurns: rotationQuarterTurns ?? this.rotationQuarterTurns,
        errorIndicatorData: errorIndicatorData ?? this.errorIndicatorData,
      );

  /// Lerps a [BaseChartData] based on [t] value, check [Tween.lerp].
  @override
  BarChartData lerp(BaseChartData a, BaseChartData b, double t) {
    if (a is BarChartData && b is BarChartData) {
      return BarChartData(
        barGroups: lerpBarChartGroupDataList(a.barGroups, b.barGroups, t),
        groupsSpace: lerpDouble(a.groupsSpace, b.groupsSpace, t),
        alignment: b.alignment,
        titlesData: FlTitlesData.lerp(a.titlesData, b.titlesData, t),
        rangeAnnotations:
            RangeAnnotations.lerp(a.rangeAnnotations, b.rangeAnnotations, t),
        barTouchData: b.barTouchData,
        gridData: FlGridData.lerp(a.gridData, b.gridData, t),
        borderData: FlBorderData.lerp(a.borderData, b.borderData, t),
        maxY: lerpDouble(a.maxY, b.maxY, t),
        minY: lerpDouble(a.minY, b.minY, t),
        baselineY: lerpDouble(a.baselineY, b.baselineY, t),
        backgroundColor: Color.lerp(a.backgroundColor, b.backgroundColor, t),
        extraLinesData:
            ExtraLinesData.lerp(a.extraLinesData, b.extraLinesData, t),
        rotationQuarterTurns: b.rotationQuarterTurns,
        errorIndicatorData: FlErrorIndicatorData.lerp(
          a.errorIndicatorData,
          b.errorIndicatorData,
          t,
        ),
      );
    } else {
      throw Exception('Illegal State');
    }
  }

  /// Used for equality check, see [Equatable].
  @override
  List<Object?> get props => [
        barGroups,
        groupsSpace,
        alignment,
        titlesData,
        barTouchData,
        maxY,
        minY,
        baselineY,
        gridData,
        borderData,
        rangeAnnotations,
        backgroundColor,
        extraLinesData,
        rotationQuarterTurns,
        errorIndicatorData,
      ];
}

/// defines arrangement of [BarChartData.barGroups], check [MainAxisAlignment] for more details.
enum BarChartAlignment {
  /// Places the groups at the start of the chart.
  start,

  /// Places the groups at the end of the chart.
  end,

  /// Places the groups in the middle of the chart.
  center,

  /// Places the free space evenly between the groups, and before the first
  /// and after the last one.
  spaceEvenly,

  /// Places the free space evenly between the groups, and half of it before
  /// the first and after the last one.
  spaceAround,

  /// Places the free space evenly between the groups, and none before the
  /// first and after the last one.
  spaceBetween,
}

/// Represents a group of rods (or bars) inside the [BarChart].
///
/// in the [BarChart] we have some rods, they can be grouped or not,
/// if you want to have grouped bars, simply put them in each group,
/// otherwise just pass one of them in each group.
class BarChartGroupData with Equatable {
  /// [BarChart] renders groups, and arrange them using [BarChartData.alignment],
  /// [x] value defines the group's value in the x axis (set them incrementally).
  /// it renders a list of [BarChartRodData] that represents a rod (or a bar) in the bar chart,
  /// and applies [barsSpace] between them.
  ///
  /// you can show some tooltipIndicators (a popup with an information)
  /// on top of each [BarChartRodData] using [showingTooltipIndicators],
  /// just put indices you want to show it on top of them.
  BarChartGroupData({
    required this.x,
    bool? groupVertically,
    List<BarChartRodData>? barRods,
    double? barsSpace,
    List<int>? showingTooltipIndicators,
  })  : groupVertically = groupVertically ?? false,
        barRods = barRods ?? const [],
        barsSpace = barsSpace ?? 2,
        showingTooltipIndicators = showingTooltipIndicators ?? const [];

  /// Order along the x axis in which titles, and titles only, will be shown.
  ///
  /// Note [x] does not reorder bars from [barRods]; instead, it gets the title
  /// in [x] position through [SideTitles.getTitlesWidget] function.
  final int x;

  /// If set true, it will show bars below/above each other.
  /// Otherwise, it will show bars beside each other.
  final bool groupVertically;

  /// [BarChart] renders [barRods] that represents a rod (or a bar) in the bar chart.
  final List<BarChartRodData> barRods;

  /// [BarChart] applies [barsSpace] between [barRods] if [groupVertically] is false.
  final double barsSpace;

  /// you can show some tooltipIndicators (a popup with an information)
  /// on top of each [BarChartRodData] using [showingTooltipIndicators],
  /// just put indices you want to show it on top of them.
  ///
  /// An important point is that you have to disable the default touch behaviour
  /// to show the tooltip manually, see [BarTouchData.handleBuiltInTouches].
  final List<int> showingTooltipIndicators;

  /// width of the group (sum of all [BarChartRodData]'s width and spaces)
  double get width {
    if (barRods.isEmpty) {
      return 0;
    }

    if (groupVertically) {
      return barRods.map((rodData) => rodData.width).reduce(max);
    } else {
      final sumWidth = barRods
          .map((rodData) => rodData.width)
          .reduce((first, second) => first + second);
      final spaces = (barRods.length - 1) * barsSpace;

      return sumWidth + spaces;
    }
  }

  /// Copies current [BarChartGroupData] to a new [BarChartGroupData],
  /// and replaces provided values.
  BarChartGroupData copyWith({
    int? x,
    bool? groupVertically,
    List<BarChartRodData>? barRods,
    double? barsSpace,
    List<int>? showingTooltipIndicators,
  }) =>
      BarChartGroupData(
        x: x ?? this.x,
        groupVertically: groupVertically ?? this.groupVertically,
        barRods: barRods ?? this.barRods,
        barsSpace: barsSpace ?? this.barsSpace,
        showingTooltipIndicators:
            showingTooltipIndicators ?? this.showingTooltipIndicators,
      );

  /// Lerps a [BarChartGroupData] based on [t] value, check [Tween.lerp].
  static BarChartGroupData lerp(
    BarChartGroupData a,
    BarChartGroupData b,
    double t,
  ) =>
      BarChartGroupData(
        x: (a.x + (b.x - a.x) * t).round(),
        groupVertically: b.groupVertically,
        barRods: lerpBarChartRodDataList(a.barRods, b.barRods, t),
        barsSpace: lerpDouble(a.barsSpace, b.barsSpace, t),
        showingTooltipIndicators: lerpIntList(
          a.showingTooltipIndicators,
          b.showingTooltipIndicators,
          t,
        ),
      );

  /// Used for equality check, see [Equatable].
  @override
  List<Object?> get props => [
        x,
        groupVertically,
        barRods,
        barsSpace,
        showingTooltipIndicators,
      ];
}

/// Holds data about rendering each rod (or bar) in the [BarChart].
class BarChartRodData with Equatable {
  /// [BarChart] renders rods vertically from zero to [toY],
  /// and the x is equivalent to the [BarChartGroupData.x] value.
  ///
  /// It renders each rod using [color], [width], and [borderRadius] for rounding corners and also [borderSide] for stroke border.
  /// Optionally you can use [borderDashArray] if you want your borders to have dashed lines.
  ///
  /// This bar draws with provided [color] or [gradient].
  /// You must provide one of them.
  ///
  /// If you want to have a bar drawn in rear of this rod, use [backDrawRodData],
  /// it uses to have a bar with a passive color in rear of the rod,
  /// for example you can use it as the maximum value place holder.
  ///
  /// If you are a fan of stacked charts (If you don't know what is it, google it),
  /// you can fill up the [rodStackItems] to have a Stacked Chart.
  /// for example if you want to have a Stacked Chart with three colors:
  /// ```dart
  /// BarChartRodData(
  ///   toY: 9,
  ///   color: Colors.grey,
  ///   rodStackItems: [
  ///     BarChartRodStackItem(0, 3, Colors.red),
  ///     BarChartRodStackItem(3, 6, Colors.green),
  ///     BarChartRodStackItem(6, 9, Colors.blue),
  ///   ]
  /// )
  /// ```
  ///
  /// To mark a value beside the rod (for example a target or a personal
  /// best), add some [indicators].
  BarChartRodData({
    double? fromY,
    required this.toY,
    this.toYErrorRange,
    Color? color,
    this.gradient,
    double? width,
    BorderRadius? borderRadius,
    this.borderDashArray,
    BorderSide? borderSide,
    BackgroundBarChartRodData? backDrawRodData,
    List<BarChartRodStackItem>? rodStackItems,
    this.label = const BarChartRodLabel(show: false),
    List<BarChartRodIndicator>? indicators,
  })  : fromY = fromY ?? 0,
        color = color ??
            ((color == null && gradient == null)
                ? const Color(0xFF00BCD4)
                : null),
        width = width ?? 8,
        borderRadius = Utils().normalizeBorderRadius(borderRadius, width ?? 8),
        borderSide = Utils().normalizeBorderSide(borderSide, width ?? 8),
        backDrawRodData = backDrawRodData ?? BackgroundBarChartRodData(),
        rodStackItems = rodStackItems ?? const [],
        indicators = indicators ?? const [];

  /// [BarChart] renders rods vertically from [fromY].
  final double fromY;

  /// [BarChart] renders rods vertically from [fromY] to [toY].
  final double toY;

  /// If the data has error range/threshold, it will be rendered
  /// with this error range. So you can provide the
  /// [FlErrorRange.lowerBy] and [FlErrorRange.upperBy] that is relative to
  /// the [toY] property.
  ///
  /// If you want to customize the visual representation of the error range,
  /// you can use [BarChartData.errorIndicatorData] to customize the error range
  final FlErrorRange? toYErrorRange;

  /// If provided, this [BarChartRodData] draws with this [color].
  /// Otherwise we use [gradient] to draw the rod.
  /// It throws an exception if you provide both [color] and [gradient].
  ///
  /// Defaults to [`Colors.cyan`](https://api.flutter.dev/flutter/material/Colors-class.html) if neither [color] nor [gradient] is provided.
  final Color? color;

  /// If provided, this [BarChartRodData] draws with this [gradient].
  /// Otherwise we use [color] to draw the rod.
  /// It throws an exception if you provide both [color] and [gradient].
  ///
  /// You can use any [Gradient] here, such as [LinearGradient] or [RadialGradient].
  final Gradient? gradient;

  /// The width of the rod.
  final double width;

  /// The rounding of the corners of the rod. When null, the rod is fully
  /// rounded (with a radius of half of its [width]).
  final BorderRadius? borderRadius;

  /// Draws the [borderSide] dashed, it's a circular array of dash lengths
  /// and gaps. For example, `[5, 10]` results in dashes 5 pixels long
  /// followed by gaps 10 pixels long.
  final List<int>? borderDashArray;

  /// The border stroke around the rod, see [BorderSide].
  ///
  /// When null, the rod has no border (a [BorderSide] with a width of `0`).
  /// The width of the border is capped to half of the rod's [width].
  final BorderSide borderSide;

  /// If you want to have a bar drawn in rear of this rod, use [backDrawRodData],
  /// it uses to have a bar with a passive color in rear of the rod,
  /// for example you can use it as the maximum value place holder.
  final BackgroundBarChartRodData backDrawRodData;

  /// If you are a fan of stacked charts (If you don't know what is it, google it),
  /// you can fill up the [rodStackItems] to have a Stacked Chart.
  final List<BarChartRodStackItem> rodStackItems;

  /// Optional label to display near the rod tip.
  final BarChartRodLabel label;

  /// Markers drawn beside the rod, each one at its own
  /// [BarChartRodIndicator.y] (for example a pointer to a target value).
  final List<BarChartRodIndicator> indicators;

  /// Determines the upward or downward direction
  bool isUpward() => toY >= fromY;

  /// Copies current [BarChartRodData] to a new [BarChartRodData],
  /// and replaces provided values.
  BarChartRodData copyWith({
    double? fromY,
    double? toY,
    FlErrorRange? toYErrorRange,
    Color? color,
    Gradient? gradient,
    double? width,
    BorderRadius? borderRadius,
    List<int>? dashArray,
    BorderSide? borderSide,
    BackgroundBarChartRodData? backDrawRodData,
    List<BarChartRodStackItem>? rodStackItems,
    BarChartRodLabel? label,
    List<BarChartRodIndicator>? indicators,
  }) =>
      BarChartRodData(
        fromY: fromY ?? this.fromY,
        toY: toY ?? this.toY,
        toYErrorRange: toYErrorRange ?? this.toYErrorRange,
        color: color ?? this.color,
        gradient: gradient ?? this.gradient,
        width: width ?? this.width,
        borderRadius: borderRadius ?? this.borderRadius,
        borderDashArray: borderDashArray,
        borderSide: borderSide ?? this.borderSide,
        backDrawRodData: backDrawRodData ?? this.backDrawRodData,
        rodStackItems: rodStackItems ?? this.rodStackItems,
        label: label ?? this.label,
        indicators: indicators ?? this.indicators,
      );

  /// Lerps a [BarChartRodData] based on [t] value, check [Tween.lerp].
  static BarChartRodData lerp(BarChartRodData a, BarChartRodData b, double t) =>
      BarChartRodData(
        gradient: Gradient.lerp(a.gradient, b.gradient, t),
        color: Color.lerp(a.color, b.color, t),
        width: lerpDouble(a.width, b.width, t),
        borderRadius: BorderRadius.lerp(a.borderRadius, b.borderRadius, t),
        borderDashArray: lerpIntList(a.borderDashArray, b.borderDashArray, t),
        borderSide: BorderSide.lerp(a.borderSide, b.borderSide, t),
        fromY: lerpDouble(a.fromY, b.fromY, t),
        toY: lerpDouble(a.toY, b.toY, t)!,
        toYErrorRange: FlErrorRange.lerp(a.toYErrorRange, b.toYErrorRange, t),
        backDrawRodData: BackgroundBarChartRodData.lerp(
          a.backDrawRodData,
          b.backDrawRodData,
          t,
        ),
        rodStackItems:
            lerpBarChartRodStackList(a.rodStackItems, b.rodStackItems, t),
        label: BarChartRodLabel.lerpBarChartRodLabel(a.label, b.label, t),
        indicators: lerpBarChartRodIndicatorList(a.indicators, b.indicators, t),
      );

  /// Used for equality check, see [Equatable].
  @override
  List<Object?> get props => [
        fromY,
        toY,
        toYErrorRange,
        width,
        borderRadius,
        borderDashArray,
        borderSide,
        backDrawRodData,
        rodStackItems,
        color,
        gradient,
        label,
        indicators,
      ];
}

/// The side of a [BarChartRodData] that a [BarChartRodIndicator] is drawn on.
///
/// The sides are in the frame of a vertical bar chart. When the chart is
/// rotated with [BarChartData.rotationQuarterTurns], they turn with it.
enum BarChartRodIndicatorSide {
  /// Draws the indicator on the left of the rod.
  left,

  /// Draws the indicator on the right of the rod.
  right,
}

/// A marker drawn beside a [BarChartRodData] at the value [y].
///
/// Use it to point at a value that is not the rod's own value, for example
/// a target or a personal best:
/// ```dart
/// BarChartRodData(
///   toY: 7,
///   indicators: [
///     BarChartRodIndicator(y: 9),
///   ],
/// )
/// ```
/// It is drawn by its [painter], see [BarChartRodIndicatorPainter] to draw
/// your own shape.
class BarChartRodIndicator with Equatable {
  /// Draws [painter] at [y], on the [side] of the rod, [offset] pixels away
  /// from the edge of the rod.
  const BarChartRodIndicator({
    required this.y,
    this.side = BarChartRodIndicatorSide.right,
    this.offset = 0,
    this.painter = const BarChartRodPointerPainter(),
  });

  /// The value on the y axis that the indicator points at.
  final double y;

  /// The side of the rod that the indicator is drawn on.
  final BarChartRodIndicatorSide side;

  /// The gap in pixels between the edge of the rod and the indicator.
  final double offset;

  /// Draws the indicator, see [BarChartRodIndicatorPainter].
  final BarChartRodIndicatorPainter painter;

  /// Copies current [BarChartRodIndicator] to a new [BarChartRodIndicator],
  /// and replaces provided values.
  BarChartRodIndicator copyWith({
    double? y,
    BarChartRodIndicatorSide? side,
    double? offset,
    BarChartRodIndicatorPainter? painter,
  }) =>
      BarChartRodIndicator(
        y: y ?? this.y,
        side: side ?? this.side,
        offset: offset ?? this.offset,
        painter: painter ?? this.painter,
      );

  /// Lerps a [BarChartRodIndicator] based on [t] value, check [Tween.lerp].
  static BarChartRodIndicator lerp(
    BarChartRodIndicator a,
    BarChartRodIndicator b,
    double t,
  ) =>
      BarChartRodIndicator(
        y: lerpDouble(a.y, b.y, t)!,
        side: b.side,
        offset: lerpDouble(a.offset, b.offset, t)!,
        painter: a.painter.lerp(b.painter, t),
      );

  /// Used for equality check, see [Equatable].
  @override
  List<Object?> get props => [y, side, offset, painter];
}

/// Draws the shape of a [BarChartRodIndicator].
///
/// Extend it to draw your own indicator, like [FlDotPainter] for the dots.
/// [BarChartRodPointerPainter] is the built-in one.
abstract class BarChartRodIndicatorPainter with Equatable {
  const BarChartRodIndicatorPainter();

  /// Draws the indicator of [rod].
  ///
  /// [anchor] is the point on the edge of the rod (moved away from the rod
  /// by [BarChartRodIndicator.offset]) at [BarChartRodIndicator.y].
  /// Draw the shape away from the rod, towards [side].
  void draw(
    Canvas canvas,
    Offset anchor,
    BarChartRodIndicatorSide side,
    BarChartRodData rod,
  );

  /// Lerps this painter to [b]. A lerp between two painters of different
  /// types returns [b].
  BarChartRodIndicatorPainter lerp(BarChartRodIndicatorPainter b, double t);
}

/// Draws a [BarChartRodIndicator] as a triangle that points at the rod.
class BarChartRodPointerPainter extends BarChartRodIndicatorPainter {
  /// Draws a triangle filled with [color], with its tip on the anchor point.
  /// [width] is its size away from the rod and [height] is the size of its
  /// base, along the rod.
  const BarChartRodPointerPainter({
    this.color,
    this.width = 8,
    this.height = 10,
  });

  /// The fill color of the pointer.
  ///
  /// When null, it uses the [BarChartRodData.color] of the rod, or a grey
  /// color if the rod has a gradient.
  final Color? color;

  /// The size of the pointer away from the rod, in pixels.
  final double width;

  /// The size of the base of the pointer, along the rod, in pixels.
  final double height;

  @override
  void draw(
    Canvas canvas,
    Offset anchor,
    BarChartRodIndicatorSide side,
    BarChartRodData rod,
  ) {
    final direction = side == BarChartRodIndicatorSide.right ? 1.0 : -1.0;
    final baseX = anchor.dx + direction * width;
    final path = Path()
      ..moveTo(anchor.dx, anchor.dy)
      ..lineTo(baseX, anchor.dy - height / 2)
      ..lineTo(baseX, anchor.dy + height / 2)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color ?? rod.color ?? const Color(0xFF9E9E9E)
        ..style = PaintingStyle.fill,
    );
  }

  @override
  BarChartRodIndicatorPainter lerp(BarChartRodIndicatorPainter b, double t) {
    if (b is! BarChartRodPointerPainter) {
      return b;
    }
    return BarChartRodPointerPainter(
      color: Color.lerp(color, b.color, t),
      width: lerpDouble(width, b.width, t)!,
      height: lerpDouble(height, b.height, t)!,
    );
  }

  /// Used for equality check, see [Equatable].
  @override
  List<Object?> get props => [color, width, height];
}

/// A colored section of Stacked Chart rod item
///
/// Each [BarChartRodData] can have a list of [BarChartRodStackItem] (with different colors
/// and position) to represent a Stacked Chart rod,
class BarChartRodStackItem with Equatable {
  /// Renders a section of Stacked Chart from [fromY] to [toY] with [color] or [gradient]
  /// for example if you want to have a Stacked Chart with three colors:
  /// ```dart
  /// BarChartRodData(
  ///   toY: 9,
  ///   color: Colors.grey,
  ///   rodStackItems: [
  ///     BarChartRodStackItem(0, 3, Colors.red),
  ///     BarChartRodStackItem(3, 6, Colors.green),
  ///     BarChartRodStackItem(6, 9, Colors.blue),
  ///   ]
  /// )
  /// ```
  /// To use the [gradient], set [color] to null
  BarChartRodStackItem(
    this.fromY,
    this.toY,
    this.color, {
    this.gradient,
    this.label,
    this.labelStyle,
    this.borderSide = Utils.defaultBorderSide,
  }) : assert(
          color != null || gradient != null,
          'You must provide either a color or gradient',
        );

  /// An optional text label of the stack item.
  final String? label;

  /// The [TextStyle] of the [label].
  final TextStyle? labelStyle;

  /// Renders a Stacked Chart section from [fromY]
  final double fromY;

  /// Renders a Stacked Chart section to [toY]
  final double toY;

  /// Renders a Stacked Chart section with [color]
  final Color? color;

  /// Renders a Stacked Chart section with [gradient]
  final Gradient? gradient;

  /// Renders border stroke for a Stacked Chart section
  final BorderSide borderSide;

  /// Copies current [BarChartRodStackItem] to a new [BarChartRodStackItem],
  /// and replaces provided values.
  BarChartRodStackItem copyWith({
    double? fromY,
    double? toY,
    Color? color,
    Gradient? gradient,
    String? label,
    TextStyle? labelStyle,
    BorderSide? borderSide,
  }) =>
      BarChartRodStackItem(
        fromY ?? this.fromY,
        toY ?? this.toY,
        color ?? this.color,
        gradient: gradient ?? this.gradient,
        label: label ?? this.label,
        labelStyle: labelStyle ?? this.labelStyle,
        borderSide: borderSide ?? this.borderSide,
      );

  /// Lerps a [BarChartRodStackItem] based on [t] value, check [Tween.lerp].
  static BarChartRodStackItem lerp(
    BarChartRodStackItem a,
    BarChartRodStackItem b,
    double t,
  ) =>
      BarChartRodStackItem(
        lerpDouble(a.fromY, b.fromY, t)!,
        lerpDouble(a.toY, b.toY, t)!,
        Color.lerp(a.color, b.color, t),
        gradient: Gradient.lerp(a.gradient, b.gradient, t),
        label: b.label,
        labelStyle: b.labelStyle,
        borderSide: BorderSide.lerp(a.borderSide, b.borderSide, t),
      );

  /// Used for equality check, see [Equatable].
  @override
  List<Object?> get props =>
      [fromY, toY, color, gradient, label, labelStyle, borderSide];
}

/// Holds values to draw a rod in rear of the main rod.
///
/// If you want to have a bar drawn in rear of the main rod, use [BarChartRodData.backDrawRodData],
/// it uses to have a bar with a passive color in rear of the rod,
/// for example you can use it as the maximum value place holder in rear of your rod.
class BackgroundBarChartRodData with Equatable {
  /// It will be rendered in rear of the main rod,
  /// background starts to show from [fromY] to [toY],
  /// It draws with [color] or [gradient]. You must provide one of them,
  /// you prevent to show it, using [show] property.
  BackgroundBarChartRodData({
    double? fromY,
    double? toY,
    bool? show,
    Color? color,
    this.gradient,
  })  : fromY = fromY ?? 0,
        toY = toY ?? 0,
        show = show ?? false,
        color = color ??
            ((color == null && gradient == null)
                ? const Color(0xFF607D8B)
                : null);

  /// Determines to show or hide this
  final bool show;

  /// [fromY] is where background starts to show
  final double fromY;

  /// background starts to show from [fromY] to [toY]
  final double toY;

  /// If provided, the background rod draws with this [color].
  /// Otherwise we use [gradient] to draw it.
  /// It throws an exception if you provide both [color] and [gradient].
  ///
  /// Defaults to [`Colors.blueGrey`](https://api.flutter.dev/flutter/material/Colors-class.html) if neither [color] nor [gradient] is
  /// provided.
  final Color? color;

  /// If provided, the background rod draws with this [gradient].
  /// Otherwise we use [color] to draw it.
  /// It throws an exception if you provide both [color] and [gradient].
  final Gradient? gradient;

  /// Lerps a [BackgroundBarChartRodData] based on [t] value, check [Tween.lerp].
  static BackgroundBarChartRodData lerp(
    BackgroundBarChartRodData a,
    BackgroundBarChartRodData b,
    double t,
  ) =>
      BackgroundBarChartRodData(
        fromY: lerpDouble(a.fromY, b.fromY, t),
        toY: lerpDouble(a.toY, b.toY, t),
        color: Color.lerp(a.color, b.color, t),
        gradient: Gradient.lerp(a.gradient, b.gradient, t),
        show: b.show,
      );

  /// Used for equality check, see [Equatable].
  @override
  List<Object?> get props => [
        show,
        fromY,
        toY,
        color,
        gradient,
      ];
}

/// Holds data to handle touch events, and touch responses in the [BarChart].
///
/// There is a touch flow, explained [here](https://flchart.dev/docs/handle-touches)
/// in a simple way, each chart's renderer captures the touch events, and passes the pointerEvent
/// to the painter, and gets touched spot, and wraps it into a concrete [BarTouchResponse].
class BarTouchData extends FlTouchData<BarTouchResponse> with Equatable {
  /// You can disable or enable the touch system using [enabled] flag,
  ///
  /// [touchCallback] notifies you about the happened touch/pointer events.
  /// It gives you a [FlTouchEvent] which is the happened event such as [FlPointerHoverEvent], [FlTapUpEvent], ...
  /// It also gives you a [BarTouchResponse] which contains information
  /// about the elements that has touched.
  ///
  /// Using [mouseCursorResolver] you can change the mouse cursor
  /// based on the provided [FlTouchEvent] and [BarTouchResponse]
  ///
  /// if [handleBuiltInTouches] is true, [BarChart] shows a tooltip popup on top of the bars if
  /// touch occurs (or you can show it manually using, [BarChartGroupData.showingTooltipIndicators]),
  /// You can customize this tooltip using [touchTooltipData].
  /// If you need to have a distance threshold for handling touches, use [touchExtraThreshold].
  /// If [allowTouchBarBackDraw] sets to true, touches will work
  /// on [BarChartRodData.backDrawRodData] too (by default it only works on the main rods).
  const BarTouchData({
    bool? enabled,
    BaseTouchCallback<BarTouchResponse>? touchCallback,
    MouseCursorResolver<BarTouchResponse>? mouseCursorResolver,
    Duration? longPressDuration,
    BarTouchTooltipData? touchTooltipData,
    EdgeInsets? touchExtraThreshold,
    bool? allowTouchBarBackDraw,
    bool? handleBuiltInTouches,
  })  : touchTooltipData = touchTooltipData ?? const BarTouchTooltipData(),
        touchExtraThreshold = touchExtraThreshold ?? const EdgeInsets.all(4),
        allowTouchBarBackDraw = allowTouchBarBackDraw ?? false,
        handleBuiltInTouches = handleBuiltInTouches ?? true,
        super(
          enabled ?? true,
          touchCallback,
          mouseCursorResolver,
          longPressDuration,
        );

  /// Determines how the tooltip looks on top of the touched rods,
  /// see [BarTouchTooltipData].
  final BarTouchTooltipData touchTooltipData;

  /// Extends the touchable area of each rod by these insets.
  final EdgeInsets touchExtraThreshold;

  /// If true, touching the background rod ([BarChartRodData.backDrawRodData])
  /// counts as touching the rod.
  final bool allowTouchBarBackDraw;

  /// If true, the chart handles touches by itself: it shows a tooltip
  /// bubble on top of the touched rod.
  final bool handleBuiltInTouches;

  /// Copies current [BarTouchData] to a new [BarTouchData],
  /// and replaces provided values.
  BarTouchData copyWith({
    bool? enabled,
    BaseTouchCallback<BarTouchResponse>? touchCallback,
    MouseCursorResolver<BarTouchResponse>? mouseCursorResolver,
    Duration? longPressDuration,
    BarTouchTooltipData? touchTooltipData,
    EdgeInsets? touchExtraThreshold,
    bool? allowTouchBarBackDraw,
    bool? handleBuiltInTouches,
  }) =>
      BarTouchData(
        enabled: enabled ?? this.enabled,
        touchCallback: touchCallback ?? this.touchCallback,
        mouseCursorResolver: mouseCursorResolver ?? this.mouseCursorResolver,
        longPressDuration: longPressDuration ?? this.longPressDuration,
        touchTooltipData: touchTooltipData ?? this.touchTooltipData,
        touchExtraThreshold: touchExtraThreshold ?? this.touchExtraThreshold,
        allowTouchBarBackDraw:
            allowTouchBarBackDraw ?? this.allowTouchBarBackDraw,
        handleBuiltInTouches: handleBuiltInTouches ?? this.handleBuiltInTouches,
      );

  /// Used for equality check, see [Equatable].
  @override
  List<Object?> get props => [
        enabled,
        touchCallback,
        mouseCursorResolver,
        longPressDuration,
        touchTooltipData,
        touchExtraThreshold,
        allowTouchBarBackDraw,
        handleBuiltInTouches,
      ];
}

/// Controls showing tooltip on top or bottom.
enum TooltipDirection {
  /// Tooltip shows on top if value is positive, on bottom if value is negative.
  auto,

  /// Tooltip always shows on top.
  top,

  /// Tooltip always shows on bottom.
  bottom,
}

/// Holds representation data for showing tooltip popup on top of rods.
class BarTouchTooltipData with Equatable {
  /// if [BarTouchData.handleBuiltInTouches] is true,
  /// [BarChart] shows a tooltip popup on top of rods automatically when touch happens,
  /// otherwise you can show it manually using [BarChartGroupData.showingTooltipIndicators].
  /// Tooltip shows on top of rods, with [getTooltipColor] as a background color.
  /// You can set the corner radius using [tooltipBorderRadius].
  /// If you want to have a padding inside the tooltip, fill [tooltipPadding],
  /// or If you want to have a bottom margin, set [tooltipMargin].
  /// Content of the tooltip will provide using [getTooltipItem] callback, you can override it
  /// and pass your custom data to show in the tooltip.
  /// You can restrict the tooltip's width using [maxContentWidth].
  /// Sometimes, [BarChart] shows the tooltip outside of the chart,
  /// you can set [fitInsideHorizontally] true to force it to shift inside the chart horizontally,
  /// also you can set [fitInsideVertically] true to force it to shift inside the chart vertically.
  const BarTouchTooltipData({
    BorderRadius? tooltipBorderRadius,
    EdgeInsets? tooltipPadding,
    double? tooltipMargin,
    FLHorizontalAlignment? tooltipHorizontalAlignment,
    double? tooltipHorizontalOffset,
    double? maxContentWidth,
    GetBarTooltipItem? getTooltipItem,
    GetBarTooltipColor? getTooltipColor,
    bool? fitInsideHorizontally,
    bool? fitInsideVertically,
    TooltipDirection? direction,
    double? rotateAngle,
    BorderSide? tooltipBorder,
  })  : _tooltipBorderRadius = tooltipBorderRadius,
        tooltipPadding = tooltipPadding ??
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        tooltipMargin = tooltipMargin ?? 16,
        tooltipHorizontalAlignment =
            tooltipHorizontalAlignment ?? FLHorizontalAlignment.center,
        tooltipHorizontalOffset = tooltipHorizontalOffset ?? 0,
        maxContentWidth = maxContentWidth ?? 120,
        getTooltipItem = getTooltipItem ?? defaultBarTooltipItem,
        getTooltipColor = getTooltipColor ?? defaultBarTooltipColor,
        fitInsideHorizontally = fitInsideHorizontally ?? false,
        fitInsideVertically = fitInsideVertically ?? false,
        direction = direction ?? TooltipDirection.auto,
        rotateAngle = rotateAngle ?? 0.0,
        tooltipBorder = tooltipBorder ?? BorderSide.none,
        super();

  /// Sets a rounded radius for the tooltip.
  final BorderRadius? _tooltipBorderRadius;

  /// Sets a rounded radius for the tooltip.
  BorderRadius get tooltipBorderRadius =>
      _tooltipBorderRadius ?? BorderRadius.circular(4);

  /// Applies a padding for showing contents inside the tooltip.
  final EdgeInsets tooltipPadding;

  /// Margin between the tooltip and the touched rod.
  final double tooltipMargin;

  /// Controls showing tooltip on left side, right side or center aligned with rod.
  final FLHorizontalAlignment tooltipHorizontalAlignment;

  /// Applies horizontal offset for showing tooltip.
  final double tooltipHorizontalOffset;

  /// Maximum width of the tooltip's content, a text row which is wider than
  /// this breaks into a new line.
  final double maxContentWidth;

  /// Retrieves data for showing content inside the tooltip.
  final GetBarTooltipItem getTooltipItem;

  /// Forces the tooltip to shift horizontally inside the chart, if overflow happens.
  final bool fitInsideHorizontally;

  /// Forces the tooltip to shift vertically inside the chart, if overflow happens.
  final bool fitInsideVertically;

  /// Controls showing tooltip on top or bottom, default is auto.
  final TooltipDirection direction;

  /// Controls the rotation of the tooltip (in degrees)
  final double rotateAngle;

  /// Border of the tooltip bubble.
  final BorderSide tooltipBorder;

  /// Retrieves the background color of the tooltip for each touched rod.
  final GetBarTooltipColor getTooltipColor;

  /// Used for equality check, see [Equatable].
  @override
  List<Object?> get props => [
        _tooltipBorderRadius,
        tooltipPadding,
        tooltipMargin,
        tooltipHorizontalAlignment,
        tooltipHorizontalOffset,
        maxContentWidth,
        getTooltipItem,
        fitInsideHorizontally,
        fitInsideVertically,
        rotateAngle,
        tooltipBorder,
        getTooltipColor,
      ];
}

/// Provides a [BarTooltipItem] for showing content inside the [BarTouchTooltipData].
///
/// You can override [BarTouchTooltipData.getTooltipItem], it gives you
/// [group], [groupIndex], [rod], and [rodIndex] that touch happened on,
/// then you should and pass your custom [BarTooltipItem] to show inside the tooltip popup.
typedef GetBarTooltipItem = BarTooltipItem? Function(
  BarChartGroupData group,
  int groupIndex,
  BarChartRodData rod,
  int rodIndex,
);

/// Default implementation for [BarTouchTooltipData.getTooltipItem].
BarTooltipItem? defaultBarTooltipItem(
  BarChartGroupData group,
  int groupIndex,
  BarChartRodData rod,
  int rodIndex,
) {
  final color = rod.gradient?.colors.first ?? rod.color;
  final textStyle = TextStyle(
    color: color,
    fontWeight: FontWeight.bold,
    fontSize: 14,
  );
  return BarTooltipItem(rod.toY.toString(), textStyle);
}

/// Holds data needed for showing custom tooltip content.
class BarTooltipItem with Equatable {
  /// content of the tooltip, is a [text] String with a [textStyle],
  /// [textDirection] and optional [children].
  BarTooltipItem(
    this.text,
    this.textStyle, {
    this.textAlign = TextAlign.center,
    this.textDirection = TextDirection.ltr,
    this.children,
  });

  /// Text of the content.
  final String text;

  /// TextStyle of the showing content.
  final TextStyle textStyle;

  /// TextAlign of the showing content.
  final TextAlign textAlign;

  /// Direction of showing text.
  final TextDirection textDirection;

  /// Add further style and format to the text of the tooltip
  final List<TextSpan>? children;

  /// Used for equality check, see [Equatable].
  @override
  List<Object?> get props => [
        text,
        textStyle,
        textAlign,
        textDirection,
        children,
      ];
}

//// Provides a [Color] to show different background color for each rod
///
/// You can override [BarTouchTooltipData.getTooltipColor], it gives you
/// [group] that touch happened on, then you should and pass your custom [Color] to set background color
/// of tooltip popup.
typedef GetBarTooltipColor = Color Function(
  BarChartGroupData group,
);

/// Default implementation for [BarTouchTooltipData.getTooltipColor].
Color defaultBarTooltipColor(BarChartGroupData group) =>
    const Color(0xFF607D8B).darken(15);

/// Holds information about touch response in the [BarChart].
///
/// You can override [BarTouchData.touchCallback] to handle touch events,
/// it gives you a [BarTouchResponse] and you can do whatever you want.
class BarTouchResponse extends AxisBaseTouchResponse {
  /// If touch happens, [BarChart] processes it internally and passes out a BarTouchedSpot
  /// that contains a [spot], it gives you information about the touched spot.
  BarTouchResponse({
    required super.touchLocation,
    required super.touchChartCoordinate,
    required this.spot,
  });

  /// Gives information about the touched spot
  final BarTouchedSpot? spot;

  /// Copies current [BarTouchResponse] to a new [BarTouchResponse],
  /// and replaces provided values.
  BarTouchResponse copyWith({
    Offset? touchLocation,
    Offset? touchChartCoordinate,
    BarTouchedSpot? spot,
  }) =>
      BarTouchResponse(
        touchLocation: touchLocation ?? this.touchLocation,
        touchChartCoordinate: touchChartCoordinate ?? this.touchChartCoordinate,
        spot: spot ?? this.spot,
      );
}

/// It gives you information about the touched spot.
class BarTouchedSpot extends TouchedSpot with Equatable {
  /// When touch happens, a [BarTouchedSpot] returns as a output,
  /// it tells you where the touch happened.
  /// [touchedBarGroup], and [touchedBarGroupIndex] tell you in which group touch happened,
  /// [touchedRodData], and [touchedRodDataIndex] tell you in which rod touch happened,
  /// [touchedStackItem], and [touchedStackItemIndex] tell you in which rod stack touch happened
  /// ([touchedStackItemIndex] means nothing found).
  /// You can also have the touched x and y in the chart as a [FlSpot] using [spot] value,
  /// and you can have the local touch coordinates on the screen as a [Offset] using [offset] value.
  BarTouchedSpot(
    this.touchedBarGroup,
    this.touchedBarGroupIndex,
    this.touchedRodData,
    this.touchedRodDataIndex,
    this.touchedStackItem,
    this.touchedStackItemIndex,
    FlSpot spot,
    Offset offset,
  ) : super(spot, offset);

  /// The [BarChartGroupData] of the touched rod.
  final BarChartGroupData touchedBarGroup;

  /// The index of [touchedBarGroup] in [BarChartData.barGroups].
  final int touchedBarGroupIndex;

  /// The touched [BarChartRodData].
  final BarChartRodData touchedRodData;

  /// The index of [touchedRodData] in [BarChartGroupData.barRods].
  final int touchedRodDataIndex;

  /// The touched [BarChartRodStackItem] (in a stacked bar chart), null if
  /// no stack item is touched.
  final BarChartRodStackItem? touchedStackItem;

  /// The index of [touchedStackItem] in [BarChartRodData.rodStackItems],
  /// -1 if no stack item is touched.
  final int touchedStackItemIndex;

  /// Used for equality check, see [Equatable].
  @override
  List<Object?> get props => [
        touchedBarGroup,
        touchedBarGroupIndex,
        touchedRodData,
        touchedRodDataIndex,
        touchedStackItem,
        touchedStackItemIndex,
        spot,
        offset,
      ];
}

/// It is the input of the [GetSpotRangeErrorPainter] callback in
/// the [BarChartData.errorIndicatorData]
///
/// As you see, we have some properties that are related to each individual
/// rod (the object we show the error range on top of it).
/// For example,
/// [group] is the group that the rod belongs to,
/// [groupIndex] is the index of the group,
/// [rod] is the rod that the error range belongs to,
/// [barRodIndex] is the index of the rod in the group.
class BarChartSpotErrorRangeCallbackInput
    extends FlSpotErrorRangeCallbackInput {
  BarChartSpotErrorRangeCallbackInput({
    required this.group,
    required this.groupIndex,
    required this.rod,
    required this.barRodIndex,
  });

  // The group that the rod belongs to
  final BarChartGroupData group;

  // The index of the group that the rod belongs to
  final int groupIndex;

  // The rod that the error range belongs to
  final BarChartRodData rod;

  // The index of the rod in the group
  final int barRodIndex;

  @override
  List<Object?> get props => [
        group,
        groupIndex,
        rod,
        barRodIndex,
      ];
}

/// Label configuration for a bar chart rod.
class BarChartRodLabel extends FlLabel {
  const BarChartRodLabel({
    super.show,
    super.text,
    super.style,
    super.angle,
    super.textDirection,
    this.offset = const Offset(0, 8),
  });

  /// Offset from the rod tip to position the label.
  /// [Offset.dx] shifts horizontally, [Offset.dy] shifts vertically.
  final Offset offset;

  /// Lerps a [BarChartRodLabel] based on [t] value.
  static BarChartRodLabel lerpBarChartRodLabel(
    BarChartRodLabel a,
    BarChartRodLabel b,
    double t,
  ) {
    return BarChartRodLabel(
      show: b.show,
      text: b.text,
      style: TextStyle.lerp(a.style, b.style, t),
      angle: lerpDouble(a.angle, b.angle, t)!,
      textDirection: b.textDirection,
      offset: Offset.lerp(a.offset, b.offset, t)!,
    );
  }

  @override
  BarChartRodLabel copyWith({
    bool? show,
    String? text,
    TextStyle? style,
    double? angle,
    TextDirection? textDirection,
    Offset? offset,
  }) =>
      BarChartRodLabel(
        show: show ?? this.show,
        text: text ?? this.text,
        style: style ?? this.style,
        angle: angle ?? this.angle,
        textDirection: textDirection ?? this.textDirection,
        offset: offset ?? this.offset,
      );

  @override
  List<Object?> get props => [show, text, style, angle, textDirection, offset];
}

/// It lerps a [BarChartData] to another [BarChartData] (handles animation for updating values)
class BarChartDataTween extends Tween<BarChartData> {
  BarChartDataTween({required BarChartData begin, required BarChartData end})
      : super(begin: begin, end: end);

  /// Lerps a [BarChartData] based on [t] value, check [Tween.lerp].
  @override
  BarChartData lerp(double t) => begin!.lerp(begin!, end!, t);
}
