import 'dart:typed_data';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

const _red = Color(0xFFFF0000);
const _blue = Color(0xFF0000FF);
const _green = Color(0xFF00FF00);
const _yellow = Color(0xFFFFFF00);
const _transparent = Color(0x00000000);

const _overflowSpots = [
  FlSpot(-2, 12),
  FlSpot(12, 12),
  FlSpot(12, -2),
  FlSpot(-2, -2),
  FlSpot(-2, 12),
];

LineChartData _data({
  FlClipData clip = const FlClipData.all(),
  List<FlSpot> spots = const [],
  double barWidth = 4,
  Color lineColor = _blue,
  List<int> indicators = const [],
  Border? border,
}) =>
    LineChartData(
      minX: 0,
      maxX: 10,
      minY: 0,
      maxY: 10,
      clipData: clip,
      borderData: FlBorderData(
        border: border ?? Border.all(color: _red, width: 10),
      ),
      gridData: const FlGridData(show: false),
      titlesData: const FlTitlesData(show: false),
      lineTouchData: LineTouchData(
        enabled: false,
        getTouchedSpotIndicator: (bar, indexes) => [
          for (final _ in indexes)
            TouchedSpotIndicatorData(
              const FlLine(color: _transparent, strokeWidth: 0),
              FlDotData(
                getDotPainter: (spot, percent, bar, index) =>
                    FlDotCirclePainter(
                  radius: 6,
                  color: _green,
                  strokeWidth: 0,
                ),
              ),
            ),
        ],
      ),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          color: lineColor,
          barWidth: barWidth,
          showingIndicators: indicators,
          dotData: const FlDotData(show: false),
        ),
      ],
    );

List<(int, int)> _column(int x, int fromY, int toY) =>
    [for (var y = fromY; y <= toY; y++) (x, y)];

List<(int, int)> _row(int y, int fromX, int toX) =>
    [for (var x = fromX; x <= toX; x++) (x, y)];

void main() {
  group('clipData (#983)', () {
    Future<ByteData> render(
      WidgetTester tester,
      LineChartData data, {
      bool zoom = false,
    }) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: RepaintBoundary(
              key: key,
              child: Container(
                color: const Color(0xFFFFFFFF),
                width: 300,
                height: 300,
                padding: const EdgeInsets.all(50),
                child: LineChart(
                  data,
                  duration: Duration.zero,
                  transformationConfig: zoom
                      ? FlTransformationConfig(
                          scaleAxis: FlScaleAxis.free,
                          transformationController: TransformationController(
                            Matrix4.diagonal3Values(2, 2, 1),
                          ),
                        )
                      : const FlTransformationConfig(),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final boundary =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      return (await tester.runAsync(() async {
        final image = await boundary.toImage();
        return (await image.toByteData())!;
      }))!;
    }

    Color px(ByteData bd, int x, int y) {
      final o = (y * 300 + x) * 4;
      return Color.fromARGB(
        bd.getUint8(o + 3),
        bd.getUint8(o),
        bd.getUint8(o + 1),
        bd.getUint8(o + 2),
      );
    }

    void expectPixels(
      ByteData bd,
      List<(int, int)> points,
      Matcher matcher,
      String reason,
    ) {
      for (final (x, y) in points) {
        expect(px(bd, x, y), matcher, reason: '$reason at ($x, $y)');
      }
    }

    testWidgets('clipData.all keeps the part of an edge line inside the plot',
        (tester) async {
      for (final clip in const [FlClipData.all(), FlClipData.none()]) {
        final bd = await render(
          tester,
          _data(
            clip: clip,
            spots: const [
              FlSpot(0, 10),
              FlSpot(10, 10),
              FlSpot(10, 0),
              FlSpot.zero,
              FlSpot(0, 10),
            ],
          ),
        );
        final name = clip.any ? 'all' : 'none';
        expectPixels(
          bd,
          [
            (150, 60),
            (150, 61),
            (150, 238),
            (150, 239),
            (60, 150),
            (61, 150),
            (238, 150),
            (239, 150),
          ],
          equals(_blue),
          '$name, inside the plot',
        );
        if (clip.any) {
          expectPixels(
            bd,
            [
              ..._column(150, 50, 59),
              ..._column(150, 240, 249),
              ..._row(150, 50, 59),
              ..._row(150, 240, 249),
            ],
            isNot(_blue),
            '$name, on the border',
          );
        }
      }
    });

    testWidgets(
        'clipData.all lets the background and the fills reach the border',
        (tester) async {
      final transparentLine = _data(
        spots: const [FlSpot(0, 5), FlSpot(10, 5)],
        lineColor: _transparent,
      ).copyWith(backgroundColor: _yellow);
      final backgroundPoints = [
        ..._row(100, 60, 64),
        ..._row(100, 235, 239),
        ..._column(150, 60, 64),
      ];

      for (final (name, data) in [
        ('with a line', transparentLine),
        ('without lines', transparentLine.copyWith(lineBarsData: [])),
      ]) {
        expectPixels(
          await render(tester, data),
          backgroundPoints,
          equals(_yellow),
          'background $name',
        );
      }

      final belowBar = transparentLine.copyWith(
        lineBarsData: [
          transparentLine.lineBarsData.first.copyWith(
            belowBarData: BarAreaData(show: true, color: _green),
          ),
        ],
      );
      expectPixels(
        await render(tester, belowBar),
        [..._column(150, 235, 239), ..._row(200, 60, 64)],
        equals(_green),
        'belowBarData',
      );
    });

    testWidgets(
        'clipData.all clips at the canvas edge whatever the border looks like',
        (tester) async {
      for (final (name, border, firstY) in [
        (
          'transparent',
          Border.all(color: _transparent, width: 10),
          50,
        ),
        (
          'strokeAlignCenter',
          Border.all(
            color: _red,
            width: 10,
            strokeAlign: BorderSide.strokeAlignCenter,
          ),
          55,
        ),
        (
          'strokeAlignOutside',
          Border.all(
            color: _red,
            width: 10,
            strokeAlign: BorderSide.strokeAlignOutside,
          ),
          50,
        ),
      ]) {
        final bd = await render(
          tester,
          _data(
            spots: const [FlSpot(0, 10), FlSpot(10, 10)],
            border: border,
          ),
        );
        expectPixels(
          bd,
          [(150, firstY), (150, firstY + 1)],
          equals(_blue),
          name,
        );
      }
    });

    testWidgets('clipData.all still clips what is beyond the range',
        (tester) async {
      final bd = await render(tester, _data(spots: _overflowSpots));
      expectPixels(
        bd,
        [
          ..._column(150, 0, 59),
          ..._column(150, 240, 299),
          ..._row(150, 0, 59),
          ..._row(150, 240, 299),
        ],
        isNot(_blue),
        'all',
      );
    });

    testWidgets('each FlClipData clips only its enabled sides', (tester) async {
      const clips = {
        'none': FlClipData.none(),
        'all': FlClipData.all(),
        'horizontal': FlClipData.horizontal(),
        'vertical': FlClipData.vertical(),
        'top': FlClipData(top: true, bottom: false, left: false, right: false),
        'bottom':
            FlClipData(top: false, bottom: true, left: false, right: false),
        'left': FlClipData(top: false, bottom: false, left: true, right: false),
        'right':
            FlClipData(top: false, bottom: false, left: false, right: true),
        'no right':
            FlClipData(top: true, bottom: true, left: true, right: false),
      };
      for (final MapEntry(key: name, value: clip) in clips.entries) {
        final bd = await render(
          tester,
          _data(clip: clip, spots: _overflowSpots),
        );
        for (final (side, clipped, points) in [
          ('top', clip.top, _column(150, 22, 25)),
          ('bottom', clip.bottom, _column(150, 274, 277)),
          ('left', clip.left, _row(150, 22, 25)),
          ('right', clip.right, _row(150, 274, 277)),
        ]) {
          expectPixels(
            bd,
            points,
            clipped ? isNot(_blue) : equals(_blue),
            '$name, $side ${clipped ? 'clipped' : 'not clipped'}',
          );
        }
      }
    });

    testWidgets(
        'a clip on some sides clips like clipData.all on those sides when rotated',
        (tester) async {
      tester.view.physicalSize = const Size(700, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      const antiAliasTolerance = 64;
      final thickLine = _data(
        spots: const [FlSpot(2, 14), FlSpot(8, 14)],
        barWidth: 30,
      ).copyWith(backgroundColor: _yellow);
      final beyondTop = thickLine.copyWith(
        lineBarsData: [
          ...thickLine.lineBarsData,
          thickLine.lineBarsData.first.copyWith(
            spots: const [FlSpot(2, 6), FlSpot(8, 14)],
            barWidth: 4,
          ),
        ],
      );

      Future<ByteData> renderRotated(FlClipData clip, double scale) async {
        final key = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: RepaintBoundary(
                key: key,
                child: Container(
                  color: const Color(0xFFFFFFFF),
                  width: 700,
                  height: 700,
                  alignment: Alignment.center,
                  child: Transform.scale(
                    scale: scale,
                    child: Transform.rotate(
                      angle: 0.3,
                      child: SizedBox(
                        width: 300,
                        height: 300,
                        child: LineChart(
                          beyondTop.copyWith(clipData: clip),
                          duration: Duration.zero,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final boundary =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        return (await tester.runAsync(() async {
          final image = await boundary.toImage();
          return (await image.toByteData())!;
        }))!;
      }

      for (final scale in [1.0, 2.0]) {
        final all = await renderRotated(const FlClipData.all(), scale);
        final topOnly = await renderRotated(
          const FlClipData(top: true, bottom: false, left: false, right: false),
          scale,
        );
        var worstDelta = 0;
        var worstPixel = 0;
        for (var i = 0; i < all.lengthInBytes; i++) {
          final delta = (all.getUint8(i) - topOnly.getUint8(i)).abs();
          if (delta > worstDelta) {
            worstDelta = delta;
            worstPixel = i ~/ 4;
          }
        }
        expect(
          worstDelta,
          lessThanOrEqualTo(antiAliasTolerance),
          reason: 'scale $scale, worst channel delta at '
              '(${worstPixel % 700}, ${worstPixel ~/ 700})',
        );
      }
    });

    testWidgets(
        'a touched spot indicator on the edge is not clipped by clipData',
        (tester) async {
      final bd = await render(
        tester,
        _data(
          spots: const [FlSpot(0, 10), FlSpot(5, 10), FlSpot(10, 10)],
          barWidth: 0,
          indicators: const [1],
        ),
      );
      expectPixels(bd, _column(150, 55, 64), equals(_green), 'indicator');
    });

    testWidgets('a touched spot indicator stays inside the zoom clip',
        (tester) async {
      final bd = await render(
        tester,
        _data(
          spots: const [FlSpot(0, 10), FlSpot(2.5, 10), FlSpot(10, 10)],
          barWidth: 0,
          indicators: const [1],
        ),
        zoom: true,
      );
      expectPixels(bd, _column(150, 50, 59), equals(_red), 'border');
      expectPixels(bd, _column(150, 60, 64), equals(_green), 'indicator');
    });

    testWidgets(
        'a touched spot indicator beyond maxY is drawn outside the chart',
        (tester) async {
      final bd = await render(
        tester,
        _data(
          spots: const [FlSpot(0, 12), FlSpot(5, 12), FlSpot(10, 12)],
          barWidth: 0,
          indicators: const [1],
        ),
      );
      expectPixels(bd, _column(150, 19, 28), equals(_green), 'indicator');
    });
  });
}
