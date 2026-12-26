import 'package:fl_chart/fl_chart.dart';
import 'package:fl_chart/src/chart/base/axis_chart/axis_chart_painter.dart';
import 'package:fl_chart/src/chart/base/base_chart/base_chart_painter.dart';
import 'package:fl_chart/src/utils/canvas_wrapper.dart';
import 'package:flutter/widgets.dart';

/// Paints what the charts of a [CombinedAxisChart] share, it can be used in a [CustomPainter]
class CombinedAxisChartPainter extends AxisChartPainter<CombinedAxisChartData> {
  /// Paints everything that is behind the charts.
  @override
  void paint(
    BuildContext context,
    CanvasWrapper canvasWrapper,
    PaintHolder<CombinedAxisChartData> holder,
  ) {
    _clipToChart(canvasWrapper, holder);
    super.paint(context, canvasWrapper, holder);
    if (!holder.data.extraLinesData.extraLinesOnTop) {
      drawExtraLines(context, canvasWrapper, holder);
    }
    canvasWrapper.restore();
  }

  /// Paints everything that is in front of the charts.
  void paintForeground(
    BuildContext context,
    CanvasWrapper canvasWrapper,
    PaintHolder<CombinedAxisChartData> holder,
  ) {
    _clipToChart(canvasWrapper, holder);
    if (holder.data.extraLinesData.extraLinesOnTop) {
      drawExtraLines(context, canvasWrapper, holder);
    }
    canvasWrapper.restore();
  }

  void _clipToChart(
    CanvasWrapper canvasWrapper,
    PaintHolder<CombinedAxisChartData> holder,
  ) {
    canvasWrapper.save();
    if (holder.chartVirtualRect != null) {
      canvasWrapper.clipRect(Offset.zero & canvasWrapper.size);
    }
  }
}
