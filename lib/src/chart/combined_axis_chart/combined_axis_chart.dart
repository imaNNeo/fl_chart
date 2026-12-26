import 'package:fl_chart/fl_chart.dart';
import 'package:fl_chart/src/chart/base/axis_chart/axis_chart_scaffold_widget.dart';
import 'package:fl_chart/src/chart/combined_axis_chart/combined_axis_chart_helper.dart';
import 'package:fl_chart/src/chart/combined_axis_chart/combined_axis_chart_renderer.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Renders some axis-based charts (such as a bar chart and a line chart) on top
/// of each other as a widget, using provided [CombinedAxisChartData].
class CombinedAxisChart extends ImplicitlyAnimatedWidget {
  /// [data] determines how the [CombinedAxisChart] should be look like,
  /// when you make any change in the [CombinedAxisChartData], it updates
  /// new values with animation, and duration is [duration].
  /// also you can change the [curve]
  /// which default is [Curves.linear].
  const CombinedAxisChart(
    this.data, {
    this.chartRendererKey,
    super.key,
    super.duration = const Duration(milliseconds: 150),
    super.curve = Curves.linear,
    this.transformationConfig = const FlTransformationConfig(),
  });

  /// Determines how the [CombinedAxisChart] should be look like.
  final CombinedAxisChartData data;

  /// {@macro fl_chart.AxisChartScaffoldWidget.transformationConfig}
  final FlTransformationConfig transformationConfig;

  /// We pass this key to our renderers which are supposed to
  /// render the chart itself (without anything around the chart).
  final Key? chartRendererKey;

  /// Creates a [_CombinedAxisChartState]
  @override
  _CombinedAxisChartState createState() => _CombinedAxisChartState();
}

class _CombinedAxisChartState
    extends AnimatedWidgetBaseState<CombinedAxisChart> {
  /// we handle under the hood animations (implicit animations) via this tween,
  /// it lerps between the old [CombinedAxisChartData] to the new one.
  CombinedAxisChartDataTween? _combinedAxisChartDataTween;

  final _combinedAxisChartHelper = CombinedAxisChartHelper();

  /// Changes when a chart is added, removed or replaced by another type. Then
  /// all of the charts start with a new state, so none of them gets the touched
  /// spot of another one.
  int _generation = 0;

  @override
  void didUpdateWidget(CombinedAxisChart oldWidget) {
    if (!listEquals(
      [for (final chart in oldWidget.data.charts) chart.runtimeType],
      [for (final chart in widget.data.charts) chart.runtimeType],
    )) {
      _generation++;
      _combinedAxisChartDataTween = null;
      controller.stop();
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  Widget build(BuildContext context) {
    final showingData = _getData();

    return AxisChartScaffoldWidget(
      data: showingData,
      transformationConfig: widget.transformationConfig,
      chartBuilder: (context, chartVirtualRect) => SharedAxisChartScaffold(
        chartVirtualRect: chartVirtualRect,
        child: CombinedAxisChartLeaf(
          data: _combinedAxisChartDataTween!.evaluate(animation),
          targetData: showingData,
          key: widget.chartRendererKey,
          chartVirtualRect: chartVirtualRect,
          canBeScaled:
              widget.transformationConfig.scaleAxis != FlScaleAxis.none,
          children: [
            for (final (i, chart) in showingData.charts.indexed)
              _buildChart(chart, ValueKey((_generation, i))),
          ],
        ),
      ),
    );
  }

  Widget _buildChart(AxisChartData data, Key key) => switch (data) {
        BarChartData() => BarChart(
            data,
            key: key,
            duration: widget.duration,
            curve: widget.curve,
          ),
        LineChartData() => LineChart(
            data,
            key: key,
            duration: widget.duration,
            curve: widget.curve,
          ),
        ScatterChartData() => ScatterChart(
            data,
            key: key,
            duration: widget.duration,
            curve: widget.curve,
          ),
        CandlestickChartData() => CandlestickChart(
            data,
            key: key,
            duration: widget.duration,
            curve: widget.curve,
          ),
        _ => throw UnsupportedError(
            'CombinedAxisChart can not draw a ${data.runtimeType}',
          ),
      };

  CombinedAxisChartData _getData() {
    var newData = widget.data;
    if (newData.minX.isNaN ||
        newData.maxX.isNaN ||
        newData.minY.isNaN ||
        newData.maxY.isNaN) {
      final (minX, maxX, minY, maxY) =
          _combinedAxisChartHelper.calculateMaxAxisValues(newData.charts);
      newData = newData.copyWith(
        minX: newData.minX.isNaN ? minX : newData.minX,
        maxX: newData.maxX.isNaN ? maxX : newData.maxX,
        minY: newData.minY.isNaN ? minY : newData.minY,
        maxY: newData.maxY.isNaN ? maxY : newData.maxY,
      );
    }
    return newData.copyWith(
      charts: [
        for (final chart in newData.charts)
          _combinedAxisChartHelper.shareAxes(chart, newData),
      ],
    );
  }

  @override
  void forEachTween(TweenVisitor<dynamic> visitor) {
    _combinedAxisChartDataTween = visitor(
      _combinedAxisChartDataTween,
      _getData(),
      (dynamic value) => CombinedAxisChartDataTween(
        begin: value as CombinedAxisChartData,
        end: value,
      ),
    ) as CombinedAxisChartDataTween?;
  }
}
