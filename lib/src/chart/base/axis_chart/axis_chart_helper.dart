import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:fl_chart/src/utils/utils.dart';
import 'package:flutter/widgets.dart';

class AxisChartHelper {
  factory AxisChartHelper() {
    return _singleton;
  }

  AxisChartHelper._internal();

  static final _singleton = AxisChartHelper._internal();

  static const double _roundingSlackPerMagnitude = 4 * 2.220446049250313e-16;

  /// Iterates over an axis from [min] to [max].
  ///
  /// [interval] determines each step
  ///
  /// If [minIncluded] is true, it starts from [min] value,
  /// otherwise it starts from [min] + [interval]
  ///
  /// If [maxIncluded] is true, it ends at [max] value,
  /// otherwise it ends at [max] - [interval]
  ///
  /// When [interval] is finite, [max] is within [interval] / 100000 of [min],
  /// [minIncluded] is true and [maxIncluded] is false, it yields only [min],
  /// unless [includeMinOnZeroRange] is false.
  ///
  /// When [visibleMin] and [visibleMax] (in axis values) are given, values
  /// more than two [interval]s plus a few ulps of the axis values outside of
  /// them are skipped; every yielded value equals the one yielded without
  /// them, and [min] and [max] are yielded as without them. It iterates the
  /// whole axis when they are not finite, when [max] is not greater than [min]
  /// or when [interval] is not a positive finite number.
  Iterable<double> iterateThroughAxis({
    required double min,
    bool minIncluded = true,
    required double max,
    bool maxIncluded = true,
    required double baseLine,
    required double interval,
    bool includeMinOnZeroRange = true,
    double? visibleMin,
    double? visibleMax,
  }) sync* {
    final initialValue = Utils()
        .getBestInitialIntervalValue(min, max, interval, baseline: baseLine);
    final firstPositionOverlapsWithMin = initialValue == min;

    // Values are computed as initialValue + index * interval instead of
    // accumulating `+= interval`, because accumulation drifts on large
    // values (e.g. epoch timestamps) and produces artifacts like
    // 1698797425.999999 right next to max.
    var index = !minIncluded && firstPositionOverlapsWithMin ? 1 : 0;

    final epsilon = interval / 100000;
    if (includeMinOnZeroRange &&
        minIncluded &&
        !maxIncluded &&
        interval.isFinite &&
        firstPositionOverlapsWithMin &&
        (max - min).abs() <= epsilon) {
      yield min;
      return;
    }
    if (minIncluded && !firstPositionOverlapsWithMin) {
      // Data minimum shall be included and is not yet covered
      yield min;
    }

    double? seekLimit;
    if (visibleMin != null &&
        visibleMax != null &&
        visibleMin.isFinite &&
        visibleMax.isFinite &&
        max - min > 0 &&
        interval.isFinite &&
        interval > 0) {
      final magnitude = [min, max, initialValue, visibleMin, visibleMax]
          .map((value) => value.abs())
          .reduce(math.max);
      final roundingSlack = magnitude * _roundingSlackPerMagnitude;
      final visibleStartIndex =
          ((visibleMin - roundingSlack - initialValue) / interval)
                  .floorToDouble() -
              1;
      if (visibleStartIndex.isFinite) {
        if (visibleStartIndex > index) {
          if (minIncluded && firstPositionOverlapsWithMin) {
            // Index 0 is min itself, and it is skipped below
            yield min;
          }
          index = visibleStartIndex.toInt();
        }
        seekLimit = visibleMax + roundingSlack + interval;
      }
    }

    var reachedMax = false;
    while (true) {
      final axisSeek = initialValue + index * interval;
      final overshoot = axisSeek - max;
      if (overshoot > epsilon) {
        break;
      }
      if (overshoot.abs() <= epsilon) {
        // Landed on data maximum: snap to the exact max value
        if (maxIncluded) {
          yield max;
        }
        reachedMax = true;
        break;
      }
      if (seekLimit != null && axisSeek > seekLimit) {
        break;
      }
      yield axisSeek;
      index++;
    }
    if (maxIncluded && !reachedMax) {
      yield max;
    }
  }

  /// Calculate translate offset to keep [SideTitle] child
  /// placed inside its corresponding axis.
  /// The offset will translate the child to the closest edge inside
  /// of the corresponding axis bounding box
  Offset calcFitInsideOffset({
    required AxisSide axisSide,
    required double? childSize,
    required double parentAxisSize,
    required double axisPosition,
    required double distanceFromEdge,
  }) {
    if (childSize == null) return Offset.zero;

    // Find title alignment along its axis
    final axisMid = parentAxisSize / 2;
    final mainAxisAlignment = (axisPosition - axisMid).isNegative
        ? MainAxisAlignment.start
        : MainAxisAlignment.end;

    // Find if child widget overflowed outside the chart
    late bool isOverflowed;
    if (mainAxisAlignment == MainAxisAlignment.start) {
      isOverflowed = (axisPosition - (childSize / 2)).isNegative;
    } else {
      isOverflowed = (axisPosition + (childSize / 2)) > parentAxisSize;
    }

    if (!isOverflowed) return Offset.zero;

    // Calc offset if child overflowed
    late double offset;
    if (mainAxisAlignment == MainAxisAlignment.start) {
      offset = (childSize / 2) - axisPosition + distanceFromEdge;
    } else {
      offset =
          -(childSize / 2) + (parentAxisSize - axisPosition) - distanceFromEdge;
    }

    return switch (axisSide) {
      AxisSide.left || AxisSide.right => Offset(0, offset),
      AxisSide.top || AxisSide.bottom => Offset(offset, 0),
    };
  }
}
