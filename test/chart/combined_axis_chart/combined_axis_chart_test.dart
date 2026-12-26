import 'dart:ui' as ui;

import 'package:fl_chart/fl_chart.dart';
import 'package:fl_chart/src/chart/combined_axis_chart/combined_axis_chart_renderer.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

const _red = Color(0xFFFF0000);
const _blue = Color(0xFF0000FF);
const _green = Color(0xFF00FF00);
const _halfGreen = Color(0x8000FF00);
const _halfGreenOnWhite = Color(0xFF7FFF7F);
const _white = Color(0xFFFFFFFF);

void main() {
  const chartKey = Key('chart');

  BarChartData bars(
    List<int> groupsX, {
    double toY = 2,
    BarTouchData touchData = const BarTouchData(enabled: false),
  }) =>
      BarChartData(
        barTouchData: touchData,
        barGroups: [
          for (final (i, x) in groupsX.indexed)
            BarChartGroupData(
              x: x,
              barRods: [
                BarChartRodData(
                  toY: toY,
                  color: _red,
                  width: 10 + 4.0 * i,
                  borderRadius: BorderRadius.zero,
                ),
              ],
            ),
        ],
      );

  LineChartData dots(
    List<int> spotsX, {
    double y = 8,
    LineTouchData touchData = const LineTouchData(enabled: false),
  }) =>
      LineChartData(
        lineTouchData: touchData,
        lineBarsData: [
          LineChartBarData(
            barWidth: 0,
            spots: [for (final x in spotsX) FlSpot(x.toDouble(), y)],
            dotData: FlDotData(
              getDotPainter: (_, __, ___, ____) =>
                  FlDotCirclePainter(radius: 4, color: _blue),
            ),
          ),
        ],
      );

  ScatterChartData scatter(List<int> spotsX, {ScatterTouchData? touchData}) =>
      ScatterChartData(
        scatterTouchData: touchData,
        scatterSpots: [
          for (final x in spotsX)
            ScatterSpot(
              x.toDouble(),
              8,
              dotPainter: FlDotCirclePainter(radius: 4, color: _blue),
            ),
        ],
      );

  CandlestickChartData candles(
    List<int> spotsX, {
    CandlestickTouchData? touchData,
  }) =>
      CandlestickChartData(
        candlestickTouchData: touchData,
        candlestickSpots: [
          for (final x in spotsX)
            CandlestickSpot(
              x: x.toDouble(),
              open: 7,
              high: 9,
              low: 6,
              close: 8,
            ),
        ],
        candlestickPainter: DefaultCandlestickPainter(
          candlestickStyleProvider: (_, __) => const CandlestickStyle(
            lineColor: _blue,
            lineWidth: 2,
            bodyStrokeColor: _blue,
            bodyStrokeWidth: 0,
            bodyFillColor: _blue,
            bodyWidth: 8,
            bodyRadius: 0,
          ),
        ),
      );

  Future<void> pumpChart(
    WidgetTester tester,
    CombinedAxisChartData data, {
    FlTransformationConfig transformationConfig =
        const FlTransformationConfig(),
    Duration duration = const Duration(milliseconds: 150),
    Curve curve = Curves.linear,
    VoidCallback? onTap,
    bool settle = true,
  }) async {
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: RepaintBoundary(
            child: ColoredBox(
              color: _white,
              child: Padding(
                padding: const EdgeInsets.all(50),
                child: SizedBox(
                  width: 300,
                  height: 200,
                  child: GestureDetector(
                    onTap: onTap,
                    child: CombinedAxisChart(
                      data,
                      chartRendererKey: chartKey,
                      transformationConfig: transformationConfig,
                      duration: duration,
                      curve: curve,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    if (settle) {
      await tester.pumpAndSettle();
    }
  }

  CombinedAxisChartData onlyCharts(
    List<AxisChartData> charts, {
    double? minX,
    double? maxX,
    FlClipData? clipData,
    int rotationQuarterTurns = 0,
  }) =>
      CombinedAxisChartData(
        charts: charts,
        minX: minX,
        maxX: maxX,
        minY: 0,
        maxY: 10,
        clipData: clipData,
        rotationQuarterTurns: rotationQuarterTurns,
        titlesData: const FlTitlesData(show: false),
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
      );

  /// The areas with the [color], split along the x axis of the chart.
  Future<List<Rect>> areasOf(
    WidgetTester tester,
    Color color, {
    bool rotated = false,
  }) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find
          .ancestor(
            of: find.byType(CombinedAxisChart),
            matching: find.byType(RepaintBoundary),
          )
          .first,
    );
    final (bytes, width, height) = (await tester.runAsync(() async {
      final image = await boundary.toImage();
      final bytes = await image.toByteData(
        format: ui.ImageByteFormat.rawStraightRgba,
      );
      return (bytes!, image.width, image.height);
    }))!;
    final rgba = color.toARGB32() << 8 & 0xFFFFFFFF | 0xFF;
    final (along, across) = rotated ? (height, width) : (width, height);
    final areas = <Rect>[];
    var isInArea = false;
    for (var i = 0; i < along; i++) {
      final wasInArea = isInArea;
      isInArea = false;
      for (var j = 0; j < across; j++) {
        final (x, y) = rotated ? (j, i) : (i, j);
        if (bytes.getUint32((y * width + x) * 4) != rgba) {
          continue;
        }
        final pixel = Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1);
        if (wasInArea || isInArea) {
          areas.last = areas.last.expandToInclude(pixel);
        } else {
          areas.add(pixel);
        }
        isInArea = true;
      }
    }
    return areas;
  }

  Future<void> expectAligned(
    WidgetTester tester,
    int count, {
    bool rotated = false,
  }) async {
    final bars = await areasOf(tester, _red, rotated: rotated);
    final dots = await areasOf(tester, _blue, rotated: rotated);
    expect(bars, hasLength(count));
    expect(dots, hasLength(count));
    for (final (i, bar) in bars.indexed) {
      expect(
        rotated ? bar.center.dy : bar.center.dx,
        moreOrLessEquals(
          rotated ? dots[i].center.dy : dots[i].center.dx,
          epsilon: 0.5,
        ),
      );
    }
  }

  Finder bottomTitles() => find.descendant(
        of: find.byWidgetPredicate(
          (widget) =>
              widget is SideTitleWidget &&
              widget.meta.axisSide == AxisSide.bottom,
        ),
        matching: find.byType(Text),
      );

  group('CombinedAxisChart draws bars and spots with the same x at one place',
      () {
    for (final groupsX in [
      [0, 1, 2, 3],
      [0, 1, 5],
      [-3, 4],
      [7],
    ]) {
      testWidgets('$groupsX', (tester) async {
        await pumpChart(tester, onlyCharts([bars(groupsX), dots(groupsX)]));
        await expectAligned(tester, groupsX.length);
      });
    }

    for (final (name, chart) in [
      ('a scatter chart', scatter([0, 1, 5])),
      ('a candlestick chart', candles([0, 1, 5])),
    ]) {
      testWidgets('in $name', (tester) async {
        await pumpChart(
          tester,
          onlyCharts([
            bars([0, 1, 5]),
            chart,
          ]),
        );
        await expectAligned(tester, 3);
      });
    }

    testWidgets('with a provided range', (tester) async {
      await pumpChart(
        tester,
        onlyCharts(
          [
            bars([0, 2]),
            dots([0, 2]),
          ],
          minX: -4,
          maxX: 3,
        ),
      );
      await expectAligned(tester, 2);
    });

    testWidgets('when the chart is rotated', (tester) async {
      await pumpChart(
        tester,
        onlyCharts(
          [
            bars([0, 1, 5]),
            dots([0, 1, 5]),
          ],
          rotationQuarterTurns: 1,
        ),
      );
      await expectAligned(tester, 3, rotated: true);
    });

    testWidgets('when the chart is scaled', (tester) async {
      final controller = TransformationController(
        Matrix4.identity()
          ..translateByDouble(-150, 0, 0, 1)
          ..scaleByDouble(2, 2, 2, 1),
      );
      addTearDown(controller.dispose);
      await pumpChart(
        tester,
        onlyCharts([
          bars([0, 1, 2, 3], toY: 6),
          dots([0, 1, 2, 3]),
        ]),
        transformationConfig: FlTransformationConfig(
          scaleAxis: FlScaleAxis.horizontal,
          transformationController: controller,
        ),
      );
      await expectAligned(tester, 2);
    });
  });

  testWidgets('CombinedAxisChart shows all of its charts', (tester) async {
    Future<(double, double, double, double)> axesOf(
      List<AxisChartData> charts,
    ) async {
      await pumpChart(tester, CombinedAxisChartData(charts: charts));
      final data = tester
          .renderObject<RenderCombinedAxisChart>(find.byKey(chartKey))
          .targetData;
      return (data.minX, data.maxX, data.minY, data.maxY);
    }

    final emptyCharts = [
      BarChartData(),
      LineChartData(),
      ScatterChartData(),
      CandlestickChartData(),
    ];
    final candle = CandlestickChartData(
      candlestickSpots: [
        CandlestickSpot(x: 4, open: 5, high: 11, low: 2, close: 6),
      ],
    );
    final spots = ScatterChartData(
      scatterSpots: [ScatterSpot(3, 1.5), ScatterSpot(7, 3)],
    );

    expect(await axesOf([...emptyCharts, candle, spots]), (3, 7, 1.5, 11));
    expect(
      await axesOf([
        ...emptyCharts,
        bars([1, 2], toY: 12),
        candle,
        dots([2, 6]),
      ]),
      (0.5, 6, 0, 12),
    );
    expect(
      await axesOf([
        spots,
        dots([2, 6]).copyWith(minX: -5, maxX: 9, minY: -1, maxY: 20),
      ]),
      (-5, 9, -1, 20),
    );
    expect(
      await axesOf([
        spots,
        bars([4]).copyWith(xRange: (-5, 9), minY: -1, maxY: 20),
      ]),
      (-5, 9, -1, 20),
    );
    expect(
      await axesOf([
        bars([1, 9]).copyWith(xRange: (0, 10)),
        bars([5]),
      ]),
      (0, 10, 0, 2),
    );
    expect(await axesOf(emptyCharts), (0, 0, 0, 0));
    expect(await axesOf([]), (0, 0, 0, 0));
  });

  testWidgets('CombinedAxisChart shows a title below each bar group',
      (tester) async {
    List<String> titles() => tester
        .widgetList<Text>(bottomTitles())
        .map((text) => text.data!)
        .toList();

    final charts = [
      bars([for (var x = 1; x <= 12; x++) x]),
      dots([1, 12]),
    ];
    await pumpChart(tester, CombinedAxisChartData(charts: charts));
    expect(titles(), [for (var x = 1; x <= 12; x++) '$x']);

    await pumpChart(
      tester,
      CombinedAxisChartData(
        charts: charts,
        titlesData: const FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: 4,
              minIncluded: false,
              maxIncluded: false,
            ),
          ),
        ),
      ),
    );
    expect(titles(), ['4', '8', '12']);

    await pumpChart(
      tester,
      CombinedAxisChartData(charts: charts, minX: 3, maxX: 6),
    );
    expect(titles(), ['3', '4', '5', '6']);

    await pumpChart(
      tester,
      CombinedAxisChartData(
        charts: charts,
        minX: 3,
        maxX: 6,
        titlesData: const FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              minIncluded: false,
              maxIncluded: false,
            ),
          ),
        ),
      ),
    );
    expect(titles(), ['4', '5']);
  });

  testWidgets('CombinedAxisChart shows the titles below the bars',
      (tester) async {
    await pumpChart(
      tester,
      CombinedAxisChartData(
        charts: [
          bars([0, 1, 5]),
          dots([-2, 7]),
        ],
      ),
    );

    final bounds = tester.getRect(find.byType(CombinedAxisChart));
    final barAreas = await areasOf(tester, _red);
    expect(barAreas, hasLength(3));
    for (final (i, bar) in barAreas.indexed) {
      expect(
        tester.getCenter(bottomTitles().at(i)).dx - bounds.left + 50,
        moreOrLessEquals(bar.center.dx, epsilon: 0.5),
      );
    }
  });

  testWidgets('CombinedAxisChart draws the first chart at the bottom',
      (tester) async {
    final bar = bars([0], toY: 10);
    final dot = dots([0]);

    await pumpChart(tester, onlyCharts([bar, dot]));
    expect(await areasOf(tester, _blue), hasLength(1));

    await pumpChart(tester, onlyCharts([dot, bar]));
    expect(await areasOf(tester, _blue), isEmpty);
  });

  group('CombinedAxisChart touches', () {
    late List<String> events;

    setUp(() => events = []);

    CombinedAxisChartData touchable({MouseCursor? barCursor}) => onlyCharts([
          bars(
            [0, 1, 2],
            toY: 4,
            touchData: BarTouchData(
              touchCallback: (event, response) => events.add(
                'bar ${event.runtimeType} ${response?.spot?.touchedBarGroup.x} '
                '${response?.touchChartCoordinate.dx.toStringAsFixed(1)}',
              ),
              mouseCursorResolver:
                  barCursor == null ? null : (_, __) => barCursor,
              touchTooltipData: BarTouchTooltipData(
                getTooltipColor: (_) => _halfGreen,
              ),
            ),
          ),
          dots(
            [0, 1, 2],
            y: 5.5,
            touchData: LineTouchData(
              touchCallback: (event, response) => events.add(
                'line ${event.runtimeType} ${response?.lineBarSpots?.single.x.toInt()} '
                '${response?.touchChartCoordinate.dx.toStringAsFixed(1)}',
              ),
              touchTooltipData: LineTouchTooltipData(
                getTooltipItems: (spots) => [for (final _ in spots) null],
              ),
            ),
          ),
        ]);

    Offset inChart(WidgetTester tester, double x, double y) =>
        tester.getRect(find.byKey(chartKey)).topLeft + Offset(x, y);

    testWidgets('reach every chart', (tester) async {
      await pumpChart(tester, touchable());

      await tester.tapAt(inChart(tester, 150, 150));
      await tester.pumpAndSettle();
      expect(
        events,
        containsAllInOrder(
          ['bar FlTapUpEvent 1 1.0', 'line FlTapUpEvent 1 1.0'],
        ),
      );

      events.clear();
      await tester.longPressAt(inChart(tester, 50, 150));
      await tester.pumpAndSettle();
      expect(
        events,
        containsAllInOrder(
          ['bar FlLongPressStart 0 0.0', 'line FlLongPressStart 0 0.0'],
        ),
      );

      events.clear();
      await tester.dragFrom(inChart(tester, 50, 150), const Offset(200, 0));
      await tester.pumpAndSettle();
      expect(events, contains(startsWith('bar FlPanUpdateEvent')));
      expect(events, contains(startsWith('line FlPanUpdateEvent')));
    });

    testWidgets('do not reach a chart that disables them', (tester) async {
      final data = touchable();
      final line = data.charts.last as LineChartData;
      await pumpChart(
        tester,
        data.copyWith(
          charts: [
            data.charts.first,
            line.copyWith(
              lineTouchData: LineTouchData(
                enabled: false,
                touchCallback: line.lineTouchData.touchCallback,
              ),
            ),
          ],
        ),
      );

      await tester.tapAt(inChart(tester, 150, 150));
      await tester.pumpAndSettle();
      expect(events, contains('bar FlTapUpEvent 1 1.0'));
      expect(events, isNot(contains(startsWith('line'))));
    });

    testWidgets('reach the parent if no chart uses them', (tester) async {
      var taps = 0;
      Future<void> tapChart(BarTouchData touchData) async {
        await pumpChart(
          tester,
          onlyCharts([
            bars([0], touchData: touchData),
            dots(
              [0],
              touchData: LineTouchData(
                enabled: false,
                touchCallback: (_, __) {},
              ),
            ),
          ]),
          onTap: () => taps++,
        );
        await tester.tapAt(inChart(tester, 150, 150));
        await tester.pumpAndSettle();
      }

      await tapChart(const BarTouchData(handleBuiltInTouches: false));
      expect(taps, 1);
      await tapChart(const BarTouchData());
      expect(taps, 1);
    });

    testWidgets('do not stay on another chart when a chart is removed',
        (tester) async {
      LineChartData line(int count) => LineChartData(
            lineTouchData: LineTouchData(
              touchTooltipData: LineTouchTooltipData(
                getTooltipColor: (_) => _halfGreen,
              ),
            ),
            lineBarsData: [
              LineChartBarData(
                spots: [
                  for (var x = 0; x < count; x++) FlSpot(x.toDouble(), 5),
                ],
              ),
            ],
          );

      await pumpChart(tester, onlyCharts([line(5), line(2)]));
      final gesture = await tester.startGesture(inChart(tester, 299, 100));
      await tester.pump(kLongPressTimeout);
      await tester.pumpAndSettle();
      expect(await areasOf(tester, _halfGreenOnWhite), isNotEmpty);

      await pumpChart(tester, onlyCharts([line(2)]));
      expect(tester.takeException(), isNull);
      expect(await areasOf(tester, _halfGreenOnWhite), isEmpty);
      await gesture.up();
    });

    testWidgets('reach a scatter chart and a candlestick chart',
        (tester) async {
      await pumpChart(
        tester,
        onlyCharts([
          bars([0, 1, 2]),
          candles(
            [0, 1, 2],
            touchData: CandlestickTouchData(
              touchCallback: (event, response) => events.add(
                'candle ${event.runtimeType} ${response?.touchedSpot?.spotIndex}',
              ),
            ),
          ),
          scatter(
            [0, 1, 2],
            touchData: ScatterTouchData(
              touchCallback: (event, response) => events.add(
                'spot ${event.runtimeType} ${response?.touchedSpot?.spotIndex}',
              ),
            ),
          ),
        ]),
      );

      await tester.tapAt(inChart(tester, 250, 40));
      await tester.pumpAndSettle();
      expect(
        events,
        containsAllInOrder(['candle FlTapUpEvent 2', 'spot FlTapUpEvent 2']),
      );
    });

    testWidgets('reach every chart when it is scaled', (tester) async {
      final controller = TransformationController(
        Matrix4.identity()
          ..translateByDouble(-300, 0, 0, 1)
          ..scaleByDouble(2, 2, 2, 1),
      );
      addTearDown(controller.dispose);
      await pumpChart(
        tester,
        touchable(),
        transformationConfig: FlTransformationConfig(
          scaleAxis: FlScaleAxis.horizontal,
          transformationController: controller,
        ),
      );

      await tester.tapAt(inChart(tester, 200, 150));
      await tester.pumpAndSettle();
      expect(
        events,
        containsAllInOrder(
          ['bar FlTapUpEvent 2 2.0', 'line FlTapUpEvent 2 2.0'],
        ),
      );
    });

    testWidgets('show the tooltip in front of the charts above it',
        (tester) async {
      await pumpChart(tester, touchable());
      expect(await areasOf(tester, _blue), hasLength(3));

      final gesture = await tester.startGesture(inChart(tester, 150, 150));
      await tester.pump(kLongPressTimeout);
      await tester.pumpAndSettle();
      expect(await areasOf(tester, _halfGreenOnWhite), isNotEmpty);
      expect(await areasOf(tester, _blue), hasLength(2));

      await gesture.up();
      await tester.pumpAndSettle();
      expect(await areasOf(tester, _halfGreenOnWhite), isEmpty);
      expect(await areasOf(tester, _blue), hasLength(3));
    });

    testWidgets('show a horizontal tooltip in a rotated chart', (tester) async {
      await pumpChart(
        tester,
        touchable().copyWith(rotationQuarterTurns: 1),
      );

      final gesture = await tester.startGesture(inChart(tester, 50, 100));
      await tester.pump(kLongPressTimeout);
      await tester.pumpAndSettle();
      final tooltip = await areasOf(tester, _halfGreenOnWhite);
      expect(tooltip, isNotEmpty);
      final box = tooltip.reduce((a, b) => a.expandToInclude(b));
      expect(box.width, greaterThan(box.height));
      await gesture.up();
    });

    testWidgets('show a larger tooltip when the text size of the system grows',
        (tester) async {
      Future<Rect> tooltip() async => (await areasOf(tester, _halfGreenOnWhite))
          .reduce((a, b) => a.expandToInclude(b));
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpChart(tester, touchable());

      final gesture = await tester.startGesture(inChart(tester, 150, 150));
      await tester.pump(kLongPressTimeout);
      await tester.pumpAndSettle();
      final before = await tooltip();
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await tester.pumpAndSettle();
      expect((await tooltip()).width, greaterThan(before.width * 1.5));
      await gesture.up();
    });

    testWidgets('use the long press duration of a chart', (tester) async {
      final data = touchable();
      final line = data.charts.last as LineChartData;
      await pumpChart(
        tester,
        data.copyWith(
          charts: [
            scatter(
              [0],
              touchData: ScatterTouchData(
                enabled: false,
                longPressDuration: const Duration(seconds: 9),
              ),
            ),
            data.charts.first,
            line.copyWith(
              lineTouchData: LineTouchData(
                touchCallback: line.lineTouchData.touchCallback,
                longPressDuration: const Duration(seconds: 2),
              ),
            ),
          ],
        ),
      );

      final gesture = await tester.startGesture(inChart(tester, 150, 150));
      await tester.pump(const Duration(seconds: 1));
      expect(events, isNot(contains(contains('LongPressStart'))));
      await tester.pump(const Duration(seconds: 1));
      expect(events, contains(startsWith('bar FlLongPressStart')));
      expect(events, contains(startsWith('line FlLongPressStart')));
      await gesture.up();
    });

    testWidgets('use the mouse cursor of a chart', (tester) async {
      await pumpChart(tester, touchable(barCursor: SystemMouseCursors.click));

      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: Offset.zero);
      addTearDown(mouse.removePointer);
      await mouse.moveTo(inChart(tester, 150, 150));
      await tester.pumpAndSettle();
      expect(events, contains('bar FlPointerHoverEvent 1 1.0'));
      expect(events, contains('line FlPointerHoverEvent 1 1.0'));
      await mouse.moveBy(const Offset(1, 0));
      await tester.pumpAndSettle();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.click,
      );

      final line = touchable().charts.last;
      await pumpChart(
        tester,
        onlyCharts([
          bars([0, 1, 2]),
          line,
        ]),
      );
      await mouse.moveBy(const Offset(1, 0));
      await tester.pumpAndSettle();
      expect(
        RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1),
        SystemMouseCursors.basic,
      );
    });
  });

  testWidgets('CombinedAxisChart clips the charts to the provided sides',
      (tester) async {
    Future<Rect> pumpBar(FlClipData clipData) async {
      final chart = onlyCharts(
        [
          bars([0]),
        ],
        minX: 0,
        maxX: 1,
      );
      await pumpChart(tester, chart.copyWith(clipData: clipData));
      return (await areasOf(tester, _red)).single;
    }

    final bar = await pumpBar(const FlClipData.none());
    expect((bar.left, bar.right), (45, 55));
    expect(await pumpBar(const FlClipData.vertical()), bar);
    final clippedBar = await pumpBar(const FlClipData.horizontal());
    expect((clippedBar.left, clippedBar.right), (50, 55));
  });

  group('CombinedAxisChart clips like a chart clips itself:', () {
    final charts = <String, AxisChartData Function(FlClipData clipData)>{
      'line chart': (clipData) => dots([0, 1]).copyWith(clipData: clipData),
      'scatter chart': (clipData) =>
          scatter([0, 1]).copyWith(clipData: clipData),
      'candlestick chart': (clipData) =>
          candles([0, 1]).copyWith(clipData: clipData),
    };
    for (final MapEntry(key: name, value: chart) in charts.entries) {
      testWidgets(name, (tester) async {
        Future<List<Rect>> pump({
          FlClipData outer = const FlClipData.none(),
          FlClipData inner = const FlClipData.none(),
        }) async {
          await pumpChart(
            tester,
            onlyCharts(
              [
                chart(inner),
              ],
              clipData: outer,
            ).copyWith(
              borderData: FlBorderData(border: Border.all(width: 4)),
            ),
          );
          return await areasOf(tester, _blue);
        }

        final clippedByChart = await pump(inner: const FlClipData.all());
        expect(clippedByChart, hasLength(2));
        expect(clippedByChart, isNot(await pump()));
        expect(await pump(outer: const FlClipData.all()), clippedByChart);
      });
    }
  });

  testWidgets('CombinedAxisChart clips a scaled chart only at its size',
      (tester) async {
    final controller = TransformationController(
      Matrix4.diagonal3Values(2, 1, 1),
    );
    addTearDown(controller.dispose);
    Future<Rect> pumpDot(FlClipData clipData) async {
      await pumpChart(
        tester,
        onlyCharts(
          [
            dots([0, 1]),
          ],
          clipData: clipData,
        ).copyWith(
          borderData: FlBorderData(border: Border.all(width: 6)),
        ),
        transformationConfig: FlTransformationConfig(
          scaleAxis: FlScaleAxis.horizontal,
          transformationController: controller,
        ),
      );
      return (await areasOf(tester, _blue)).single;
    }

    expect(
      await pumpDot(const FlClipData.all()),
      await pumpDot(const FlClipData.none()),
    );
  });

  testWidgets('CombinedAxisChart scales its lines together with the charts',
      (tester) async {
    final controller = TransformationController();
    addTearDown(controller.dispose);
    await pumpChart(
      tester,
      onlyCharts([
        bars([0, 1, 2], toY: 6),
      ]).copyWith(
        extraLinesData: ExtraLinesData(
          extraLinesOnTop: false,
          verticalLines: [VerticalLine(x: 1, color: _green, strokeWidth: 4)],
        ),
      ),
      transformationConfig: FlTransformationConfig(
        scaleAxis: FlScaleAxis.horizontal,
        transformationController: controller,
      ),
    );
    Future<double> expectLineAtBar() async {
      final line = (await areasOf(tester, _green)).single.center.dx;
      final bars = await areasOf(tester, _red);
      expect(
        bars.map((bar) => bar.center.dx),
        contains(moreOrLessEquals(line, epsilon: 1)),
      );
      return line;
    }

    final before = await expectLineAtBar();
    controller.value = Matrix4.diagonal3Values(1.5, 1, 1);
    await tester.pumpAndSettle();
    expect(await expectLineAtBar(), greaterThan(before + 50));
  });

  testWidgets('CombinedAxisChart clips the range annotations', (tester) async {
    Future<Rect> pumpRange(FlClipData clipData) async {
      await pumpChart(
        tester,
        onlyCharts(
          [
            dots([0]),
          ],
          minX: 0,
          maxX: 10,
          clipData: clipData,
        ).copyWith(
          rangeAnnotations: RangeAnnotations(
            verticalRangeAnnotations: [
              VerticalRangeAnnotation(x1: -1, x2: 5, color: _green),
            ],
          ),
        ),
      );
      return (await areasOf(tester, _green)).single;
    }

    expect((await pumpRange(const FlClipData.none())).left, 20);
    expect((await pumpRange(const FlClipData.all())).left, 50);
  });

  testWidgets('CombinedAxisChart draws nothing for an empty chart',
      (tester) async {
    Future<List<Rect>> pumpZoomed(List<AxisChartData> charts) async {
      final controller = TransformationController(
        Matrix4.identity()..scaleByDouble(2, 2, 2, 1),
      );
      addTearDown(controller.dispose);
      await pumpChart(
        tester,
        onlyCharts(charts),
        transformationConfig: FlTransformationConfig(
          scaleAxis: FlScaleAxis.horizontal,
          transformationController: controller,
        ),
      );
      return await areasOf(tester, _blue);
    }

    final spots = await pumpZoomed([
      dots([0, 1, 5]),
    ]);
    expect(spots, isNotEmpty);
    expect(
      await pumpZoomed([
        BarChartData(),
        LineChartData(),
        ScatterChartData(),
        CandlestickChartData(),
        dots([0, 1, 5]),
      ]),
      spots,
    );
  });

  testWidgets('CombinedAxisChart draws one background, grid and extra lines',
      (tester) async {
    const line = FlLine(color: _blue, strokeWidth: 4);
    final frame = LineChartData(
      backgroundColor: _green,
      gridData: FlGridData(
        getDrawingHorizontalLine: (_) => line,
        getDrawingVerticalLine: (_) => line,
      ),
      rangeAnnotations: RangeAnnotations(
        verticalRangeAnnotations: [
          VerticalRangeAnnotation(x1: 0, x2: 1, color: _green),
        ],
      ),
    );
    await pumpChart(
      tester,
      onlyCharts([
        frame,
        BarChartData(
          backgroundColor: _green,
          gridData: frame.gridData,
          rangeAnnotations: frame.rangeAnnotations,
          barGroups: bars([0]).barGroups,
        ),
        ScatterChartData(
          backgroundColor: _green,
          gridData: frame.gridData,
          scatterSpots: [ScatterSpot(0, 1)],
        ),
        CandlestickChartData(
          backgroundColor: _green,
          gridData: frame.gridData,
          rangeAnnotations: frame.rangeAnnotations,
          candlestickSpots: [
            CandlestickSpot(x: 0, open: 7, high: 9, low: 6, close: 8),
          ],
        ),
      ]),
    );
    expect(await areasOf(tester, _green), isEmpty);
    expect(await areasOf(tester, _blue), isEmpty);

    await pumpChart(
      tester,
      onlyCharts([
        bars([0]),
      ]).copyWith(
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: 5,
          getDrawingHorizontalLine: (_) => line,
        ),
        rangeAnnotations: RangeAnnotations(
          verticalRangeAnnotations: [
            VerticalRangeAnnotation(x1: 0, x2: 0.5, color: _green),
          ],
        ),
      ),
    );
    final range = (await areasOf(tester, _green)).single;
    expect((range.right, range.top, range.bottom), (350, 50, 250));
    expect((await areasOf(tester, _blue)).single.center.dy, 150);

    for (final onTop in [true, false]) {
      await pumpChart(
        tester,
        onlyCharts([
          bars([0]),
        ]).copyWith(
          backgroundColor: _green,
          extraLinesData: ExtraLinesData(
            extraLinesOnTop: onTop,
            horizontalLines: [HorizontalLine(y: 1, color: _blue)],
          ),
        ),
      );
      final background = await areasOf(tester, _green);
      expect((background.first.left, background.last.right), (50, 350));
      expect(await areasOf(tester, _blue), hasLength(onTop ? 1 : 2));
    }
  });

  testWidgets('CombinedAxisChart animates all charts to the new range together',
      (tester) async {
    CombinedAxisChartData data(double minX, double maxX) => onlyCharts(
          [
            bars([0, 1]),
            dots([0, 1]),
          ],
          minX: minX,
          maxX: maxX,
        );

    await pumpChart(tester, data(-1, 2));
    await pumpChart(tester, data(-4, 5), settle: false);
    await tester.pump(const Duration(milliseconds: 75));
    await expectAligned(tester, 2);
    expect(tester.hasRunningAnimations, isTrue);
    await tester.pumpAndSettle();
    await expectAligned(tester, 2);
  });

  testWidgets('CombinedAxisChart does not animate without a change',
      (tester) async {
    final data = onlyCharts([
      dots([0, 1]),
    ]);
    await pumpChart(tester, data);
    await pumpChart(tester, data, settle: false);
    expect(tester.hasRunningAnimations, isFalse);
  });

  testWidgets('CombinedAxisChart animates its lines together with the charts',
      (tester) async {
    CombinedAxisChartData data(
      double minX,
      double maxX, {
      bool withDots = false,
    }) =>
        onlyCharts(
          [
            bars([0]),
            if (withDots) dots([0]),
          ],
          minX: minX,
          maxX: maxX,
        ).copyWith(
          extraLinesData: ExtraLinesData(
            extraLinesOnTop: false,
            verticalLines: [VerticalLine(x: 0, color: _green, strokeWidth: 4)],
          ),
        );
    Future<double> expectLineAtBar() async {
      final bar = (await areasOf(tester, _red)).single;
      final line = (await areasOf(tester, _green)).single;
      expect(line.center.dx, moreOrLessEquals(bar.center.dx, epsilon: 1));
      return bar.center.dx;
    }

    await pumpChart(tester, data(-1, 9));
    final first = await expectLineAtBar();
    await pumpChart(
      tester,
      data(-9, 1),
      duration: const Duration(seconds: 1),
      curve: Curves.easeIn,
      settle: false,
    );
    await tester.pump(const Duration(milliseconds: 500));
    final middle = await expectLineAtBar();
    await tester.pumpAndSettle();
    expect(middle, inExclusiveRange(first, await expectLineAtBar()));

    for (final withDots in [false, true]) {
      await pumpChart(
        tester,
        data(-1, 9, withDots: withDots),
        duration: const Duration(seconds: 1),
        settle: false,
      );
      await tester.pump(const Duration(milliseconds: 500));
      await expectLineAtBar();
      expect(tester.hasRunningAnimations, !withDots);
    }
  });
}
