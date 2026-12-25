# CombinedAxisChart

### How to use
```dart
CombinedAxisChart(
  CombinedAxisChartData(
    charts: [
      BarChartData(
        // read about it in the BarChartData section
      ),
      LineChartData(
        // read about it in the LineChartData section
      ),
    ],
  ),
  duration: Duration(milliseconds: 150), // Optional
  curve: Curves.linear, // Optional
);
```

It draws a [BarChart](bar_chart.md), [LineChart](line_chart.md), [ScatterChart](scatter_chart.md) and [CandlestickChart](candlestick_chart.md) on top of each other, with the same axes. The first chart is at the bottom.

- Each bar group is at its `x`, like the spots of the other charts. The bottom and top titles are below and above the bar groups, unless you set [SideTitles.interval](base_chart.md#sidetitles).
- Every chart gets the touch events, so each one calls its own `touchCallback` and shows its own tooltip. If the tooltips are too close to each other, move one of them, for example with `LineTouchTooltipData.showOnTopOfTheChartBoxArea`.
- All of the charts use the same y axis.

### Implicit Animations
When you change the chart's state, it animates to the new state internally (using [implicit animations](https://flutter.dev/docs/development/ui/animations/implicit-animations)). You can control the animation [duration](https://api.flutter.dev/flutter/dart-core/Duration-class.html) and [curve](https://api.flutter.dev/flutter/animation/Curves-class.html) using optional `duration` and `curve` properties, respectively.

### CombinedAxisChartData
<!-- api:CombinedAxisChartData -->
|Property|Type|Default|Description|
|:-------|:---|:------|:----------|
|charts|`List<AxisChartData>?`|`const []`|The charts to draw, from the bottom to the top. You can use [`BarChartData`](bar_chart.md#barchartdata), [`LineChartData`](line_chart.md#linechartdata), [`ScatterChartData`](scatter_chart.md#scatterchartdata) and [`CandlestickChartData`](candlestick_chart.md#candlestickchartdata).|
|titlesData|`FlTitlesData?`|`const FlTitlesData(topTitles: AxisTitles())`|Holds data to draw the titles around the chart, see [`FlTitlesData`](base_chart.md#fltitlesdata).|
|gridData|`FlGridData?`|`const FlGridData()`|Holds data to draw the grid lines behind the chart, see [`FlGridData`](base_chart.md#flgriddata).|
|borderData|`FlBorderData?`|`FlBorderData()`|Holds data to draw the border around the chart, see [`FlBorderData`](base_chart.md#flborderdata).|
|rangeAnnotations|`RangeAnnotations?`|`const RangeAnnotations()`|Highlights some horizontal or vertical ranges behind the chart, see [`RangeAnnotations`](base_chart.md#rangeannotations).|
|extraLinesData|`ExtraLinesData?`|`const ExtraLinesData()`|Extra horizontal or vertical lines to draw on the chart, see [`ExtraLinesData`](base_chart.md#extralinesdata) (the bar chart only draws the horizontal ones).|
|minX|`double?`||Minimum x value of the chart. If you don't provide it, it is calculated from the chart's data (providing it is more performant).|
|maxX|`double?`||Maximum x value of the chart. If you don't provide it, it is calculated from the chart's data (providing it is more performant).|
|baselineX|`double?`|`0`|The x value that the vertical grid lines and the titles are aligned to, they are drawn at every `baselineX + n * interval`.|
|minY|`double?`||Minimum y value of the chart. If you don't provide it, it is calculated from the chart's data (providing it is more performant).|
|maxY|`double?`||Maximum y value of the chart. If you don't provide it, it is calculated from the chart's data (providing it is more performant).|
|baselineY|`double?`|`0`|The y value that the horizontal grid lines and the titles are aligned to, they are drawn at every `baselineY + n * interval`.|
|clipData|`FlClipData?`|`const FlClipData.none()`|Clips the chart to its border (prevents drawing outside of the border), see [`FlClipData`](https://pub.dev/documentation/fl_chart/latest/fl_chart/FlClipData-class.html).|
|backgroundColor|`Color?`|`Colors.transparent`|A background color which is drawn behind the chart.|
|rotationQuarterTurns|`int`|`0`|Rotates the chart 90 degrees (clockwise) in every quarter turn. It works like the [`RotatedBox`](https://api.flutter.dev/flutter/widgets/RotatedBox-class.html) widget.|
<!-- /api -->

### some samples
----
##### Sample 1 ([Source Code](/example/lib/presentation/samples/combined/combined_chart_sample1.dart))
