import 'package:fl_chart/fl_chart.dart';
import 'package:fl_chart/src/chart/base/base_chart/base_chart_painter.dart';
import 'package:fl_chart/src/chart/base/base_chart/render_base_chart.dart';
import 'package:fl_chart/src/chart/combined_axis_chart/combined_axis_chart_helper.dart';
import 'package:fl_chart/src/chart/combined_axis_chart/combined_axis_chart_painter.dart';
import 'package:fl_chart/src/utils/canvas_wrapper.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

// coverage:ignore-start

/// Low level CombinedAxisChart Widget, its [children] are the charts.
class CombinedAxisChartLeaf extends MultiChildRenderObjectWidget {
  const CombinedAxisChartLeaf({
    super.key,
    required this.data,
    required this.targetData,
    required this.canBeScaled,
    required this.chartVirtualRect,
    required super.children,
  });

  final CombinedAxisChartData data;
  final CombinedAxisChartData targetData;
  final Rect? chartVirtualRect;
  final bool canBeScaled;

  @override
  RenderCombinedAxisChart createRenderObject(BuildContext context) =>
      RenderCombinedAxisChart(
        context,
        data,
        targetData,
        MediaQuery.of(context).textScaler,
        chartVirtualRect,
        canBeScaled: canBeScaled,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderCombinedAxisChart renderObject,
  ) {
    renderObject
      ..data = data
      ..targetData = targetData
      ..textScaler = MediaQuery.of(context).textScaler
      ..buildContext = context
      ..chartVirtualRect = chartVirtualRect
      ..canBeScaled = canBeScaled;
  }
}
// coverage:ignore-end

class CombinedAxisChartParentData
    extends ContainerBoxParentData<RenderBaseChart> {}

class _LongPressTouchData extends FlTouchData<BaseTouchResponse> {
  const _LongPressTouchData(Duration? longPressDuration)
      : super(true, null, null, longPressDuration);
}

/// Renders our CombinedAxisChart.
///
/// Only one of some overlapping charts can win a gesture, so this one handles
/// the gestures and passes the events to all of the charts.
class RenderCombinedAxisChart extends RenderBaseChart<BaseTouchResponse>
    with
        ContainerRenderObjectMixin<RenderBaseChart,
            CombinedAxisChartParentData>,
        RenderBoxContainerDefaultsMixin<RenderBaseChart,
            CombinedAxisChartParentData> {
  RenderCombinedAxisChart(
    BuildContext context,
    CombinedAxisChartData data,
    CombinedAxisChartData targetData,
    TextScaler textScaler,
    Rect? chartVirtualRect, {
    required super.canBeScaled,
  })  : _data = data,
        _targetData = targetData,
        _textScaler = textScaler,
        _chartVirtualRect = chartVirtualRect,
        super(
          _LongPressTouchData(
            CombinedAxisChartHelper().findLongPressDuration(targetData.charts),
          ),
          context,
        );

  CombinedAxisChartData get data => _data;
  CombinedAxisChartData _data;
  set data(CombinedAxisChartData value) {
    if (_data == value) return;
    _data = value;
    markNeedsPaint();
  }

  CombinedAxisChartData get targetData => _targetData;
  CombinedAxisChartData _targetData;
  set targetData(CombinedAxisChartData value) {
    if (_targetData == value) return;
    _targetData = value;
    markNeedsPaint();
  }

  TextScaler get textScaler => _textScaler;
  TextScaler _textScaler;
  set textScaler(TextScaler value) {
    if (_textScaler == value) return;
    _textScaler = value;
    markNeedsPaint();
  }

  Rect? get chartVirtualRect => _chartVirtualRect;
  Rect? _chartVirtualRect;
  set chartVirtualRect(Rect? value) {
    if (_chartVirtualRect == value) return;
    _chartVirtualRect = value;
    markNeedsPaint();
  }

  @visibleForTesting
  CombinedAxisChartPainter painter = CombinedAxisChartPainter();

  PaintHolder<CombinedAxisChartData> get paintHolder =>
      PaintHolder(data, targetData, textScaler, chartVirtualRect);

  /// The charts, from the bottom to the top.
  List<RenderBaseChart> get charts => getChildrenAsList();

  @override
  void setupParentData(RenderBaseChart child) {
    if (child.parentData is! CombinedAxisChartParentData) {
      child.parentData = CombinedAxisChartParentData();
    }
    child.tooltipsPaintedByParent = true;
  }

  @override
  void performLayout() {
    super.performLayout();
    for (final chart in charts) {
      chart.layout(BoxConstraints.tight(size));
    }
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    void paintShared(
      PaintingContext context,
      void Function(
        BuildContext context,
        CanvasWrapper canvasWrapper,
        PaintHolder<CombinedAxisChartData> holder,
      ) paint,
    ) {
      final canvas = context.canvas
        ..save()
        ..translate(offset.dx, offset.dy);
      paint(buildContext, CanvasWrapper(canvas, size), paintHolder);
      canvas.restore();
    }

    void paintCharts(PaintingContext context, Offset offset) {
      paintShared(context, painter.paint);
      defaultPaint(context, offset);
      paintShared(context, painter.paintForeground);
    }

    final clip = data.clipData;
    if (clip.any && chartVirtualRect == null) {
      final chartRect = data.borderData.show
          ? (data.borderData.border.dimensions / 2)
              .resolve(null)
              .deflateRect(Offset.zero & size)
          : Offset.zero & size;
      context.pushClipRect(
        needsCompositing,
        offset,
        // A clip with an infinite side has no effect
        Rect.fromLTRB(
          clip.left ? chartRect.left : Rect.largest.left,
          clip.top ? chartRect.top : Rect.largest.top,
          clip.right ? chartRect.right : Rect.largest.right,
          clip.bottom ? chartRect.bottom : Rect.largest.bottom,
        ),
        paintCharts,
      );
    } else {
      paintCharts(context, offset);
    }

    for (final chart in charts) {
      chart.paintTooltips(context, offset);
    }
  }

  /// The charts that get the touch events.
  List<RenderBaseChart> get _touchableCharts => [
        for (final chart in charts)
          if (chart.hasTouchListener && chart.hitTestSelf(Offset.zero)) chart,
      ];

  @override
  bool get hasTouchListener => _touchableCharts.isNotEmpty;

  @override
  bool hitTestSelf(Offset position) =>
      charts.any((chart) => chart.hitTestSelf(position));

  @override
  void notifyTouchEvent(FlTouchEvent event) {
    for (final chart in _touchableCharts) {
      chart.notifyTouchEvent(event);
    }
  }

  @override
  MouseCursor get cursor =>
      _touchableCharts.reversed.map((chart) => chart.cursor).firstWhere(
            (cursor) => cursor != MouseCursor.defer,
            orElse: () => MouseCursor.defer,
          );

  @override
  BaseTouchResponse getResponseAtLocation(Offset localPosition) =>
      throw UnsupportedError('Each chart has its own response');
}
