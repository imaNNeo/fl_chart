import 'dart:math' as math;
import 'dart:ui' as ui show Gradient;
import 'dart:ui';

import 'package:fl_chart/fl_chart.dart';
import 'package:fl_chart/src/chart/base/base_chart/base_chart_painter.dart';
import 'package:fl_chart/src/chart/line_chart/line_chart_helper.dart';
import 'package:fl_chart/src/chart/line_chart/line_chart_painter.dart';
import 'package:fl_chart/src/extensions/path_extension.dart';
import 'package:fl_chart/src/utils/canvas_wrapper.dart';
import 'package:fl_chart/src/utils/utils.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../data_pool.dart';
import 'line_chart_painter_test.mocks.dart';

@GenerateMocks([Canvas, CanvasWrapper, BuildContext, Utils, LineChartPainter])
@GenerateNiceMocks([MockSpec<LinearGradient>()])
void main() {
  group('paint()', () {
    test('extra lines on top are drawn once, not once per line', () {
      const viewSize = Size(400, 400);
      LineChartBarData bar(double offset) => LineChartBarData(
            spots: List.generate(5, (i) => FlSpot(i.toDouble(), i + offset)),
          );
      for (final extraLinesOnTop in [true, false]) {
        final data = LineChartData(
          minX: 0,
          maxX: 4,
          minY: 0,
          maxY: 10,
          lineBarsData: [bar(0), bar(1), bar(2)],
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          extraLinesData: ExtraLinesData(
            horizontalLines: [HorizontalLine(y: 5)],
            extraLinesOnTop: extraLinesOnTop,
          ),
        );

        final mockCanvasWrapper = MockCanvasWrapper();
        when(mockCanvasWrapper.size).thenAnswer((_) => viewSize);
        when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());
        LineChartPainter().paint(
          MockBuildContext(),
          mockCanvasWrapper,
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling),
        );

        verify(mockCanvasWrapper.drawDashedLine(any, any, any, any)).called(1);
      }
    });

    test('leaves the canvas save count as it found it', () {
      const viewSize = Size(200, 200);
      const clips = {
        'all': FlClipData.all(),
        'none': FlClipData.none(),
        'top': FlClipData(top: true, bottom: false, left: false, right: false),
      };
      final unbalanced = <String>[];
      for (final clip in clips.entries) {
        for (final empty in [true, false]) {
          for (final zoom in [false, true]) {
            final data = LineChartData(
              clipData: clip.value,
              minX: 0,
              maxX: 10,
              minY: 0,
              maxY: 10,
              gridData: const FlGridData(show: false),
              rangeAnnotations: RangeAnnotations(
                horizontalRangeAnnotations: [
                  HorizontalRangeAnnotation(y1: 0, y2: 15),
                ],
              ),
              lineBarsData: empty
                  ? []
                  : [
                      LineChartBarData(
                        spots: const [FlSpot.zero, FlSpot(10, 5)],
                      ),
                    ],
            );
            final recorder = PictureRecorder();
            final canvas = Canvas(recorder);
            final before = canvas.getSaveCount();
            LineChartPainter().paint(
              MockBuildContext(),
              CanvasWrapper(canvas, viewSize),
              PaintHolder<LineChartData>(
                data,
                data,
                TextScaler.noScaling,
                zoom ? Offset.zero & const Size(400, 400) : null,
              ),
            );
            final delta = canvas.getSaveCount() - before;
            if (delta != 0) {
              unbalanced
                  .add('clip=${clip.key} empty=$empty zoom=$zoom delta=$delta');
            }
            recorder.endRecording();
          }
        }
      }
      expect(unbalanced, isEmpty);
    });

    test('test 1', () {
      const viewSize = Size(400, 400);

      final bar1 = LineChartBarData(
        spots: const [
          FlSpot(0, 4),
          FlSpot(1, 3),
          FlSpot(2, 2),
          FlSpot(3, 1),
          FlSpot(4, 0),
        ],
        showingIndicators: [
          0,
          2,
          3,
        ],
      );
      final bar2 = LineChartBarData(
        spots: const [
          FlSpot(0, 5),
          FlSpot(1, 3),
          FlSpot(2, 2),
          FlSpot(3, 5),
          FlSpot(4, 0),
        ],
      );

      final lineChartBarsData = <LineChartBarData>[bar1, bar2];
      final (minX, maxX, minY, maxY) = LineChartHelper().calculateMaxAxisValues(
        lineChartBarsData,
      );

      final data = LineChartData(
        minX: minX,
        maxX: maxX,
        minY: minY,
        maxY: maxY,
        lineBarsData: lineChartBarsData,
        clipData: const FlClipData.all(),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(y: 1),
          ],
          verticalLines: [
            VerticalLine(x: 4),
          ],
        ),
        betweenBarsData: [
          BetweenBarsData(fromIndex: 0, toIndex: 1),
        ],
        showingTooltipIndicators: [
          ShowingTooltipIndicators([
            LineBarSpot(bar1, 0, bar1.spots.first),
            LineBarSpot(bar2, 1, bar2.spots.first),
          ]),
        ],
        lineTouchData: LineTouchData(
          getTouchedSpotIndicator: (barData, spotIndexes) {
            return spotIndexes.asMap().entries.map((entry) {
              final i = entry.key;
              if (i == 0) {
                return null;
              }
              return const TouchedSpotIndicatorData(
                FlLine(color: MockData.color0),
                FlDotData(),
              );
            }).toList();
          },
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);

      final mockUtils = MockUtils();
      Utils.changeInstance(mockUtils);
      when(mockUtils.getThemeAwareTextStyle(any, any))
          .thenAnswer((realInvocation) => textStyle1);
      when(mockUtils.calculateRotationOffset(any, any))
          .thenAnswer((realInvocation) => Offset.zero);
      when(mockUtils.convertRadiusToSigma(any))
          .thenAnswer((realInvocation) => 4.0);
      when(mockUtils.getEfficientInterval(any, any))
          .thenAnswer((realInvocation) => 1.0);
      when(mockUtils.getBestInitialIntervalValue(any, any, any))
          .thenAnswer((realInvocation) => 1.0);

      final mockBuildContext = MockBuildContext();
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());
      lineChartPainter.paint(
        mockBuildContext,
        mockCanvasWrapper,
        holder,
      );

      verify(mockCanvasWrapper.clipRect(any)).called(3);
      verifyNever(mockCanvasWrapper.saveLayer(any, any));
      verify(mockCanvasWrapper.drawDot(any, any, any)).called(12);
      verify(mockCanvasWrapper.drawPath(any, any)).called(3);
    });

    test('paints full-height touch lines below both touched dots', () {
      const upperSpot = FlSpot(5, 8);
      const lowerSpot = FlSpot(5, 3);
      LineChartBarData bar(FlSpot spot, Color color) => LineChartBarData(
            spots: [FlSpot.zero, spot],
            color: color,
            showingIndicators: [1],
            dotData: const FlDotData(show: false),
          );
      final data = LineChartData(
        minX: 0,
        maxX: 10,
        minY: 0,
        maxY: 10,
        lineBarsData: [bar(upperSpot, Colors.blue), bar(lowerSpot, Colors.red)],
        lineTouchData: LineTouchData(
          getTouchLineEnd: (_, __) => double.infinity,
        ),
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
      );
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenReturn(const Size(100, 100));
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      LineChartPainter().paint(
        MockBuildContext(),
        mockCanvasWrapper,
        PaintHolder<LineChartData>(data, data, TextScaler.noScaling),
      );

      const lineStart = Offset(50, 100);
      const lineEnd = Offset(50, 0);
      verifyInOrder([
        mockCanvasWrapper.drawDashedLine(lineStart, lineEnd, any, any),
        mockCanvasWrapper.drawDashedLine(lineStart, lineEnd, any, any),
        mockCanvasWrapper.drawDot(any, upperSpot, any),
        mockCanvasWrapper.drawDot(any, lowerSpot, any),
      ]);
    });

    test('test 2', () {
      const viewSize = Size(400, 400);

      final bar1 = LineChartBarData(
        spots: const [
          FlSpot(0, 4),
          FlSpot(1, 3),
          FlSpot(2, 2),
          FlSpot(3, 1),
          FlSpot(4, 0),
        ],
      );
      final bar2 = LineChartBarData(
        spots: const [
          FlSpot(0, 2),
          FlSpot(1, 5),
          FlSpot(2, 1),
          FlSpot(3, 2),
          FlSpot(4, 3),
        ],
      );

      final lineChartBarsData = <LineChartBarData>[bar1, bar2];
      final (minX, maxX, minY, maxY) = LineChartHelper().calculateMaxAxisValues(
        lineChartBarsData,
      );

      final data = LineChartData(
        minX: minX,
        maxX: maxX,
        minY: minY,
        maxY: maxY,
        lineBarsData: lineChartBarsData,
        clipData: const FlClipData.all(),
        lineTouchData: LineTouchData(
          getTouchedSpotIndicator: (barData, spotIndexes) {
            return List.generate(
              spotIndexes.length + 1,
              (index) {
                return const TouchedSpotIndicatorData(
                  FlLine(color: MockData.color0),
                  FlDotData(),
                );
              },
            ).toList();
          },
        ),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(y: 1),
          ],
          verticalLines: [
            VerticalLine(x: 4),
          ],
          extraLinesOnTop: false,
        ),
        showingTooltipIndicators: [
          ShowingTooltipIndicators([
            LineBarSpot(bar1, 0, bar1.spots[0]),
            LineBarSpot(bar1, 0, bar1.spots[2]),
            LineBarSpot(bar2, 1, bar1.spots[2]),
            LineBarSpot(bar2, 1, bar1.spots[3]),
            LineBarSpot(bar2, 1, bar1.spots[4]),
          ]),
        ],
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);

      final mockUtils = MockUtils();
      Utils.changeInstance(mockUtils);
      when(mockUtils.getThemeAwareTextStyle(any, any))
          .thenAnswer((realInvocation) => textStyle1);
      when(mockUtils.calculateRotationOffset(any, any))
          .thenAnswer((realInvocation) => Offset.zero);
      when(mockUtils.convertRadiusToSigma(any))
          .thenAnswer((realInvocation) => 4.0);
      when(mockUtils.getEfficientInterval(any, any))
          .thenAnswer((realInvocation) => 1.0);
      when(mockUtils.getBestInitialIntervalValue(any, any, any))
          .thenAnswer((realInvocation) => 1.0);

      final mockBuildContext = MockBuildContext();
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      Object? exception;
      try {
        lineChartPainter.paint(
          mockBuildContext,
          mockCanvasWrapper,
          holder,
        );
      } catch (e) {
        exception = e;
      }
      expect(exception != null, true);
    });

    test('test 3 minY == maxY', () {
      const viewSize = Size(400, 400);

      final bar1 = LineChartBarData(
        spots: const [
          FlSpot(0, 4),
          FlSpot(1, 3),
          FlSpot(2, 2),
          FlSpot(3, 1),
          FlSpot(4, 0),
        ],
        showingIndicators: [
          0,
          2,
          3,
        ],
      );
      final bar2 = LineChartBarData(
        spots: const [
          FlSpot(0, 5),
          FlSpot(1, 3),
          FlSpot(2, 2),
          FlSpot(3, 5),
          FlSpot(4, 0),
        ],
      );

      final lineChartBarsData = <LineChartBarData>[bar1, bar2];
      final (minX, maxX, minY, maxY) = LineChartHelper().calculateMaxAxisValues(
        lineChartBarsData,
      );

      final data = LineChartData(
        minX: minX,
        maxX: maxX,
        minY: minY,
        maxY: minY,
        lineBarsData: lineChartBarsData,
        clipData: const FlClipData.all(),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(y: 1),
          ],
          verticalLines: [
            VerticalLine(x: 4),
          ],
        ),
        betweenBarsData: [
          BetweenBarsData(fromIndex: 0, toIndex: 1),
        ],
        showingTooltipIndicators: [
          ShowingTooltipIndicators([
            LineBarSpot(bar1, 0, bar1.spots.first),
            LineBarSpot(bar2, 1, bar2.spots.first),
          ]),
        ],
        lineTouchData: LineTouchData(
          getTouchedSpotIndicator: (barData, spotIndexes) {
            return spotIndexes.asMap().entries.map((entry) {
              final i = entry.key;
              if (i == 0) {
                return null;
              }
              return const TouchedSpotIndicatorData(
                FlLine(color: MockData.color0),
                FlDotData(),
              );
            }).toList();
          },
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);

      final mockUtils = MockUtils();
      Utils.changeInstance(mockUtils);
      when(mockUtils.getThemeAwareTextStyle(any, any))
          .thenAnswer((realInvocation) => textStyle1);
      when(mockUtils.calculateRotationOffset(any, any))
          .thenAnswer((realInvocation) => Offset.zero);
      when(mockUtils.convertRadiusToSigma(any))
          .thenAnswer((realInvocation) => 4.0);
      when(mockUtils.getEfficientInterval(any, any))
          .thenAnswer((realInvocation) => 1.0);
      when(mockUtils.getBestInitialIntervalValue(any, any, any))
          .thenAnswer((realInvocation) => 1.0);

      final mockBuildContext = MockBuildContext();
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());
      lineChartPainter.paint(
        mockBuildContext,
        mockCanvasWrapper,
        holder,
      );

      verify(mockCanvasWrapper.clipRect(any)).called(3);
      verifyNever(mockCanvasWrapper.saveLayer(any, any));
      verify(mockCanvasWrapper.drawDot(any, any, any)).called(12);
      verify(mockCanvasWrapper.drawPath(any, any)).called(3);
    });
  });

  group('clipToBorder()', () {
    test('test 1', () {
      const viewSize = Size(400, 400);

      final data = LineChartData();

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());
      lineChartPainter.clipToBorder(
        mockCanvasWrapper,
        holder,
      );

      final verifyResult = verify(mockCanvasWrapper.clipRect(captureAny));
      final rect = verifyResult.captured.single as Rect;
      verifyResult.called(1);
      // No side is clipped, so every boundary is left unbounded.
      expect(rect.left, double.negativeInfinity);
      expect(rect.top, double.negativeInfinity);
      expect(rect.right, double.infinity);
      expect(rect.bottom, double.infinity);
    });

    test('test 2', () {
      const viewSize = Size(400, 400);

      final data = LineChartData(
        titlesData: const FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 10),
          ),
          topTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 20),
          ),
          rightTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 30),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 40),
          ),
        ),
        borderData: FlBorderData(show: true, border: Border.all(width: 8)),
        clipData: const FlClipData(
          top: false,
          bottom: false,
          left: true,
          right: true,
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());
      lineChartPainter.clipToBorder(
        mockCanvasWrapper,
        holder,
      );

      final verifyResult = verify(mockCanvasWrapper.clipRect(captureAny));
      final rect = verifyResult.captured.single as Rect;
      verifyResult.called(1);
      // Only left and right are clipped; top and bottom stay unbounded.
      expect(rect.left, 4);
      expect(rect.top, double.negativeInfinity);
      expect(rect.right, 396);
      expect(rect.bottom, double.infinity);
    });

    test('test 3', () {
      const viewSize = Size(400, 400);

      final data = LineChartData(
        titlesData: const FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 10),
          ),
          topTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
            ),
          ),
          rightTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 30),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(showTitles: true, reservedSize: 40),
          ),
        ),
        borderData: FlBorderData(show: true, border: Border.all(width: 8)),
        clipData: const FlClipData(
          top: true,
          bottom: true,
          left: true,
          right: true,
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());
      lineChartPainter.clipToBorder(
        mockCanvasWrapper,
        holder,
      );

      final verifyResult = verify(mockCanvasWrapper.clipRect(captureAny));
      final rect = verifyResult.captured.single as Rect;
      verifyResult.called(1);
      expect(rect.left, 4);
      expect(rect.top, 4);
      expect(rect.right, 396);
      expect(rect.bottom, 396);
    });

    test('test 4 - enabling one side does not clip the others (#1262)', () {
      const viewSize = Size(400, 400);

      final data = LineChartData(
        borderData: FlBorderData(show: true, border: Border.all(width: 8)),
        clipData: const FlClipData(
          top: false,
          bottom: false,
          left: true,
          right: false,
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());
      lineChartPainter.clipToBorder(
        mockCanvasWrapper,
        holder,
      );

      final verifyResult = verify(mockCanvasWrapper.clipRect(captureAny));
      final rect = verifyResult.captured.single as Rect;
      verifyResult.called(1);
      // Only the left side is clipped; the other three stay unbounded.
      expect(rect.left, 4);
      expect(rect.top, double.negativeInfinity);
      expect(rect.right, double.infinity);
      expect(rect.bottom, double.infinity);
    });
  });

  group('drawBarLine()', () {
    test('test 1', () {
      const viewSize = Size(400, 400);

      final barData = LineChartBarData(
        spots: const [
          flSpot1,
          flSpot2,
          FlSpot(20, 11),
          FlSpot(11, 11),
        ],
      );

      final data = LineChartData(lineBarsData: [barData]);

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      lineChartPainter.drawBarLine(
        mockCanvasWrapper,
        barData,
        holder,
      );

      verify(mockCanvasWrapper.drawPath(any, any)).called(1);
    });

    test('test 2', () {
      const viewSize = Size(400, 400);

      final barData = LineChartBarData(
        spots: const [
          flSpot1,
          flSpot2,
          FlSpot.nullSpot,
          FlSpot(20, 11),
          FlSpot(11, 11),
        ],
      );

      final data = LineChartData(lineBarsData: [barData]);

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      lineChartPainter.drawBarLine(
        mockCanvasWrapper,
        barData,
        holder,
      );

      verify(mockCanvasWrapper.drawPath(any, any)).called(2);
    });

    test('test 3', () {
      const viewSize = Size(400, 400);

      final barData = LineChartBarData(
        spots: const [
          flSpot1,
          flSpot2,
          FlSpot(20, 11),
          FlSpot(11, 11),
        ],
      );

      final data = LineChartData(
        lineBarsData: [barData],
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      lineChartPainter.drawBarLine(
        mockCanvasWrapper,
        barData,
        holder,
      );

      final verificationResult =
          verify(mockCanvasWrapper.drawPath(any, captureAny));
      final paint = verificationResult.captured.single as Paint;
      verificationResult.called(1);
      expect(
        paint.color,
        isSameColorAs(barData.gradient?.colors.first ?? barData.color!),
      );
    });
  });

  group('drawBetweenBarsArea()', () {
    test('test 1', () {
      const viewSize = Size(400, 400);

      final barData = LineChartBarData(
        spots: const [
          flSpot1,
          flSpot2,
          FlSpot(20, 11),
          FlSpot(11, 11),
        ],
      );

      final barData2 = LineChartBarData(
        spots: const [
          flSpot2,
          flSpot1,
          FlSpot(20, 11),
          FlSpot(11, 11),
        ],
      );

      final betweenBarData = BetweenBarsData(
        fromIndex: 0,
        toIndex: 1,
        color: const Color(0xFFFF0000),
      );

      final data = LineChartData(
        lineBarsData: [
          barData,
          barData2,
        ],
        betweenBarsData: [
          betweenBarData,
        ],
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      lineChartPainter.drawBetweenBarsArea(
        mockCanvasWrapper,
        data,
        betweenBarData,
        holder,
      );

      final verifyResult = verifyInOrder([
        mockCanvasWrapper.save(),
        mockCanvasWrapper.clipRect(const Rect.fromLTWH(0, 0, 400, 400)),
        mockCanvasWrapper.drawPath(any, captureAny),
        mockCanvasWrapper.restore(),
      ]);
      verifyNever(mockCanvasWrapper.saveLayer(any, any));

      final paint = verifyResult[2].captured.first as Paint;
      expect(paint.shader, null);
      expect(paint.color, const Color(0xFFFF0000));
    });
  });

  group('drawDots()', () {
    test('skips the dots outside the canvas when zoomed in', () {
      const viewSize = Size(100, 100);
      final barData = LineChartBarData(
        spots: List.generate(11, (i) => FlSpot(i.toDouble(), 5)),
      );
      final data = LineChartData(
        minX: 0,
        maxX: 10,
        minY: 0,
        maxY: 10,
        lineBarsData: [barData],
      );
      // Zoomed 10x on the left end: x = 0 is at 0 px, x = 1 at 100 px,
      // x = 2 at 200 px, and so on.
      final holder = PaintHolder<LineChartData>(
        data,
        data,
        TextScaler.noScaling,
        const Rect.fromLTWH(0, 0, 1000, 100),
      );
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((_) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      LineChartPainter().drawDots(mockCanvasWrapper, barData, holder);

      final drawn = verify(
        mockCanvasWrapper.drawDot(any, captureAny, any),
      ).captured.cast<FlSpot>();
      expect(drawn.map((spot) => spot.x), [0, 1]);
    });

    test('test 1', () {
      const viewSize = Size(400, 400);

      final barData = LineChartBarData();

      final data = LineChartData(
        lineBarsData: [
          barData,
        ],
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      lineChartPainter.drawDots(
        mockCanvasWrapper,
        barData,
        holder,
      );

      verifyNever(mockCanvasWrapper.drawDot(any, any, any));
    });

    test('test 2', () {
      const viewSize = Size(400, 400);

      final barData = LineChartBarData(
        spots: const [FlSpot(1, 1)],
        dotData: const FlDotData(show: false),
      );

      final data = LineChartData(
        lineBarsData: [
          barData,
        ],
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      lineChartPainter.drawDots(
        mockCanvasWrapper,
        barData,
        holder,
      );

      verifyNever(mockCanvasWrapper.drawDot(any, any, any));
    });

    test('test 3', () {
      const viewSize = Size(400, 400);

      final barData = LineChartBarData(
        spots: const [
          FlSpot(1, 1),
          FlSpot(2, 2),
          FlSpot(3, 3),
          FlSpot(4, 4),
          FlSpot.nullSpot,
          FlSpot(5, 5),
        ],
      );

      final data = LineChartData(
        lineBarsData: [
          barData,
        ],
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      lineChartPainter.drawDots(
        mockCanvasWrapper,
        barData,
        holder,
      );

      verify(mockCanvasWrapper.drawDot(any, any, any)).called(5);
    });

    test('test 4', () {
      const viewSize = Size(100, 100);

      final barData = LineChartBarData(
        spots: const [
          FlSpot(1, 1),
          FlSpot(2, 2),
          FlSpot(3, 3),
          FlSpot(4, 4),
          FlSpot.nullSpot,
          FlSpot(5, 5),
        ],
      );

      final data = LineChartData(
        minX: 0,
        maxX: 10,
        minY: 0,
        maxY: 10,
        lineBarsData: [
          barData,
        ],
        titlesData: const FlTitlesData(show: false),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      lineChartPainter.drawDots(
        mockCanvasWrapper,
        barData,
        holder,
      );

      verifyInOrder([
        mockCanvasWrapper.drawDot(
          any,
          const FlSpot(1, 1),
          const Offset(10, 90),
        ),
        mockCanvasWrapper.drawDot(
          any,
          const FlSpot(2, 2),
          const Offset(20, 80),
        ),
        mockCanvasWrapper.drawDot(
          any,
          const FlSpot(3, 3),
          const Offset(30, 70),
        ),
        mockCanvasWrapper.drawDot(
          any,
          const FlSpot(4, 4),
          const Offset(40, 60),
        ),
        mockCanvasWrapper.drawDot(
          any,
          const FlSpot(5, 5),
          const Offset(50, 50),
        ),
      ]);
    });
  });

  group('drawErrorIndicatorData()', () {
    test('test - not showing error indicators', () {
      const viewSize = Size(400, 400);

      final barData = LineChartBarData(
        spots: [
          const FlSpot(
            1,
            1,
            xError: FlErrorRange(lowerBy: 1, upperBy: 1),
          ),
        ],
        errorIndicatorData: const FlErrorIndicatorData(
          show: false,
        ),
      );

      final data = LineChartData(
        lineBarsData: [
          barData,
        ],
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      lineChartPainter.drawErrorIndicatorData(
        mockCanvasWrapper,
        barData,
        holder,
      );

      verifyNever(
        mockCanvasWrapper.drawErrorIndicator(any, any, any, any, any),
      );
    });

    test('test 2 - showing error indicators with single call', () {
      const viewSize = Size(400, 400);

      final barData = LineChartBarData(
        spots: [
          const FlSpot(
            1,
            1,
            xError: FlErrorRange(lowerBy: 1, upperBy: 1),
          ),
        ],
      );

      final data = LineChartData(
        lineBarsData: [
          barData,
        ],
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      lineChartPainter.drawErrorIndicatorData(
        mockCanvasWrapper,
        barData,
        holder,
      );

      verify(
        mockCanvasWrapper.drawErrorIndicator(any, any, any, any, any),
      ).called(1);
    });

    test('test 3 - different values for different spots', () {
      const viewSize = Size(400, 400);

      final colors = [
        Colors.red,
        Colors.green,
        Colors.blue,
        Colors.yellow,
        Colors.purple,
      ];
      final spots = [
        const FlSpot(1, 1, xError: FlErrorRange.symmetric(1)),
        const FlSpot(2, 2, xError: FlErrorRange.symmetric(2)),
        const FlSpot(3, 3, xError: FlErrorRange.symmetric(3)),
        const FlSpot(4, 2, xError: FlErrorRange.symmetric(2)),
        const FlSpot(5, 1, xError: FlErrorRange.symmetric(1)),
      ];
      final barData = LineChartBarData(
        spots: spots,
        errorIndicatorData: FlErrorIndicatorData(
          painter: (input) => FlSimpleErrorPainter(
            lineColor: colors[input.spotIndex],
            lineWidth: input.spotIndex.toDouble(),
            capLength: 10,
            crossAlignment: input.spotIndex / spots.length,
            showErrorTexts: true,
            errorTextDirection: TextDirection.rtl,
            errorTextStyle: TextStyle(
              color: colors[input.spotIndex],
              fontSize: input.spot.y,
            ),
          ),
        ),
      );

      final data = LineChartData(
        lineBarsData: [
          barData,
        ],
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      lineChartPainter.drawErrorIndicatorData(
        mockCanvasWrapper,
        barData,
        holder,
      );

      final result = verify(
        mockCanvasWrapper.drawErrorIndicator(captureAny, any, any, any, any),
      )..called(5);
      for (var i = 0; i < result.captured.length; i++) {
        final captured = result.captured[i] as FlSimpleErrorPainter;
        expect(captured.lineColor, colors[i]);
        expect(captured.lineWidth, i.toDouble());
        expect(captured.capLength, 10);
        expect(captured.crossAlignment, i / spots.length);
        expect(captured.showErrorTexts, true);
        expect(captured.errorTextDirection, TextDirection.rtl);
        expect(captured.errorTextStyle.color, colors[i]);
        expect(captured.errorTextStyle.fontSize, spots[i].y);
      }
      verifyNever(mockCanvasWrapper.drawText(any, any, any));
    });

    test('test 4 - asymmetric yError maps lowerBy downward and upperBy upward',
        () {
      const viewSize = Size(400, 400);

      final barData = LineChartBarData(
        spots: [
          const FlSpot(
            5,
            5,
            yError: FlErrorRange(lowerBy: 1, upperBy: 3),
          ),
        ],
      );

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        lineBarsData: [barData],
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      lineChartPainter.drawErrorIndicatorData(
        mockCanvasWrapper,
        barData,
        holder,
      );

      final result = verify(
        mockCanvasWrapper.drawErrorIndicator(any, any, any, captureAny, any),
      )..called(1);
      final rect = result.captured[0] as Rect;
      // getPixelY(y) = 400 - (y/10)*400
      // spot y=5 -> pixel 200
      // upper bound y=8 -> pixel 80, relative top = 80 - 200 = -120
      // lower bound y=4 -> pixel 240, relative bottom = 240 - 200 = 40
      expect(rect.top, -120);
      expect(rect.bottom, 40);
    });
  });

  group('drawTouchedSpotsIndicator()', () {
    List<LineIndexDrawingInfo> getDrawingInfo(LineChartData data) {
      final lineIndexDrawingInfo = <LineIndexDrawingInfo>[];

      /// draw each line independently on the chart
      for (var i = 0; i < data.lineBarsData.length; i++) {
        final barData = data.lineBarsData[i];

        if (!barData.show) {
          continue;
        }

        final indicatorsData = data.lineTouchData
            .getTouchedSpotIndicator(barData, barData.showingIndicators);

        if (indicatorsData.length != barData.showingIndicators.length) {
          throw Exception(
            'indicatorsData and touchedSpotOffsets size should be same',
          );
        }

        for (var j = 0; j < barData.showingIndicators.length; j++) {
          final indicatorData = indicatorsData[j];
          final index = barData.showingIndicators[j];
          final spot = barData.spots[index];

          if (indicatorData == null) {
            continue;
          }
          lineIndexDrawingInfo.add(
            LineIndexDrawingInfo(barData, i, spot, index, indicatorData),
          );
        }
      }
      return lineIndexDrawingInfo;
    }

    test('test 1', () {
      const viewSize = Size(400, 400);

      final lineChartBarData = LineChartBarData();

      final data = LineChartData(
        lineBarsData: [lineChartBarData],
        showingTooltipIndicators: [],
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      lineChartPainter.drawTouchedSpotsIndicator(
        mockCanvasWrapper,
        getDrawingInfo(data),
        holder,
      );

      verifyNever(mockCanvasWrapper.drawPath(any, any));
    });

    test('test 2', () {
      const viewSize = Size(400, 400);

      const spot1 = FlSpot(1, 1);
      const spot2 = FlSpot(2, 2);
      const spot3 = FlSpot(3, 3);
      final lineChartBarData = LineChartBarData(
        spots: const [spot1, spot2, spot3],
        showingIndicators: [0, 1],
      );

      final data = LineChartData(
        lineBarsData: [lineChartBarData],
        lineTouchData: LineTouchData(
          getTouchedSpotIndicator: (barData, spotIndexes) {
            return spotIndexes.asMap().entries.map((e) {
              final index = e.key;
              final color = index == 0
                  ? const Color(0xFF00FF00)
                  : const Color(0xFF0000FF);
              final strokeWidth = index == 0 ? 8.0 : 12.0;
              return TouchedSpotIndicatorData(
                FlLine(color: color, strokeWidth: strokeWidth),
                const FlDotData(show: false),
              );
            }).toList();
          },
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final results = <Map<String, dynamic>>[];
      when(
        mockCanvasWrapper.drawDashedLine(
          captureAny,
          captureAny,
          captureAny,
          any,
        ),
      ).thenAnswer((inv) {
        results.add({
          'from': inv.positionalArguments[0] as Offset,
          'to': inv.positionalArguments[1] as Offset,
          'paint_color': (inv.positionalArguments[2] as Paint).color,
          'paint_stroke_width':
              (inv.positionalArguments[2] as Paint).strokeWidth,
        });
      });

      lineChartPainter.drawTouchedSpotsIndicator(
        mockCanvasWrapper,
        getDrawingInfo(data),
        holder,
      );

      expect(results.length, 2);

      expect(results[0]['paint_color'], const Color(0xFF0000FF));
      expect(results[0]['paint_stroke_width'], 12);

      expect(results[1]['paint_color'], const Color(0xFF00FF00));
      expect(results[1]['paint_stroke_width'], 8.0);
    });

    test('test 3', () {
      const viewSize = Size(400, 400);

      const spot1 = FlSpot(1, 1);
      const spot2 = FlSpot(2, 2);
      const spot3 = FlSpot(3, 3);
      final lineChartBarData = LineChartBarData(
        spots: const [spot1, spot2, spot3],
        showingIndicators: [0, 1],
      );

      final data = LineChartData(
        lineBarsData: [lineChartBarData],
        lineTouchData: LineTouchData(
          getTouchedSpotIndicator: (barData, spotIndexes) {
            return spotIndexes.asMap().entries.map((e) {
              final index = e.key;
              final color = index == 0
                  ? const Color(0xFF00FF00)
                  : const Color(0xFF0000FF);
              final strokeWidth = index == 0 ? 8.0 : 12.0;
              return TouchedSpotIndicatorData(
                FlLine(color: color, strokeWidth: strokeWidth),
                const FlDotData(),
              );
            }).toList();
          },
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final results = <Map<String, dynamic>>[];
      when(
        mockCanvasWrapper.drawDashedLine(
          captureAny,
          captureAny,
          captureAny,
          any,
        ),
      ).thenAnswer((inv) {
        results.add({
          'from': inv.positionalArguments[0] as Offset,
          'to': inv.positionalArguments[1] as Offset,
          'paint_color': (inv.positionalArguments[2] as Paint).color,
          'paint_stroke_width':
              (inv.positionalArguments[2] as Paint).strokeWidth,
        });
      });

      lineChartPainter.drawTouchedSpotsIndicator(
        mockCanvasWrapper,
        getDrawingInfo(data),
        holder,
      );

      expect(results.length, 2);

      expect(results[0]['paint_color'], const Color(0xFF0000FF));
      expect(results[0]['paint_stroke_width'], 12);

      expect(results[1]['paint_color'], const Color(0xFF00FF00));
      expect(results[1]['paint_stroke_width'], 8.0);

      verify(mockCanvasWrapper.drawDot(any, any, any)).called(2);
    });
  });

  group('generateBarPath()', () {
    test('test 1', () {
      const viewSize = Size(100, 100);

      final lineChartBarData = LineChartBarData(
        spots: const [
          FlSpot.zero,
          FlSpot(5, 5),
          FlSpot(10, 0),
        ],
      );

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        lineBarsData: [lineChartBarData],
        showingTooltipIndicators: [],
        titlesData: const FlTitlesData(show: false),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final path = lineChartPainter.generateBarPath(
        viewSize,
        lineChartBarData,
        lineChartBarData.spots,
        holder,
      );

      final iterator = path.computeMetrics().iterator;

      PathMetric? firstMetric;
      PathMetric? lastMetric;
      while (iterator.moveNext()) {
        firstMetric ??= iterator.current;
        lastMetric = iterator.current;
      }

      final tangent1 = firstMetric!.getTangentForOffset(firstMetric.length / 8);
      final degrees1 = tangent1!.angle * (180 / math.pi);
      expect(degrees1, 45.0);

      final tangent = lastMetric!.getTangentForOffset(
        (lastMetric.length / 8) * 7,
      );
      final degrees = tangent!.angle * (180 / math.pi);
      expect(degrees, -45.0);
    });

    test('test 2', () {
      const viewSize = Size(100, 100);

      final lineChartBarData = LineChartBarData(
        spots: const [
          FlSpot.zero,
          FlSpot(5, 5),
          FlSpot(10, 0),
        ],
        isStepLineChart: true,
      );

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        lineBarsData: [lineChartBarData],
        showingTooltipIndicators: [],
        titlesData: const FlTitlesData(show: false),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final path = lineChartPainter.generateBarPath(
        viewSize,
        lineChartBarData,
        lineChartBarData.spots,
        holder,
      );

      final iterator = path.computeMetrics().iterator;

      PathMetric? firstMetric;
      PathMetric? lastMetric;
      while (iterator.moveNext()) {
        firstMetric ??= iterator.current;
        lastMetric = iterator.current;
      }

      final tangent1 = firstMetric!.getTangentForOffset(firstMetric.length / 4);
      final degrees1 = tangent1!.angle * (180 / math.pi);
      expect(degrees1, 90.0);

      final tangent2 = lastMetric!.getTangentForOffset(
        (lastMetric.length / 4) * 3,
      );
      final degrees2 = tangent2!.angle * (180 / math.pi);
      expect(degrees2, -90.0);
    });
  });

  group('generateNormalBarPath()', () {
    test('test 1', () {
      const viewSize = Size(100, 100);

      final lineChartBarData = LineChartBarData(
        spots: const [
          FlSpot.zero,
          FlSpot(5, 5),
          FlSpot(10, 0),
        ],
      );

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        lineBarsData: [lineChartBarData],
        showingTooltipIndicators: [],
        titlesData: const FlTitlesData(show: false),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final path = lineChartPainter.generateNormalBarPath(
        viewSize,
        lineChartBarData,
        lineChartBarData.spots,
        holder,
      );

      final iterator = path.computeMetrics().iterator;

      PathMetric? firstMetric;
      PathMetric? lastMetric;
      while (iterator.moveNext()) {
        firstMetric ??= iterator.current;
        lastMetric = iterator.current;
      }

      final tangent1 = firstMetric!.getTangentForOffset(firstMetric.length / 8);
      final degrees1 = tangent1!.angle * (180 / math.pi);
      expect(degrees1, 45.0);

      final tangent = lastMetric!.getTangentForOffset(
        (lastMetric.length / 8) * 7,
      );
      final degrees = tangent!.angle * (180 / math.pi);
      expect(degrees, -45.0);
    });

    test('cubicTension keeps the calls of main', () {
      for (final (data, smoothness, prevent) in _cubicTensionCases) {
        for (final d in data.bothWays) {
          final bar = LineChartBarData(
            spots: d.spots,
            isCurved: true,
            curveSmoothness: smoothness,
            preventCurveOverShooting: prevent,
          );
          _expectCalls(
            _record(d, bar),
            _mainCubicTensionCalls(_pixels(d), smoothness, prevent: prevent),
            tolerance: 1e-9,
            reason: d.name,
          );
        }
      }
    });

    group('curveType: monotone', () {
      LineChartBarData monotone(_Data data, {double smoothness = 0.5}) =>
          LineChartBarData(
            spots: data.spots,
            isCurved: true,
            curveType: LineChartCurveType.monotone,
            monotoneCurveSmoothness: smoothness,
          );

      test('cubicTension ignores monotoneCurveSmoothness', () {
        for (final (data, smoothness, prevent) in _cubicTensionCases) {
          for (final d in data.bothWays) {
            final bar = LineChartBarData(
              spots: d.spots,
              isCurved: true,
              curveSmoothness: smoothness,
              preventCurveOverShooting: prevent,
              monotoneCurveSmoothness: 0.9,
            );
            _expectCalls(
              _record(d, bar),
              _mainCubicTensionCalls(_pixels(d), smoothness, prevent: prevent),
              tolerance: 1e-9,
              reason: d.name,
            );
          }
        }
      });

      test('#1722 does not go backwards with curveType monotone', () {
        final bar = LineChartBarData(
          spots: _issue1722.spots,
          isCurved: true,
          curveSmoothness: 0.5,
          preventCurveOverShooting: true,
          curveType: LineChartCurveType.monotone,
        );
        final firstX = _pixels(_issue1722).first.dx;

        var minDx = double.infinity;
        var prevX = double.negativeInfinity;
        var worstBack = 0.0;
        for (final metric in _draw(_issue1722, bar).computeMetrics()) {
          for (var d = 0.0; d <= metric.length; d += 0.5) {
            final x = metric.getTangentForOffset(d)!.position.dx;
            worstBack = math.max(worstBack, prevX - x);
            prevX = x;
            minDx = math.min(minDx, x);
          }
        }

        expect(worstBack, lessThan(0.01));
        expect(minDx, greaterThanOrEqualTo(firstX - 0.01));
        _expectInsideSegmentBoxes(_record(_issue1722, bar), _issue1722.name);
      });

      test('control points stay inside the box of their segment', () {
        for (final data in [
          _unevenFall,
          _monoFall,
          _peak,
          _percent,
          _salesPerHour,
          _stairs,
          _nonMonoX,
          _dupXStairs,
          _duplicateSpot,
        ]) {
          for (final d in data.bothWays) {
            for (final smoothness in [0.5, 0.35, 1.5, -0.35]) {
              _expectInsideSegmentBoxes(
                _record(d, monotone(d, smoothness: smoothness)),
                '${d.name}, smoothness $smoothness',
              );
            }
          }
        }
      });

      test(
          'ignores preventCurveOverShooting, its threshold and curveSmoothness',
          () {
        for (final data in [_issue1722, _peak, _denseRise40]) {
          final expected = _record(data, monotone(data));
          for (final bar in [
            monotone(data).copyWith(preventCurveOverShooting: true),
            monotone(data).copyWith(
              preventCurveOverShooting: true,
              preventCurveOvershootingThreshold: 0,
            ),
            monotone(data).copyWith(curveSmoothness: 0.35),
            monotone(data).copyWith(curveSmoothness: 12),
          ]) {
            _expectCalls(_record(data, bar), expected, reason: data.name);
          }
        }
      });

      final collinearData = [
        _unevenFall,
        _monoFall,
        _peak,
        _percent,
        _salesPerHour,
        _stairs,
        _sample2,
      ];

      test('the handles of an inner spot are collinear and point the same way',
          () {
        for (final data in collinearData) {
          for (final d in data.bothWays) {
            for (final smoothness in [0.5, 0.35, 1.5]) {
              final reason = '${d.name}, smoothness $smoothness';
              final handles = _handlesOfInnerSpots(
                _record(d, monotone(d, smoothness: smoothness)),
              );
              expect(handles, hasLength(d.spots.length - 2), reason: reason);
              for (final (a, b) in handles) {
                expect(a.distance, greaterThan(0), reason: reason);
                expect(b.distance, greaterThan(0), reason: reason);
                expect(
                  (a.dx * b.dy - a.dy * b.dx).abs() / (a.distance * b.distance),
                  lessThan(1e-9),
                  reason: reason,
                );
                expect(
                  a.dx * b.dx + a.dy * b.dy,
                  greaterThan(0),
                  reason: reason,
                );
              }
            }
          }
        }
      });

      test('a vertical step of duplicate x has exactly 2 zero handles', () {
        for (final smoothness in [0.5, 0.35, 1.5]) {
          final handles = _handlesOfInnerSpots(
            _record(_dupXStairs, monotone(_dupXStairs, smoothness: smoothness)),
          );
          expect(
            handles.where((h) => h.$1.distance == 0 || h.$2.distance == 0),
            hasLength(2),
            reason: 'smoothness $smoothness',
          );
        }
      });

      test('reversed spots draw the same segments', () {
        for (final data in collinearData) {
          for (final smoothness in [0.5, 0.35, 1.5]) {
            final reason = '${data.name}, smoothness $smoothness';
            final forward = _segments(
              _record(data, monotone(data, smoothness: smoothness)),
            );
            final reversed = _segments(
              _record(
                data.reversed,
                monotone(data.reversed, smoothness: smoothness),
              ),
            );
            expect(reversed, hasLength(forward.length), reason: reason);
            for (var i = 0; i < forward.length; i++) {
              final (p0, cp1, cp2, p3) = forward[i];
              final (q3, cq2, cq1, q0) = reversed[forward.length - 1 - i];
              for (final (a, b) in [
                (p0, q0),
                (cp1, cq1),
                (cp2, cq2),
                (p3, q3),
              ]) {
                expect((a - b).distance, lessThan(1e-6), reason: reason);
              }
            }
          }
        }
      });

      test('a spot closer than 0.71 pixels to the previous one is skipped', () {
        for (final d in _tinyMiddle.bothWays) {
          final calls = _record(d, monotone(d));
          expect(
            calls.where((call) => call.$1 == 'cubicTo'),
            hasLength(2),
            reason: d.name,
          );
          _expectInsideSegmentBoxes(calls, d.name);
        }
      });

      test('isCurved false ignores curveType', () {
        for (final d in [_sample2, _issue1722]) {
          final bar = LineChartBarData(
            spots: d.spots,
            preventCurveOverShooting: true,
            curveType: LineChartCurveType.monotone,
          );
          _expectCalls(
            _record(d, bar),
            _mainCubicTensionCalls(_pixels(d), 0, prevent: true),
            reason: d.name,
          );
        }
      });

      test('one spot draws as in main', () {
        final data = _Data(
          'one spot',
          const [FlSpot(1, 1)],
          minX: 0,
          maxX: 3,
          minY: 0,
          maxY: 3,
        );
        final point = _pixels(data).single;
        final (name, args) = _record(data, monotone(data)).single;
        expect(name, 'lineTo');
        expect(args, [point.dx, point.dy]);

        final cubicTension = _draw(
          data,
          LineChartBarData(spots: data.spots, isCurved: true),
        );
        final path = _draw(data, monotone(data));
        expect(path.getBounds(), cubicTension.getBounds());
        expect(
          path.computeMetrics().length,
          cubicTension.computeMetrics().length,
        );
      });

      test('two spots draw a straight segment', () {
        final data = _Data(
          'two spots',
          const [FlSpot.zero, FlSpot(3, 2)],
          minX: 0,
          maxX: 3,
          minY: 0,
          maxY: 3,
        );
        final calls = _record(data, monotone(data));
        expect(calls.map((call) => call.$1), ['lineTo', 'cubicTo']);
        final (p0, cp1, cp2, p3) = _segments(calls).single;
        final line = p3 - p0;
        for (final cp in [cp1, cp2]) {
          final fromStart = cp - p0;
          expect(
            (line.dx * fromStart.dy - line.dy * fromStart.dx).abs() /
                line.distance,
            lessThan(1e-9),
          );
        }
      });

      test('monotoneCurveSmoothness 0 draws straight lines', () {
        for (final d in [_peak, _issue1722]) {
          final calls = _record(d, monotone(d, smoothness: 0));
          expect(
            calls.map((call) => call.$1),
            List.filled(d.spots.length, 'lineTo'),
            reason: d.name,
          );
        }
      });

      test('a duplicate last spot ends the curve on it', () {
        final calls = _record(_duplicateLast, monotone(_duplicateLast));
        final segments = _segments(calls);
        expect(calls.where((call) => call.$1 == 'cubicTo'), hasLength(2));
        expect(segments.last.$3, _pixels(_duplicateLast).last);
        _expectInsideSegmentBoxes(calls, _duplicateLast.name);

        final reversed = _duplicateLast.reversed;
        _expectInsideSegmentBoxes(
          _record(reversed, monotone(reversed)),
          reversed.name,
        );
      });
    });
  });

  group('generateStepBarPath()', () {
    test('test 1', () {
      const viewSize = Size(100, 100);

      final lineChartBarData = LineChartBarData(
        spots: const [
          FlSpot.zero,
          FlSpot(5, 5),
          FlSpot(10, 0),
        ],
        isStepLineChart: true,
      );

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        lineBarsData: [lineChartBarData],
        showingTooltipIndicators: [],
        titlesData: const FlTitlesData(show: false),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final path = lineChartPainter.generateStepBarPath(
        viewSize,
        lineChartBarData,
        lineChartBarData.spots,
        holder,
      );

      final iterator = path.computeMetrics().iterator;

      PathMetric? firstMetric;
      PathMetric? lastMetric;
      while (iterator.moveNext()) {
        firstMetric ??= iterator.current;
        lastMetric = iterator.current;
      }

      final tangent1 = firstMetric!.getTangentForOffset(firstMetric.length / 4);
      final degrees1 = tangent1!.angle * (180 / math.pi);
      expect(degrees1, 90.0);

      final tangent2 = lastMetric!.getTangentForOffset(
        (lastMetric.length / 4) * 3,
      );
      final degrees2 = tangent2!.angle * (180 / math.pi);
      expect(degrees2, -90.0);
    });
  });

  group('generateBelowBarPath()', () {
    test('test 1', () {
      const viewSize = Size(100, 100);

      const barSpots = [
        FlSpot(1, 9),
        FlSpot(5, 5),
        FlSpot(8, 9),
      ];

      final lineChartBarData = LineChartBarData(
        spots: barSpots,
        isStepLineChart: true,
      );

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        lineBarsData: [lineChartBarData],
        showingTooltipIndicators: [],
        titlesData: const FlTitlesData(show: false),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final barPath = Path()
        ..moveTo(10, 10)
        ..lineTo(50, 50)
        ..lineTo(80, 10);

      final belowBarPath = lineChartPainter.generateBelowBarPath(
        viewSize,
        lineChartBarData,
        barPath,
        barSpots,
        holder,
      );

      expect(belowBarPath.getBounds().bottom, 100);
      expect(belowBarPath.getBounds().left, 10);
      expect(belowBarPath.getBounds().right, 80);
      expect(belowBarPath.getBounds().top, 10);
    });

    test('test 2', () {
      const viewSize = Size(100, 100);

      const barSpots = [
        FlSpot(1, 9),
        FlSpot(5, 5),
        FlSpot(8, 9),
      ];

      final lineChartBarData = LineChartBarData(
        spots: barSpots,
        isStepLineChart: true,
        belowBarData: BarAreaData(
          cutOffY: 4,
          applyCutOffY: true,
        ),
      );

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        lineBarsData: [lineChartBarData],
        showingTooltipIndicators: [],
        titlesData: const FlTitlesData(show: false),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final barPath = Path()
        ..moveTo(10, 10)
        ..lineTo(50, 50)
        ..lineTo(80, 10);

      final belowBarPath = lineChartPainter.generateBelowBarPath(
        viewSize,
        lineChartBarData,
        barPath,
        barSpots,
        holder,
      );

      expect(belowBarPath.getBounds().bottom, 60);
      expect(belowBarPath.getBounds().left, 10);
      expect(belowBarPath.getBounds().right, 80);
      expect(belowBarPath.getBounds().top, 10);
    });
  });

  group('generateAboveBarPath()', () {
    test('test 1', () {
      const viewSize = Size(100, 100);

      const barSpots = [
        FlSpot(1, 9),
        FlSpot(5, 5),
        FlSpot(8, 9),
      ];

      final lineChartBarData = LineChartBarData(
        spots: barSpots,
        isStepLineChart: true,
      );

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        lineBarsData: [lineChartBarData],
        showingTooltipIndicators: [],
        titlesData: const FlTitlesData(show: false),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final barPath = Path()
        ..moveTo(10, 10)
        ..lineTo(50, 50)
        ..lineTo(80, 10);

      final belowBarPath = lineChartPainter.generateAboveBarPath(
        viewSize,
        lineChartBarData,
        barPath,
        barSpots,
        holder,
      );

      expect(belowBarPath.getBounds().bottom, 50);
      expect(belowBarPath.getBounds().left, 10);
      expect(belowBarPath.getBounds().right, 80);
      expect(belowBarPath.getBounds().top, 0);
    });
  });

  group('drawBelowBar()', () {
    test('test 1', () {
      const viewSize = Size(100, 100);

      const barSpots = [
        FlSpot(1, 9),
        FlSpot(8, 9),
      ];

      final lineChartBarData = LineChartBarData(
        spots: barSpots,
        isStepLineChart: true,
        belowBarData: BarAreaData(
          show: true,
          gradient: const LinearGradient(
            colors: [Color(0xFFFF0000), Color(0xFF00FF00)],
          ),
        ),
      );

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        lineBarsData: [lineChartBarData],
        showingTooltipIndicators: [],
        titlesData: const FlTitlesData(show: false),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final belowBarPath = Path()
        ..moveTo(10, 10)
        ..lineTo(80, 10);

      final filletAboveBarPath = Path()
        ..moveTo(10, 10)
        ..lineTo(80, 10)
        ..lineTo(80, 0)
        ..lineTo(10, 0)
        ..lineTo(10, 10);

      lineChartPainter.drawBelowBar(
        mockCanvasWrapper,
        belowBarPath,
        filletAboveBarPath,
        holder,
        lineChartBarData,
      );

      final result =
          verify(mockCanvasWrapper.drawPath(belowBarPath, captureAny))
            ..called(1);

      final paint = result.captured.single as Paint;
      expect(paint.color, const Color(0xFF000000));

      expect(paint.shader is ui.Gradient, true);
    });

    test('test 2', () {
      const viewSize = Size(100, 100);

      const barSpots = [
        FlSpot(1, 9),
        FlSpot(8, 9),
      ];

      final lineChartBarData = LineChartBarData(
        spots: barSpots,
        isStepLineChart: true,
        belowBarData: BarAreaData(
          show: true,
          gradient: const LinearGradient(
            colors: [Color(0xFFFF0000), Color(0xFF00FF00)],
          ),
          applyCutOffY: true,
          cutOffY: 8,
          spotsLine: const BarAreaSpotsLine(
            show: true,
            applyCutOffY: false,
            flLineStyle: FlLine(
              color: Color(0x00F0F0F0),
              strokeWidth: 18,
            ),
          ),
        ),
      );

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        lineBarsData: [lineChartBarData],
        showingTooltipIndicators: [],
        titlesData: const FlTitlesData(show: false),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final belowBarPath = Path()
        ..moveTo(10, 10)
        ..lineTo(80, 10);

      final filletAboveBarPath = Path()
        ..moveTo(10, 10)
        ..lineTo(80, 10)
        ..lineTo(80, 0)
        ..lineTo(10, 0)
        ..lineTo(10, 10);

      final results = <Map<String, dynamic>>[];
      when(
        mockCanvasWrapper.drawDashedLine(
          captureAny,
          captureAny,
          captureAny,
          any,
        ),
      ).thenAnswer((inv) {
        results.add({
          'from': inv.positionalArguments[0] as Offset,
          'to': inv.positionalArguments[1] as Offset,
          'paint_color': (inv.positionalArguments[2] as Paint).color,
          'paint_stroke_width':
              (inv.positionalArguments[2] as Paint).strokeWidth,
        });
      });

      lineChartPainter.drawBelowBar(
        mockCanvasWrapper,
        belowBarPath,
        filletAboveBarPath,
        holder,
        lineChartBarData,
      );

      verify(
        mockCanvasWrapper.saveLayer(
          Rect.fromLTWH(0, 0, viewSize.width, viewSize.height),
          any,
        ),
      ).called(1);

      final result =
          verify(mockCanvasWrapper.drawPath(belowBarPath, captureAny))
            ..called(1);
      final paint = result.captured.single as Paint;
      expect(paint.color, const Color(0xFF000000));
      expect(paint.shader is ui.Gradient, true);

      final result2 =
          verify(mockCanvasWrapper.drawPath(filletAboveBarPath, captureAny))
            ..called(1);
      final paint2 = result2.captured.single as Paint;
      expect(paint2.color, const Color(0x00000000));
      expect(paint2.blendMode, BlendMode.dstIn);
      expect(paint2.style, PaintingStyle.fill);

      verify(mockCanvasWrapper.restore()).called(1);

      expect(results.length, 2);

      for (final item in results) {
        expect((item['paint_color'] as Color).a, 0);
        expect(item['paint_stroke_width'], 18);
      }
    });
  });

  group('drawAboveBar()', () {
    test('test 1', () {
      const viewSize = Size(100, 100);

      const barSpots = [
        FlSpot(1, 9),
        FlSpot(8, 9),
      ];

      final lineChartBarData = LineChartBarData(
        spots: barSpots,
        isStepLineChart: true,
        aboveBarData: BarAreaData(
          show: true,
          gradient: const LinearGradient(
            colors: [Color(0xFFFF0000), Color(0xFF00FF00)],
          ),
        ),
      );

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        lineBarsData: [lineChartBarData],
        showingTooltipIndicators: [],
        titlesData: const FlTitlesData(show: false),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final aboveBarPath = Path()
        ..moveTo(10, 10)
        ..lineTo(80, 10);

      final filledBelowBarPath = Path()
        ..moveTo(10, 10)
        ..lineTo(80, 10)
        ..lineTo(80, 0)
        ..lineTo(10, 0)
        ..lineTo(10, 10);

      lineChartPainter.drawAboveBar(
        mockCanvasWrapper,
        aboveBarPath,
        filledBelowBarPath,
        holder,
        lineChartBarData,
      );

      final result =
          verify(mockCanvasWrapper.drawPath(aboveBarPath, captureAny))
            ..called(1);

      final paint = result.captured.single as Paint;
      expect(paint.color, const Color(0xFF000000));

      expect(paint.shader is ui.Gradient, true);
    });

    test('test 2', () {
      const viewSize = Size(100, 100);

      const barSpots = [
        FlSpot(1, 9),
        FlSpot(8, 9),
      ];

      final lineChartBarData = LineChartBarData(
        spots: barSpots,
        isStepLineChart: true,
        aboveBarData: BarAreaData(
          show: true,
          gradient: const LinearGradient(
            colors: [Color(0xFFFF0000), Color(0xFF00FF00)],
          ),
          applyCutOffY: true,
          cutOffY: 8,
          spotsLine: const BarAreaSpotsLine(
            show: true,
            applyCutOffY: false,
            flLineStyle: FlLine(
              color: Color(0x00F0F0F0),
              strokeWidth: 18,
            ),
          ),
        ),
      );

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        lineBarsData: [lineChartBarData],
        showingTooltipIndicators: [],
        titlesData: const FlTitlesData(show: false),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final aboveBarPath = Path()
        ..moveTo(10, 10)
        ..lineTo(80, 10);

      final filledBelowBarPath = Path()
        ..moveTo(10, 10)
        ..lineTo(80, 10)
        ..lineTo(80, 0)
        ..lineTo(10, 0)
        ..lineTo(10, 10);

      final results = <Map<String, dynamic>>[];
      when(
        mockCanvasWrapper.drawDashedLine(
          captureAny,
          captureAny,
          captureAny,
          any,
        ),
      ).thenAnswer((inv) {
        results.add({
          'from': inv.positionalArguments[0] as Offset,
          'to': inv.positionalArguments[1] as Offset,
          'paint_color': (inv.positionalArguments[2] as Paint).color,
          'paint_stroke_width':
              (inv.positionalArguments[2] as Paint).strokeWidth,
        });
      });

      lineChartPainter.drawAboveBar(
        mockCanvasWrapper,
        aboveBarPath,
        filledBelowBarPath,
        holder,
        lineChartBarData,
      );

      verify(
        mockCanvasWrapper.saveLayer(
          Rect.fromLTWH(0, 0, viewSize.width, viewSize.height),
          any,
        ),
      ).called(1);

      final result =
          verify(mockCanvasWrapper.drawPath(aboveBarPath, captureAny))
            ..called(1);
      final paint = result.captured.single as Paint;
      expect(paint.color, const Color(0xFF000000));
      expect(paint.shader is ui.Gradient, true);

      final result2 =
          verify(mockCanvasWrapper.drawPath(filledBelowBarPath, captureAny))
            ..called(1);
      final paint2 = result2.captured.single as Paint;
      expect(paint2.color, const Color(0x00000000));
      expect(paint2.blendMode, BlendMode.dstIn);
      expect(paint2.style, PaintingStyle.fill);

      verify(mockCanvasWrapper.restore()).called(1);

      expect(results.length, 2);

      for (final item in results) {
        expect((item['paint_color'] as Color).a, 0);
        expect(item['paint_stroke_width'], 18);
      }
    });
  });

  group('drawBetweenBar()', () {
    test('test 1', () {
      const viewSize = Size(100, 100);

      const barSpots1 = [
        FlSpot(1, 9),
        FlSpot(8, 9),
      ];

      const barSpots2 = [
        FlSpot(1, 5),
        FlSpot(8, 5),
      ];

      final lineChartBarData1 = LineChartBarData(
        spots: barSpots1,
        isStepLineChart: true,
        aboveBarData: BarAreaData(
          show: true,
          gradient: const LinearGradient(
            colors: [Color(0xFFFF0000), Color(0xFF00FF00)],
          ),
        ),
      );

      final lineChartBarData2 = LineChartBarData(
        spots: barSpots2,
        isStepLineChart: true,
      );

      final betweenBarData1 = BetweenBarsData(
        fromIndex: 0,
        toIndex: 1,
        color: const Color(0xFFFF0000),
      );

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        lineBarsData: [lineChartBarData1, lineChartBarData2],
        showingTooltipIndicators: [],
        titlesData: const FlTitlesData(show: false),
        betweenBarsData: [betweenBarData1],
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final aboveBarPath = Path()
        ..moveTo(10, 10)
        ..lineTo(80, 10);

      lineChartPainter.drawBetweenBar(
        mockCanvasWrapper,
        aboveBarPath,
        betweenBarData1,
        MockData.rect1,
        holder,
      );

      verifyInOrder([
        mockCanvasWrapper.save(),
        mockCanvasWrapper.clipRect(
          Rect.fromLTWH(0, 0, viewSize.width, viewSize.height),
        ),
      ]);
      verifyNever(mockCanvasWrapper.saveLayer(any, any));
      final result =
          verify(mockCanvasWrapper.drawPath(aboveBarPath, captureAny))
            ..called(1);
      final painter = result.captured.single as Paint;
      expect(painter.color, const Color(0xFFFF0000));
      verify(mockCanvasWrapper.restore());
    });
  });

  group('drawBarShadow()', () {
    test('test 1', () {
      const barSpots1 = [
        FlSpot(1, 9),
        FlSpot(8, 9),
      ];

      final lineChartBarData1 = LineChartBarData(
        spots: barSpots1,
        isStepLineChart: true,
        shadow: const Shadow(color: Color(0x0000FF00)),
      );

      final lineChartPainter = LineChartPainter();
      final mockCanvasWrapper = MockCanvasWrapper();

      final barPath = Path()
        ..moveTo(10, 10)
        ..lineTo(80, 10);

      lineChartPainter.drawBarShadow(
        mockCanvasWrapper,
        barPath,
        lineChartBarData1,
      );
      verifyNever(mockCanvasWrapper.drawPath(any, any));
    });

    test('test 2', () {
      const viewSize = Size(100, 100);

      const barSpots1 = [
        FlSpot(1, 9),
        FlSpot(8, 9),
      ];

      final lineChartBarData1 = LineChartBarData(
        spots: barSpots1,
        barWidth: 80,
        isStrokeCapRound: true,
        isStepLineChart: true,
        shadow: const Shadow(
          color: Color(0x0100FF00),
          offset: Offset(10, 15),
          blurRadius: 10,
        ),
      );

      final lineChartPainter = LineChartPainter();
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final barPath = Path()
        ..moveTo(10, 10)
        ..lineTo(80, 10);

      lineChartPainter.drawBarShadow(
        mockCanvasWrapper,
        barPath,
        lineChartBarData1,
      );
      final result = verify(mockCanvasWrapper.drawPath(captureAny, captureAny))
        ..called(1);
      final path = result.captured[0] as Path;
      expect(path.getBounds(), barPath.shift(const Offset(10, 15)).getBounds());

      final paint = result.captured[1] as Paint;
      expect(paint.color, isSameColorAs(const Color(0x0100FF00)));
      expect(paint.shader, null);
      expect(paint.strokeWidth, 80);
      expect(
        paint.maskFilter.toString(),
        MaskFilter.blur(BlurStyle.normal, Utils().convertRadiusToSigma(10))
            .toString(),
      );
      expect(paint.strokeCap, StrokeCap.round);
    });
  });

  group('drawBar()', () {
    test('test 1', () {
      const viewSize = Size(100, 100);

      const barSpots1 = [
        FlSpot(1, 9),
        FlSpot(8, 9),
      ];

      final lineChartBarData1 = LineChartBarData(
        show: false,
        spots: barSpots1,
        barWidth: 80,
        isStrokeCapRound: true,
        isStepLineChart: true,
        shadow: const Shadow(
          color: Color(0x0100FF00),
          offset: Offset(10, 15),
          blurRadius: 10,
        ),
      );

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        lineBarsData: [lineChartBarData1],
        showingTooltipIndicators: [],
        titlesData: const FlTitlesData(show: false),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final barPath = Path()
        ..moveTo(10, 10)
        ..lineTo(80, 10);

      lineChartPainter.drawBar(
        mockCanvasWrapper,
        barPath,
        lineChartBarData1,
        holder,
      );
      verifyNever(mockCanvasWrapper.drawPath(any, any));
    });

    test('test 2', () {
      const viewSize = Size(100, 100);

      const barSpots1 = [
        FlSpot(1, 9),
        FlSpot(8, 9),
      ];

      final lineChartBarData1 = LineChartBarData(
        spots: barSpots1,
        barWidth: 80,
        isStrokeCapRound: true,
        isStepLineChart: true,
        color: const Color(0xF0F0F0F0),
        shadow: const Shadow(
          color: Color(0x0100FF00),
          offset: Offset(10, 15),
          blurRadius: 10,
        ),
      );

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        lineBarsData: [lineChartBarData1],
        showingTooltipIndicators: [],
        titlesData: const FlTitlesData(show: false),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final barPath = Path()
        ..moveTo(10, 10)
        ..lineTo(80, 10);

      lineChartPainter.drawBar(
        mockCanvasWrapper,
        barPath,
        lineChartBarData1,
        holder,
      );
      final result = verify(mockCanvasWrapper.drawPath(captureAny, captureAny))
        ..called(1);
      final drewPath = result.captured[0] as Path;
      expect(drewPath, barPath);

      final paint = result.captured[1] as Paint;
      expect(paint.color, isSameColorAs(const Color(0xF0F0F0F0)));
      expect(paint.shader, null);
      expect(paint.maskFilter, null);
      expect(paint.strokeWidth, 80);
    });

    test('test 3', () {
      const viewSize = Size(100, 100);

      const barSpots1 = [
        FlSpot(1, 9),
        FlSpot(8, 9),
      ];

      final mockLinearGradient = MockLinearGradient();
      final lineChartBarData1 = LineChartBarData(
        spots: barSpots1,
        barWidth: 80,
        isStrokeCapRound: true,
        isStepLineChart: true,
        gradient: mockLinearGradient,
        dashArray: [1, 2, 3],
      );

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        lineBarsData: [lineChartBarData1],
        showingTooltipIndicators: [],
        titlesData: const FlTitlesData(show: false),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());
      // just to provide a dummy Shader, don't care about its value
      provideDummy<Shader>(
        const LinearGradient(colors: [Color(0xF0F0F0F0), Color(0x0100FF00)])
            .createShader(Rect.zero),
      );

      final barPath = Path()
        ..moveTo(10, 10)
        ..lineTo(80, 10);

      lineChartPainter.drawBar(
        mockCanvasWrapper,
        barPath,
        lineChartBarData1,
        holder,
      );
      final result = verify(mockCanvasWrapper.drawPath(captureAny, captureAny))
        ..called(1);
      final drewPath = result.captured[0] as Path;
      expect(
        drewPath.computeMetrics().length,
        barPath.toDashedPath([1, 2, 3]).computeMetrics().length,
      );

      final paint = result.captured[1] as Paint;
      expect(paint.shader != null, true);
      expect(paint.maskFilter, null);
      expect(paint.strokeWidth, 80);

      final createShaderWithRectAroundTheLine =
          verify(mockLinearGradient.createShader(captureAny))..called(1);
      expect(
        createShaderWithRectAroundTheLine.captured.single,
        const Rect.fromLTRB(10, 10, 80, 10),
      );

      lineChartPainter.drawBar(
        mockCanvasWrapper,
        barPath,
        lineChartBarData1.copyWith(
          gradientArea: LineChartGradientArea.wholeChart,
        ),
        holder,
      );

      final createShaderWithRectWholeChart =
          verify(mockLinearGradient.createShader(captureAny))..called(1);
      expect(
        createShaderWithRectWholeChart.captured.single,
        Offset.zero & viewSize,
      );
    });
  });

  group('drawExtraLines()', () {
    test('test 1', () {
      const viewSize = Size(100, 100);

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        titlesData: const FlTitlesData(show: false),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final mockBuildContext = MockBuildContext();

      lineChartPainter.drawExtraLines(
        mockBuildContext,
        mockCanvasWrapper,
        holder,
      );

      verifyNever(mockCanvasWrapper.drawDashedLine(any, any, any, captureAny));
    });

    test('test 2', () {
      const viewSize = Size(100, 100);

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        titlesData: const FlTitlesData(show: false),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final mockBuildContext = MockBuildContext();

      lineChartPainter.drawExtraLines(
        mockBuildContext,
        mockCanvasWrapper,
        holder,
      );

      verifyNever(mockCanvasWrapper.drawDashedLine(any, any, any, captureAny));
    });

    test('test 3', () {
      const viewSize = Size(100, 100);

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        titlesData: const FlTitlesData(show: false),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: 1,
              color: const Color(0x11111111),
              strokeWidth: 11,
            ),
            HorizontalLine(
              y: 2,
              color: const Color(0x22222222),
              strokeWidth: 22,
            ),
          ],
          verticalLines: [
            VerticalLine(x: 4, color: const Color(0x33333333), strokeWidth: 33),
            VerticalLine(x: 5, color: const Color(0x44444444), strokeWidth: 44),
          ],
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final mockBuildContext = MockBuildContext();

      final results = <Map<String, dynamic>>[];
      when(
        mockCanvasWrapper.drawDashedLine(
          captureAny,
          captureAny,
          captureAny,
          any,
        ),
      ).thenAnswer((inv) {
        results.add({
          'from': inv.positionalArguments[0] as Offset,
          'to': inv.positionalArguments[1] as Offset,
          'paint_color': (inv.positionalArguments[2] as Paint).color,
          'paint_stroke_width':
              (inv.positionalArguments[2] as Paint).strokeWidth,
        });
      });

      lineChartPainter.drawExtraLines(
        mockBuildContext,
        mockCanvasWrapper,
        holder,
      );

      expect(results.length, 4);

      expect(
        results[0]['paint_color'],
        isSameColorAs(const Color(0x11111111)),
      );
      expect(results[0]['paint_stroke_width'], 11);
      expect(results[0]['from'], const Offset(0, 90));
      expect(results[0]['to'], const Offset(100, 90));

      expect(
        results[1]['paint_color'],
        isSameColorAs(const Color(0x22222222)),
      );
      expect(results[1]['paint_stroke_width'], 22);
      expect(results[1]['from'], const Offset(0, 80));
      expect(results[1]['to'], const Offset(100, 80));

      expect(
        results[2]['paint_color'],
        isSameColorAs(const Color(0x33333333)),
      );
      expect(results[2]['paint_stroke_width'], 33);
      expect(results[2]['from'], const Offset(40, 0));
      expect(results[2]['to'], const Offset(40, 100));

      expect(
        results[3]['paint_color'],
        isSameColorAs(const Color(0x44444444)),
      );
      expect(results[3]['paint_stroke_width'], 44);
      expect(results[3]['from'], const Offset(50, 0));
      expect(results[3]['to'], const Offset(50, 100));
    });

    test('should draw horizontal lines at max and min', () {
      const viewSize = Size(100, 100);
      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        titlesData: const FlTitlesData(show: false),
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: 0,
              color: Colors.cyanAccent,
              dashArray: [12, 22],
            ),
            HorizontalLine(
              y: 10,
              color: Colors.cyanAccent,
              dashArray: [12, 22],
            ),
          ],
          extraLinesOnTop: false,
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final mockBuildContext = MockBuildContext();

      lineChartPainter.drawExtraLines(
        mockBuildContext,
        mockCanvasWrapper,
        holder,
      );

      verify(
        mockCanvasWrapper.drawDashedLine(
          any,
          any,
          argThat(
            const TypeMatcher<Paint>().having(
              (p0) => p0.color,
              'colors match',
              isSameColorAs(Colors.cyanAccent),
            ),
          ),
          holder.data.extraLinesData.horizontalLines[0].dashArray,
        ),
      ).called(2);
    });

    test('should draw vertical lines at max and min', () {
      const viewSize = Size(100, 100);
      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        titlesData: const FlTitlesData(show: false),
        extraLinesData: ExtraLinesData(
          verticalLines: [
            VerticalLine(
              x: 0,
              color: Colors.cyanAccent,
              dashArray: [12, 22],
            ),
            VerticalLine(
              x: 10,
              color: Colors.cyanAccent,
              dashArray: [12, 22],
            ),
          ],
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final mockBuildContext = MockBuildContext();

      lineChartPainter.drawExtraLines(
        mockBuildContext,
        mockCanvasWrapper,
        holder,
      );

      verify(
        mockCanvasWrapper.drawDashedLine(
          any,
          any,
          argThat(
            const TypeMatcher<Paint>().having(
              (p0) => p0.color,
              'colors match',
              isSameColorAs(Colors.cyanAccent),
            ),
          ),
          holder.data.extraLinesData.verticalLines[0].dashArray,
        ),
      ).called(2);
    });

    test('should not draw extra lines beyond chart max and min', () {
      const viewSize = Size(100, 100);
      final data = LineChartData(
        minY: -1,
        maxY: 10,
        minX: -1,
        maxX: 10,
        titlesData: const FlTitlesData(show: false),
        extraLinesData: ExtraLinesData(
          verticalLines: [
            VerticalLine(
              x: -1.1,
              color: Colors.cyanAccent,
              dashArray: [12, 22],
            ),
            VerticalLine(
              x: 11,
              color: Colors.cyanAccent,
              dashArray: [12, 22],
            ),
          ],
          horizontalLines: [
            HorizontalLine(
              y: -1.1,
              color: Colors.cyanAccent,
              dashArray: [12, 22],
            ),
            HorizontalLine(
              y: 11,
              color: Colors.cyanAccent,
              dashArray: [12, 22],
            ),
          ],
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final mockBuildContext = MockBuildContext();

      lineChartPainter.drawExtraLines(
        mockBuildContext,
        mockCanvasWrapper,
        holder,
      );

      verifyNever(
        mockCanvasWrapper.drawDashedLine(
          any,
          any,
          argThat(
            const TypeMatcher<Paint>().having(
              (p0) => p0.color,
              'colors match',
              isSameColorAs(Colors.cyanAccent),
            ),
          ),
          holder.data.extraLinesData.verticalLines[0].dashArray,
        ),
      );
    });

    test('test lines label', () {
      const viewSize = Size(100, 100);

      String horizontalLabelResolver(HorizontalLine line) {
        return 'test';
      }

      String verticalLabelResolver(VerticalLine line) {
        return 'test';
      }

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        extraLinesData: ExtraLinesData(
          verticalLines: [
            VerticalLine(
              x: 3,
              label: VerticalLineLabel(
                show: true,
                labelResolver: verticalLabelResolver,
              ),
            ),
            VerticalLine(
              x: 6,
              label: VerticalLineLabel(
                show: true,
                labelResolver: verticalLabelResolver,
                direction: LabelDirection.vertical,
              ),
            ),
            VerticalLine(
              x: 9,
              label: VerticalLineLabel(
                show: true,
                labelResolver: verticalLabelResolver,
                direction: LabelDirection.verticalMirrored,
              ),
            ),
          ],
          horizontalLines: [
            HorizontalLine(
              y: 3,
              label: HorizontalLineLabel(
                show: true,
                labelResolver: horizontalLabelResolver,
              ),
            ),
            HorizontalLine(
              y: 6,
              label: HorizontalLineLabel(
                show: true,
                labelResolver: horizontalLabelResolver,
                direction: LabelDirection.vertical,
              ),
            ),
            HorizontalLine(
              y: 9,
              label: HorizontalLineLabel(
                show: true,
                labelResolver: horizontalLabelResolver,
                direction: LabelDirection.verticalMirrored,
              ),
            ),
          ],
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final mockBuildContext = MockBuildContext();

      lineChartPainter.drawExtraLines(
        mockBuildContext,
        mockCanvasWrapper,
        holder,
      );

      final result1 = verify(mockCanvasWrapper.drawText(any, captureAny))
        ..called(2);
      final result2 =
          verify(mockCanvasWrapper.drawVerticalText(any, captureAny))
            ..called(2);

      final offset1 = result1.captured[0] as Offset;
      final offset2 = result1.captured[1] as Offset;
      final offset3 = result2.captured[0] as Offset;
      final offset4 = result2.captured[1] as Offset;
      expect(offset1, const Offset(6, 50));
      expect(offset2, const Offset(36, 80));
      expect(offset3, const Offset(20, -22));
      expect(offset4, const Offset(80, 38));
    });

    test(
        'should restore canvas before drawing extra lines and clip after '
        'when chart virtual rect is provided', () {
      const viewSize = Size(100, 100);
      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        titlesData: const FlTitlesData(show: false),
        extraLinesData: ExtraLinesData(
          verticalLines: [
            VerticalLine(
              x: 0,
              color: Colors.cyanAccent,
              dashArray: [12, 22],
            ),
            VerticalLine(
              x: 10,
              color: Colors.cyanAccent,
              dashArray: [12, 22],
            ),
          ],
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder = PaintHolder<LineChartData>(
        data,
        data,
        TextScaler.noScaling,
        Offset.zero & viewSize,
      );
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final mockBuildContext = MockBuildContext();

      lineChartPainter.drawExtraLines(
        mockBuildContext,
        mockCanvasWrapper,
        holder,
      );

      final viewRect = Offset.zero & viewSize;
      verifyInOrder([
        mockCanvasWrapper.restore(),
        mockCanvasWrapper.drawDashedLine(
          any,
          any,
          argThat(
            const TypeMatcher<Paint>().having(
              (p0) => p0.color,
              'colors match',
              isSameColorAs(Colors.cyanAccent),
            ),
          ),
          holder.data.extraLinesData.verticalLines[0].dashArray,
        ),
        mockCanvasWrapper.save(),
        mockCanvasWrapper.clipRect(viewRect),
      ]);
      verifyNever(mockCanvasWrapper.saveLayer(any, any));
    });
  });

  group('drawTouchTooltip()', () {
    test('test 1', () {
      const viewSize = Size(100, 100);

      final barData = LineChartBarData(
        spots: const [
          FlSpot(1, 1),
          FlSpot(2, 2),
          FlSpot(3, 3),
          FlSpot(4, 4),
          FlSpot.nullSpot,
          FlSpot(5, 5),
        ],
      );

      final tooltipData = LineTouchTooltipData(
        getTooltipColor: (touchedSpot) => const Color(0x11111111),
        tooltipBorderRadius: const BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(8),
        ),
        rotateAngle: 43,
        maxContentWidth: 100,
        tooltipMargin: 12,
        tooltipPadding: const EdgeInsets.all(12),
        fitInsideHorizontally: true,
        fitInsideVertically: true,
        getTooltipItems: (touchedSpots) {
          return touchedSpots
              .map((e) => LineTooltipItem(e.barIndex.toString(), textStyle1))
              .toList();
        },
        tooltipBorder: const BorderSide(color: Color(0x11111111), width: 2),
      );
      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        titlesData: const FlTitlesData(show: false),
        lineTouchData: LineTouchData(
          touchTooltipData: tooltipData,
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final mockBuildContext = MockBuildContext();
      final mockUtils = MockUtils();
      Utils.changeInstance(mockUtils);
      when(mockUtils.getThemeAwareTextStyle(any, any))
          .thenAnswer((realInvocation) => textStyle1);
      when(mockUtils.calculateRotationOffset(any, any))
          .thenAnswer((realInvocation) => Offset.zero);
      when(
        mockCanvasWrapper.drawRotated(
          size: anyNamed('size'),
          rotationOffset: anyNamed('rotationOffset'),
          drawOffset: anyNamed('drawOffset'),
          angle: anyNamed('angle'),
          drawCallback: anyNamed('drawCallback'),
        ),
      ).thenAnswer((realInvocation) {
        final callback = realInvocation
            .namedArguments[const Symbol('drawCallback')] as DrawCallback;
        callback();
      });
      lineChartPainter.drawTouchTooltip(
        mockBuildContext,
        mockCanvasWrapper,
        tooltipData,
        barData.spots.first,
        ShowingTooltipIndicators([
          LineBarSpot(
            barData,
            0,
            barData.spots.first,
          ),
        ]),
        holder,
      );

      final result1 =
          verify(mockCanvasWrapper.drawRRect(captureAny, captureAny))
            ..called(2);
      final rRect = result1.captured[0] as RRect;
      final paint = result1.captured[1] as Paint;
      expect(
        rRect,
        RRect.fromLTRBAndCorners(
          0,
          40,
          38,
          78,
          topLeft: const Radius.circular(10),
          topRight: const Radius.circular(8),
        ),
      );
      expect(paint.color, isSameColorAs(const Color(0x11111111)));
      final rRectBorder = result1.captured[2] as RRect;
      final paintBorder = result1.captured[3] as Paint;
      expect(
        rRectBorder,
        RRect.fromLTRBAndCorners(
          0,
          40,
          38,
          78,
          topLeft: const Radius.circular(10),
          topRight: const Radius.circular(8),
        ),
      );
      expect(paintBorder.color, isSameColorAs(const Color(0x11111111)));
      expect(paintBorder.strokeWidth, 2);

      final result2 = verify(mockCanvasWrapper.drawText(captureAny, captureAny))
        ..called(1);
      final textPainter = result2.captured[0] as TextPainter;
      final drawOffset = result2.captured[1] as Offset;
      expect((textPainter.text as TextSpan?)!.text, '0');
      expect((textPainter.text as TextSpan?)!.style, textStyle1);
      expect(drawOffset, const Offset(12, 52));
    });

    test('test 2', () {
      const viewSize = Size(100, 100);

      final barData = LineChartBarData(
        spots: const [
          FlSpot(1, 1),
          FlSpot(2, 2),
          FlSpot(3, 3),
          FlSpot(4, 4),
          FlSpot.nullSpot,
          FlSpot(5, 5),
        ],
      );

      final tooltipData = LineTouchTooltipData(
        getTooltipColor: (touchedSpot) => const Color(0x11111111),
        tooltipBorderRadius: BorderRadius.circular(12),
        rotateAngle: 43,
        maxContentWidth: 100,
        tooltipMargin: 12,
        tooltipHorizontalAlignment: FLHorizontalAlignment.left,
        tooltipPadding: const EdgeInsets.all(12),
        fitInsideVertically: true,
        getTooltipItems: (touchedSpots) {
          return touchedSpots
              .map((e) => LineTooltipItem(e.barIndex.toString(), textStyle1))
              .toList();
        },
        tooltipBorder: const BorderSide(color: Color(0x11111111), width: 2),
      );
      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        titlesData: const FlTitlesData(show: false),
        lineTouchData: LineTouchData(
          touchTooltipData: tooltipData,
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final mockBuildContext = MockBuildContext();
      final mockUtils = MockUtils();
      Utils.changeInstance(mockUtils);
      when(mockUtils.getThemeAwareTextStyle(any, any))
          .thenAnswer((realInvocation) => textStyle1);
      when(mockUtils.calculateRotationOffset(any, any))
          .thenAnswer((realInvocation) => Offset.zero);
      when(
        mockCanvasWrapper.drawRotated(
          size: anyNamed('size'),
          rotationOffset: anyNamed('rotationOffset'),
          drawOffset: anyNamed('drawOffset'),
          angle: anyNamed('angle'),
          drawCallback: anyNamed('drawCallback'),
        ),
      ).thenAnswer((realInvocation) {
        final callback = realInvocation
            .namedArguments[const Symbol('drawCallback')] as DrawCallback;
        callback();
      });
      lineChartPainter.drawTouchTooltip(
        mockBuildContext,
        mockCanvasWrapper,
        tooltipData,
        barData.spots.first,
        ShowingTooltipIndicators([
          LineBarSpot(
            barData,
            0,
            barData.spots.first,
          ),
        ]),
        holder,
      );

      final result1 =
          verify(mockCanvasWrapper.drawRRect(captureAny, captureAny))
            ..called(2);
      final rRect = result1.captured[0] as RRect;
      final paint = result1.captured[1] as Paint;
      expect(
        rRect,
        RRect.fromLTRBR(-28, 40, 10, 78, const Radius.circular(12)),
      );
      expect(paint.color, isSameColorAs(const Color(0x11111111)));
      final rRectBorder = result1.captured[2] as RRect;
      final paintBorder = result1.captured[3] as Paint;
      expect(
        rRectBorder,
        RRect.fromLTRBR(-28, 40, 10, 78, const Radius.circular(12)),
      );
      expect(paintBorder.color, isSameColorAs(const Color(0x11111111)));
      expect(paintBorder.strokeWidth, 2);

      final result2 = verify(mockCanvasWrapper.drawText(captureAny, captureAny))
        ..called(1);
      final textPainter = result2.captured[0] as TextPainter;
      final drawOffset = result2.captured[1] as Offset;
      expect((textPainter.text as TextSpan?)!.text, '0');
      expect((textPainter.text as TextSpan?)!.style, textStyle1);
      expect(drawOffset, const Offset(-16, 52));
    });

    test('test 3', () {
      const viewSize = Size(100, 100);

      final barData = LineChartBarData(
        spots: const [
          FlSpot(1, 1),
          FlSpot(2, 2),
          FlSpot(3, 3),
          FlSpot(4, 4),
          FlSpot.nullSpot,
          FlSpot(5, 5),
        ],
      );

      final tooltipData = LineTouchTooltipData(
        getTooltipColor: (touchedSpot) => const Color(0x11111111),
        tooltipBorderRadius: BorderRadius.circular(12),
        rotateAngle: 43,
        maxContentWidth: 100,
        tooltipMargin: 12,
        tooltipHorizontalAlignment: FLHorizontalAlignment.right,
        tooltipPadding: const EdgeInsets.all(12),
        fitInsideVertically: true,
        getTooltipItems: (touchedSpots) {
          return touchedSpots
              .map((e) => LineTooltipItem(e.barIndex.toString(), textStyle1))
              .toList();
        },
        tooltipBorder: const BorderSide(color: Color(0x11111111), width: 2),
      );
      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        titlesData: const FlTitlesData(show: false),
        lineTouchData: LineTouchData(
          touchTooltipData: tooltipData,
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final mockBuildContext = MockBuildContext();
      final mockUtils = MockUtils();
      Utils.changeInstance(mockUtils);
      when(mockUtils.getThemeAwareTextStyle(any, any))
          .thenAnswer((realInvocation) => textStyle1);
      when(mockUtils.calculateRotationOffset(any, any))
          .thenAnswer((realInvocation) => Offset.zero);
      when(
        mockCanvasWrapper.drawRotated(
          size: anyNamed('size'),
          rotationOffset: anyNamed('rotationOffset'),
          drawOffset: anyNamed('drawOffset'),
          angle: anyNamed('angle'),
          drawCallback: anyNamed('drawCallback'),
        ),
      ).thenAnswer((realInvocation) {
        final callback = realInvocation
            .namedArguments[const Symbol('drawCallback')] as DrawCallback;
        callback();
      });
      lineChartPainter.drawTouchTooltip(
        mockBuildContext,
        mockCanvasWrapper,
        tooltipData,
        barData.spots.first,
        ShowingTooltipIndicators([
          LineBarSpot(
            barData,
            0,
            barData.spots.first,
          ),
        ]),
        holder,
      );

      final result1 =
          verify(mockCanvasWrapper.drawRRect(captureAny, captureAny))
            ..called(2);
      final rRect = result1.captured[0] as RRect;
      final paint = result1.captured[1] as Paint;
      expect(
        rRect,
        RRect.fromLTRBR(10, 40, 48, 78, const Radius.circular(12)),
      );
      expect(paint.color, isSameColorAs(const Color(0x11111111)));
      final rRectBorder = result1.captured[2] as RRect;
      final paintBorder = result1.captured[3] as Paint;
      expect(
        rRectBorder,
        RRect.fromLTRBR(10, 40, 48, 78, const Radius.circular(12)),
      );
      expect(paintBorder.color, isSameColorAs(const Color(0x11111111)));
      expect(paintBorder.strokeWidth, 2);

      final result2 = verify(mockCanvasWrapper.drawText(captureAny, captureAny))
        ..called(1);
      final textPainter = result2.captured[0] as TextPainter;
      final drawOffset = result2.captured[1] as Offset;
      expect((textPainter.text as TextSpan?)!.text, '0');
      expect((textPainter.text as TextSpan?)!.style, textStyle1);
      expect(drawOffset, const Offset(22, 52));
    });

    test('test 4 - rotated chart with rotationQuarterTurns 2', () {
      const viewSize = Size(100, 100);

      final barData1 = LineChartBarData(
        spots: const [
          FlSpot(1, 1),
          FlSpot(2, 2),
          FlSpot(3, 3),
          FlSpot(4, 4),
          FlSpot.nullSpot,
          FlSpot(5, 5),
        ],
      );
      final barData2 = LineChartBarData(
        spots: const [
          FlSpot(1, 6),
          FlSpot(2, 7),
          FlSpot(3, 8),
          FlSpot(4, 9),
          FlSpot.nullSpot,
          FlSpot(5, 10),
        ],
      );

      final tooltipData = LineTouchTooltipData(
        getTooltipColor: (touchedSpot) => const Color(0x11111111),
        tooltipBorderRadius: BorderRadius.circular(12),
        rotateAngle: 43,
        maxContentWidth: 100,
        tooltipMargin: 12,
        tooltipHorizontalAlignment: FLHorizontalAlignment.right,
        tooltipPadding: const EdgeInsets.all(12),
        fitInsideVertically: true,
        getTooltipItems: (touchedSpots) {
          return touchedSpots
              .map((e) => LineTooltipItem(e.barIndex.toString(), textStyle1))
              .toList();
        },
        tooltipBorder: const BorderSide(color: Color(0x11111111), width: 2),
      );
      final data = LineChartData(
        rotationQuarterTurns: 2,
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        titlesData: const FlTitlesData(show: false),
        lineTouchData: LineTouchData(
          touchTooltipData: tooltipData,
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final mockBuildContext = MockBuildContext();
      final mockUtils = MockUtils();
      Utils.changeInstance(mockUtils);
      when(mockUtils.getThemeAwareTextStyle(any, any))
          .thenAnswer((realInvocation) => textStyle1);
      when(mockUtils.calculateRotationOffset(any, any))
          .thenAnswer((realInvocation) => Offset.zero);
      when(
        mockCanvasWrapper.drawRotated(
          size: anyNamed('size'),
          rotationOffset: anyNamed('rotationOffset'),
          drawOffset: anyNamed('drawOffset'),
          angle: anyNamed('angle'),
          drawCallback: anyNamed('drawCallback'),
        ),
      ).thenAnswer((realInvocation) {
        final callback = realInvocation
            .namedArguments[const Symbol('drawCallback')] as DrawCallback;
        callback();
      });
      lineChartPainter.drawTouchTooltip(
        mockBuildContext,
        mockCanvasWrapper,
        tooltipData,
        barData2.spots.first,
        ShowingTooltipIndicators([
          LineBarSpot(
            barData1,
            0,
            barData1.spots.first,
          ),
          LineBarSpot(
            barData2,
            1,
            barData2.spots.first,
          ),
        ]),
        holder,
      );

      final result1 =
          verify(mockCanvasWrapper.drawRRect(captureAny, captureAny))
            ..called(2);
      final rRect = result1.captured[0] as RRect;
      final paint = result1.captured[1] as Paint;
      expect(
        rRect,
        RRect.fromLTRBR(10, 0, 48, 56, const Radius.circular(12)),
      );
      expect(paint.color, isSameColorAs(const Color(0x11111111)));
      final rRectBorder = result1.captured[2] as RRect;
      final paintBorder = result1.captured[3] as Paint;
      expect(
        rRectBorder,
        RRect.fromLTRBR(10, 0, 48, 56, const Radius.circular(12)),
      );
      expect(paintBorder.color, isSameColorAs(const Color(0x11111111)));
      expect(paintBorder.strokeWidth, 2);

      final result2 = verify(mockCanvasWrapper.drawText(captureAny, captureAny))
        ..called(2);
      final textPainter1 = result2.captured[0] as TextPainter;
      final drawOffset1 = result2.captured[1] as Offset;
      final textPainter2 = result2.captured[2] as TextPainter;
      expect((textPainter1.text as TextSpan?)!.text, '1');
      expect((textPainter1.text as TextSpan?)!.style, textStyle1);
      expect((textPainter2.text as TextSpan?)!.text, '0');
      expect((textPainter2.text as TextSpan?)!.style, textStyle1);
      expect(drawOffset1, const Offset(22, 12));
    });

    test('does not draw tooltip if it is outside of the chart virtual rect',
        () {
      const viewSize = Size(100, 100);
      final chartVirtualRect = Offset.zero & const Size(200, 200);

      final barData = LineChartBarData(
        spots: const [
          FlSpot(1, 1),
          FlSpot(2, 2),
          FlSpot(3, 3),
          FlSpot(4, 4),
          FlSpot.nullSpot,
          FlSpot(5, 5),
        ],
      );

      final tooltipData = LineTouchTooltipData(
        getTooltipColor: (touchedSpot) => const Color(0x11111111),
        tooltipBorderRadius: BorderRadius.circular(12),
        rotateAngle: 43,
        maxContentWidth: 100,
        tooltipMargin: 12,
        tooltipHorizontalAlignment: FLHorizontalAlignment.right,
        tooltipPadding: const EdgeInsets.all(12),
        fitInsideVertically: true,
        getTooltipItems: (touchedSpots) {
          return touchedSpots
              .map((e) => LineTooltipItem(e.barIndex.toString(), textStyle1))
              .toList();
        },
        tooltipBorder: const BorderSide(color: Color(0x11111111), width: 2),
      );
      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        titlesData: const FlTitlesData(show: false),
        lineTouchData: LineTouchData(
          touchTooltipData: tooltipData,
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder = PaintHolder<LineChartData>(
        data,
        data,
        TextScaler.noScaling,
        chartVirtualRect,
      );
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final mockBuildContext = MockBuildContext();
      final mockUtils = MockUtils();
      Utils.changeInstance(mockUtils);
      when(mockUtils.getThemeAwareTextStyle(any, any))
          .thenAnswer((realInvocation) => textStyle1);
      when(mockUtils.calculateRotationOffset(any, any))
          .thenAnswer((realInvocation) => Offset.zero);

      lineChartPainter.drawTouchTooltip(
        mockBuildContext,
        mockCanvasWrapper,
        tooltipData,
        barData.spots.first,
        ShowingTooltipIndicators([
          LineBarSpot(
            barData,
            0,
            barData.spots.first,
          ),
        ]),
        holder,
      );

      verifyNever(
        mockCanvasWrapper.drawRotated(
          size: anyNamed('size'),
          rotationOffset: anyNamed('rotationOffset'),
          drawOffset: anyNamed('drawOffset'),
          angle: anyNamed('angle'),
          drawCallback: anyNamed('drawCallback'),
        ),
      );
    });

    test(
      'takes dotHeight into account when deciding if tooltip should be drawn',
      () {
        const viewSize = Size(100, 100);
        const dotRadius = 4.0;
        const smallerDotRadius = 3.0;
        const dotStrokeWidth = 1.0;

        final barData = LineChartBarData(
          spots: const [
            FlSpot(1, 1),
            FlSpot(2, 2),
            FlSpot(3, 3),
            FlSpot(4, 4),
            FlSpot.nullSpot,
            FlSpot(5, 5),
          ],
        );

        final tooltipData = LineTouchTooltipData(
          getTooltipColor: (touchedSpot) => const Color(0x11111111),
          tooltipBorderRadius: BorderRadius.circular(12),
          rotateAngle: 43,
          maxContentWidth: 100,
          tooltipMargin: 12,
          tooltipHorizontalAlignment: FLHorizontalAlignment.right,
          tooltipPadding: const EdgeInsets.all(12),
          fitInsideVertically: true,
          getTooltipItems: (touchedSpots) {
            return touchedSpots
                .map((e) => LineTooltipItem(e.barIndex.toString(), textStyle1))
                .toList();
          },
          tooltipBorder: const BorderSide(color: Color(0x11111111), width: 2),
        );
        final data = LineChartData(
          minY: 0,
          maxY: 10,
          minX: 0,
          maxX: 10,
          titlesData: const FlTitlesData(show: false),
          lineBarsData: [barData],
          lineTouchData: LineTouchData(
            touchTooltipData: tooltipData,
            getTouchedSpotIndicator: (barData, spotIndexes) => [
              TouchedSpotIndicatorData(
                const FlLine(color: Colors.red, strokeWidth: 1),
                FlDotData(
                  getDotPainter: (
                    spot,
                    xPercentage,
                    bar,
                    index, {
                    size,
                  }) =>
                      FlDotCirclePainter(
                    color: Colors.red,
                    // smaller first dot ensures we're actually iterating over
                    // the painters to get the largest dot height
                    radius: index == 0 ? smallerDotRadius : dotRadius,
                    strokeWidth: dotStrokeWidth,
                  ),
                ),
              ),
            ],
          ),
        );
        final mockCanvasWrapper = MockCanvasWrapper();
        when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
        when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

        final mockBuildContext = MockBuildContext();
        final mockUtils = MockUtils();
        Utils.changeInstance(mockUtils);
        when(mockUtils.getThemeAwareTextStyle(any, any))
            .thenAnswer((realInvocation) => textStyle1);
        when(mockUtils.calculateRotationOffset(any, any))
            .thenAnswer((realInvocation) => Offset.zero);
        final lineChartPainter = LineChartPainter();

        const dotHeight = (dotRadius + dotStrokeWidth) * 2;
        const dotXOffset = 20.0;
        const scaledSize = Size(200, 100);

        const dotVisibleXOffset = dotXOffset + (dotHeight / 2);
        final chartVirtualRect =
            const Offset(-dotVisibleXOffset, 0) & scaledSize;

        final indicators = ShowingTooltipIndicators([
          LineBarSpot(
            barData,
            0,
            barData.spots.first,
          ),
          LineBarSpot(
            barData,
            0,
            barData.spots[1],
          ),
        ]);

        final holder = PaintHolder<LineChartData>(
          data,
          data,
          TextScaler.noScaling,
          chartVirtualRect,
        );

        lineChartPainter.drawTouchTooltip(
          mockBuildContext,
          mockCanvasWrapper,
          tooltipData,
          barData.spots.first,
          indicators,
          holder,
        );

        verify(
          mockCanvasWrapper.drawRotated(
            size: anyNamed('size'),
            rotationOffset: anyNamed('rotationOffset'),
            drawOffset: anyNamed('drawOffset'),
            angle: anyNamed('angle'),
            drawCallback: anyNamed('drawCallback'),
          ),
        ).called(3);

        const dotHiddenXOffset = dotXOffset + (dotHeight / 2) + 0.1;
        final chartVirtualRect2 =
            const Offset(-dotHiddenXOffset, 0) & scaledSize;
        final holder2 = PaintHolder<LineChartData>(
          data,
          data,
          TextScaler.noScaling,
          chartVirtualRect2,
        );

        lineChartPainter.drawTouchTooltip(
          mockBuildContext,
          mockCanvasWrapper,
          tooltipData,
          barData.spots.first,
          indicators,
          holder2,
        );

        verifyNever(
          mockCanvasWrapper.drawRotated(
            size: anyNamed('size'),
            rotationOffset: anyNamed('rotationOffset'),
            drawOffset: anyNamed('drawOffset'),
            angle: anyNamed('angle'),
            drawCallback: anyNamed('drawCallback'),
          ),
        );
      },
    );
  });

  group('getBarLineXLength()', () {
    test('test 1', () {
      const viewSize = Size(100, 100);

      final barData = LineChartBarData(
        spots: const [
          FlSpot(1, 1),
          FlSpot(2, 2),
          FlSpot(3, 3),
          FlSpot(4, 4),
          FlSpot.nullSpot,
          FlSpot(5, 5),
        ],
      );

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final result = lineChartPainter.getBarLineXLength(
        barData,
        viewSize,
        holder,
      );
      expect(result, 40);
    });
  });

  group('handleTouch()', () {
    test('test 1', () {
      const viewSize = Size(100, 100);

      final lineChartBarData1 = LineChartBarData(
        show: false,
        spots: const [
          FlSpot(1, 1),
          FlSpot(4, 1),
          FlSpot(6, 1),
          FlSpot(8, 1),
        ],
        barWidth: 80,
        isStrokeCapRound: true,
        isStepLineChart: true,
        shadow: const Shadow(
          color: Color(0x0100FF00),
          offset: Offset(10, 15),
          blurRadius: 10,
        ),
      );

      final lineChartBarData2 = LineChartBarData(
        show: false,
        spots: const [
          FlSpot(1.1, 2),
          FlSpot(2, 2),
          FlSpot(3.5, 2),
          FlSpot(4.3, 2),
        ],
        barWidth: 80,
        isStrokeCapRound: true,
        isStepLineChart: true,
        shadow: const Shadow(
          color: Color(0x0100FF00),
          offset: Offset(10, 15),
          blurRadius: 10,
        ),
      );

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        lineBarsData: [lineChartBarData1, lineChartBarData2],
        showingTooltipIndicators: [],
        titlesData: const FlTitlesData(show: false),
        lineTouchData: const LineTouchData(
          touchSpotThreshold: 0.5,
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final touchResponse =
          lineChartPainter.handleTouch(const Offset(35, 0), viewSize, holder);
      expect(touchResponse, null);
    });

    test('test 2', () {
      const viewSize = Size(100, 100);

      final lineChartBarData1 = LineChartBarData(
        spots: const [
          FlSpot(1, 1),
          FlSpot(4, 1),
          FlSpot(6, 1),
          FlSpot(8, 1),
        ],
        barWidth: 80,
        isStrokeCapRound: true,
        isStepLineChart: true,
        shadow: const Shadow(
          color: Color(0x0100FF00),
          offset: Offset(10, 15),
          blurRadius: 10,
        ),
      );

      final lineChartBarData2 = LineChartBarData(
        spots: const [
          FlSpot(1.1, 2),
          FlSpot(2, 2),
          FlSpot(3.5, 2),
          FlSpot(4.3, 2),
        ],
        barWidth: 80,
        isStrokeCapRound: true,
        isStepLineChart: true,
        shadow: const Shadow(
          color: Color(0x0100FF00),
          offset: Offset(10, 15),
          blurRadius: 10,
        ),
      );

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        lineBarsData: [lineChartBarData1, lineChartBarData2],
        showingTooltipIndicators: [],
        titlesData: const FlTitlesData(show: false),
        lineTouchData: const LineTouchData(
          touchSpotThreshold: 5,
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      expect(
        lineChartPainter
            .handleTouch(const Offset(30, 0), viewSize, holder)!
            .length,
        1,
      );
      expect(
        lineChartPainter.handleTouch(
          const Offset(29.99, 0),
          viewSize,
          holder,
        ),
        null,
      );
      expect(
        lineChartPainter
            .handleTouch(const Offset(10, 0), viewSize, holder)!
            .length,
        2,
      );
    });

    test('test 3', () {
      const viewSize = Size(100, 100);

      final lineChartBarData1 = LineChartBarData(
        spots: const [
          FlSpot(1, 1),
          FlSpot(2, 1),
          FlSpot(3, 1),
          FlSpot(8, 1),
        ],
        barWidth: 80,
        isStrokeCapRound: true,
        isStepLineChart: true,
        shadow: const Shadow(
          color: Color(0x0100FF00),
          offset: Offset(10, 15),
          blurRadius: 10,
        ),
      );

      final lineChartBarData2 = LineChartBarData(
        spots: const [
          FlSpot(1.3, 1),
          FlSpot(2, 1),
          FlSpot(3, 1),
          FlSpot(4, 1),
        ],
        barWidth: 80,
        isStrokeCapRound: true,
        isStepLineChart: true,
        shadow: const Shadow(
          color: Color(0x0100FF00),
          offset: Offset(10, 15),
          blurRadius: 10,
        ),
      );

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        lineBarsData: [lineChartBarData1, lineChartBarData2],
        showingTooltipIndicators: [],
        titlesData: const FlTitlesData(show: false),
        lineTouchData: const LineTouchData(
          touchSpotThreshold: 5,
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);

      final result1 =
          lineChartPainter.handleTouch(const Offset(11, 0), viewSize, holder)!;
      expect(result1[0].barIndex, 0);
      expect(result1[1].barIndex, 1);

      final result2 =
          lineChartPainter.handleTouch(const Offset(12, 0), viewSize, holder)!;
      expect(result2[0].barIndex, 1);
      expect(result2[1].barIndex, 0);
    });
  });

  group('getNearestTouchedSpot()', () {
    test('test 1', () {
      const viewSize = Size(100, 100);

      final lineChartBarData1 = LineChartBarData(
        show: false,
        spots: const [
          FlSpot(1, 1),
          FlSpot(4, 1),
          FlSpot(6, 1),
          FlSpot(8, 1),
        ],
        barWidth: 80,
        isStrokeCapRound: true,
        isStepLineChart: true,
        shadow: const Shadow(
          color: Color(0x0100FF00),
          offset: Offset(10, 15),
          blurRadius: 10,
        ),
      );

      final lineChartBarData2 = LineChartBarData(
        show: false,
        spots: const [
          FlSpot(1.1, 2),
          FlSpot(2, 2),
          FlSpot(3.5, 2),
          FlSpot(4.3, 2),
        ],
        barWidth: 80,
        isStrokeCapRound: true,
        isStepLineChart: true,
        shadow: const Shadow(
          color: Color(0x0100FF00),
          offset: Offset(10, 15),
          blurRadius: 10,
        ),
      );

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        lineBarsData: [lineChartBarData1, lineChartBarData2],
        showingTooltipIndicators: [],
        titlesData: const FlTitlesData(show: false),
        lineTouchData: const LineTouchData(
          touchSpotThreshold: 0.5,
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final touchResponse = lineChartPainter.getNearestTouchedSpot(
        viewSize,
        const Offset(35, 0),
        data.lineBarsData[0],
        0,
        holder,
      );
      expect(touchResponse, null);

      final touchResponse2 = lineChartPainter.getNearestTouchedSpot(
        viewSize,
        const Offset(35, 0),
        data.lineBarsData[0],
        0,
        holder,
      );
      expect(touchResponse2, null);
    });

    test('test 2', () {
      const viewSize = Size(100, 100);

      final lineChartBarData1 = LineChartBarData(
        spots: const [
          FlSpot(1, 1),
          FlSpot(4, 1),
          FlSpot(6, 1),
          FlSpot(8, 1),
        ],
        barWidth: 80,
        isStrokeCapRound: true,
        isStepLineChart: true,
        shadow: const Shadow(
          color: Color(0x0100FF00),
          offset: Offset(10, 15),
          blurRadius: 10,
        ),
      );

      final lineChartBarData2 = LineChartBarData(
        spots: const [
          FlSpot(1.1, 2),
          FlSpot(2, 2),
          FlSpot(3.5, 2),
          FlSpot(4.3, 2),
        ],
        barWidth: 80,
        isStrokeCapRound: true,
        isStepLineChart: true,
        shadow: const Shadow(
          color: Color(0x0100FF00),
          offset: Offset(10, 15),
          blurRadius: 10,
        ),
      );

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        lineBarsData: [lineChartBarData1, lineChartBarData2],
        showingTooltipIndicators: [],
        titlesData: const FlTitlesData(show: false),
        lineTouchData: const LineTouchData(
          touchSpotThreshold: 5,
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      expect(
        lineChartPainter.getNearestTouchedSpot(
          viewSize,
          const Offset(30, 0),
          data.lineBarsData[0],
          0,
          holder,
        ),
        null,
      );
      final result1 = lineChartPainter.getNearestTouchedSpot(
        viewSize,
        const Offset(30, 0),
        data.lineBarsData[1],
        1,
        holder,
      );
      expect(result1!.barIndex, 1);
      expect(result1.spotIndex, 2);

      expect(
        lineChartPainter.getNearestTouchedSpot(
          viewSize,
          const Offset(29.99, 0),
          data.lineBarsData[0],
          0,
          holder,
        ),
        null,
      );
      expect(
        lineChartPainter.getNearestTouchedSpot(
          viewSize,
          const Offset(29.99, 0),
          data.lineBarsData[1],
          1,
          holder,
        ),
        null,
      );

      final result2 = lineChartPainter.getNearestTouchedSpot(
        viewSize,
        const Offset(10, 0),
        data.lineBarsData[0],
        0,
        holder,
      );
      expect(result2!.barIndex, 0);
      expect(result2.spotIndex, 0);

      final result3 = lineChartPainter.getNearestTouchedSpot(
        viewSize,
        const Offset(10, 0),
        data.lineBarsData[1],
        1,
        holder,
      );
      expect(result3!.barIndex, 1);
      expect(result3.spotIndex, 0);
    });

    test('test 3', () {
      const viewSize = Size(100, 100);

      final lineChartBarData1 = LineChartBarData(
        spots: const [
          FlSpot(1, 1),
          FlSpot(4, 1),
          FlSpot(6, 4),
          FlSpot(8, 1),
        ],
        barWidth: 80,
        isStrokeCapRound: true,
        isStepLineChart: true,
        shadow: const Shadow(
          color: Color(0x0100FF00),
          offset: Offset(10, 15),
          blurRadius: 10,
        ),
      );

      final lineChartBarData2 = LineChartBarData(
        spots: const [
          FlSpot(1.1, 4),
          FlSpot(2, 4),
          FlSpot(3.5, 1),
          FlSpot(4.3, 4),
        ],
        barWidth: 80,
        isStrokeCapRound: true,
        isStepLineChart: true,
        shadow: const Shadow(
          color: Color(0x0100FF00),
          offset: Offset(10, 15),
          blurRadius: 10,
        ),
      );

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        lineBarsData: [lineChartBarData1, lineChartBarData2],
        showingTooltipIndicators: [],
        titlesData: const FlTitlesData(show: false),
        lineTouchData: LineTouchData(
          distanceCalculator: (a, b) {
            final dx = a.dx - b.dx;
            final dy = a.dy - b.dy;
            return math.sqrt(dx * dx + dy * dy);
          },
          touchSpotThreshold: 5,
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      expect(
        lineChartPainter.getNearestTouchedSpot(
          viewSize,
          const Offset(30, 0),
          data.lineBarsData[0],
          0,
          holder,
        ),
        null,
      );
      final result1 = lineChartPainter.getNearestTouchedSpot(
        viewSize,
        const Offset(60, 65),
        data.lineBarsData[0],
        0,
        holder,
      );
      expect(result1!.barIndex, 0);
      expect(result1.spotIndex, 2);

      expect(
        lineChartPainter.getNearestTouchedSpot(
          viewSize,
          const Offset(60, 65.01),
          data.lineBarsData[0],
          0,
          holder,
        ),
        null,
      );
      expect(
        lineChartPainter.getNearestTouchedSpot(
          viewSize,
          const Offset(29.99, 0),
          data.lineBarsData[1],
          1,
          holder,
        ),
        null,
      );

      final result2 = lineChartPainter.getNearestTouchedSpot(
        viewSize,
        const Offset(63.5, 63.5),
        data.lineBarsData[0],
        0,
        holder,
      );
      expect(result2!.barIndex, 0);
      expect(result2.spotIndex, 2);
    });
  });

  group('drawGrid()', () {
    test('test 1 - none', () {
      const viewSize = Size(20, 100);

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        titlesData: const FlTitlesData(show: false),
        gridData: const FlGridData(
          show: false,
          horizontalInterval: 2,
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final mockUtils = MockUtils();
      Utils.changeInstance(mockUtils);
      when(mockUtils.getBestInitialIntervalValue(any, any, any))
          .thenAnswer((realInvocation) => 0);

      lineChartPainter.drawGrid(mockCanvasWrapper, holder);
      verifyNever(mockCanvasWrapper.drawDashedLine(any, any, any, any));
    });

    test('test 2 - horizontal', () {
      const viewSize = Size(20, 100);

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        titlesData: const FlTitlesData(show: false),
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: 2,
          checkToShowHorizontalLine: (value) => value != 2 && value != 8,
          getDrawingHorizontalLine: (value) {
            if (value == 4) {
              return const FlLine(
                color: MockData.color1,
                strokeWidth: 11,
                dashArray: [1, 1],
              );
            } else if (value == 6) {
              return const FlLine(
                color: MockData.color2,
                strokeWidth: 22,
                dashArray: [2, 2],
              );
            } else {
              throw StateError("We shouldn't draw these lines");
            }
          },
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final mockUtils = MockUtils();
      Utils.changeInstance(mockUtils);
      when(mockUtils.getBestInitialIntervalValue(any, any, any))
          .thenAnswer((realInvocation) => 0);

      final results = <Map<String, dynamic>>[];
      when(
        mockCanvasWrapper.drawDashedLine(
          captureAny,
          captureAny,
          captureAny,
          captureAny,
        ),
      ).thenAnswer((inv) {
        results.add({
          'from': inv.positionalArguments[0] as Offset,
          'to': inv.positionalArguments[1] as Offset,
          'paint_color': (inv.positionalArguments[2] as Paint).color,
          'paint_stroke_width':
              (inv.positionalArguments[2] as Paint).strokeWidth,
          'dash_array': inv.positionalArguments[3] as List<int>,
        });
      });

      lineChartPainter.drawGrid(mockCanvasWrapper, holder);
      expect(results.length, 2);

      expect(results[0]['from'], const Offset(0, 60));
      expect(results[0]['to'], const Offset(20, 60));
      expect(results[0]['paint_color'], isSameColorAs(MockData.color1));
      expect(results[0]['paint_stroke_width'], 11);
      expect(results[0]['dash_array'], [1, 1]);

      expect(results[1]['from'], const Offset(0, 40));
      expect(results[1]['to'], const Offset(20, 40));
      expect(results[1]['paint_color'], isSameColorAs(MockData.color2));
      expect(results[1]['paint_stroke_width'], 22);
      expect(results[1]['dash_array'], [2, 2]);
    });

    test('test 3 - vertical', () {
      const viewSize = Size(100, 20);

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        titlesData: const FlTitlesData(show: false),
        gridData: FlGridData(
          drawHorizontalLine: false,
          verticalInterval: 2,
          checkToShowVerticalLine: (value) => value != 2 && value != 8,
          getDrawingVerticalLine: (value) {
            if (value == 4) {
              return const FlLine(
                color: MockData.color1,
                strokeWidth: 11,
                dashArray: [1, 1],
              );
            } else if (value == 6) {
              return const FlLine(
                color: MockData.color2,
                strokeWidth: 22,
                dashArray: [2, 2],
              );
            } else {
              throw StateError("We shouldn't draw these lines");
            }
          },
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final mockUtils = MockUtils();
      Utils.changeInstance(mockUtils);
      when(mockUtils.getBestInitialIntervalValue(any, any, any))
          .thenAnswer((realInvocation) => 0);

      final results = <Map<String, dynamic>>[];
      when(
        mockCanvasWrapper.drawDashedLine(
          captureAny,
          captureAny,
          captureAny,
          captureAny,
        ),
      ).thenAnswer((inv) {
        results.add({
          'from': inv.positionalArguments[0] as Offset,
          'to': inv.positionalArguments[1] as Offset,
          'paint_color': (inv.positionalArguments[2] as Paint).color,
          'paint_stroke_width':
              (inv.positionalArguments[2] as Paint).strokeWidth,
          'dash_array': inv.positionalArguments[3] as List<int>,
        });
      });

      lineChartPainter.drawGrid(mockCanvasWrapper, holder);
      expect(results.length, 2);

      expect(results[0]['from'], const Offset(40, 0));
      expect(results[0]['to'], const Offset(40, 20));
      expect(results[0]['paint_color'], isSameColorAs(MockData.color1));
      expect(results[0]['paint_stroke_width'], 11);
      expect(results[0]['dash_array'], [1, 1]);

      expect(results[1]['from'], const Offset(60, 0));
      expect(results[1]['to'], const Offset(60, 20));
      expect(results[1]['paint_color'], isSameColorAs(MockData.color2));
      expect(results[1]['paint_stroke_width'], 22);
      expect(results[1]['dash_array'], [2, 2]);
    });

    test('test 4 - both', () {
      const viewSize = Size(100, 20);

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final mockUtils = MockUtils();
      Utils.changeInstance(mockUtils);
      when(mockUtils.getEfficientInterval(any, any))
          .thenAnswer((realInvocation) => 3);
      when(mockUtils.getBestInitialIntervalValue(any, any, any))
          .thenAnswer((realInvocation) => 0);

      lineChartPainter.drawGrid(mockCanvasWrapper, holder);
      verify(mockCanvasWrapper.drawDashedLine(any, any, any, any)).called(6);
    });
  });

  group('drawBackground()', () {
    test('test 1', () {
      const viewSize = Size(20, 100);

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        titlesData: const FlTitlesData(show: false),
        backgroundColor: MockData.color1.withValues(alpha: 0),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      lineChartPainter.drawBackground(mockCanvasWrapper, holder);
      verifyNever(mockCanvasWrapper.drawRect(any, any));
    });

    test('test 2', () {
      const viewSize = Size(20, 100);

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        titlesData: const FlTitlesData(show: false),
        backgroundColor: MockData.color1,
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      lineChartPainter.drawBackground(mockCanvasWrapper, holder);
      final result = verify(
        mockCanvasWrapper.drawRect(
          const Rect.fromLTRB(0, 0, 20, 100),
          captureAny,
        ),
      );
      expect(result.callCount, 1);
      expect(
        (result.captured.single as Paint).color,
        isSameColorAs(MockData.color1),
      );
    });
  });

  group('drawRangeAnnotation()', () {
    test('test 1 - none', () {
      const viewSize = Size(20, 100);

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        titlesData: const FlTitlesData(show: false),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      lineChartPainter.drawRangeAnnotation(mockCanvasWrapper, holder);
      verifyNever(mockCanvasWrapper.drawRect(any, any));
    });

    test('test 2 - horizontal', () {
      const viewSize = Size(20, 100);

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        titlesData: const FlTitlesData(show: false),
        rangeAnnotations: RangeAnnotations(
          horizontalRangeAnnotations: [
            HorizontalRangeAnnotation(y1: 4, y2: 10, color: MockData.color1),
            HorizontalRangeAnnotation(y1: 12, y2: 14, color: MockData.color2),
          ],
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final results = <Map<String, dynamic>>[];
      when(mockCanvasWrapper.drawRect(captureAny, captureAny))
          .thenAnswer((inv) {
        results.add({
          'rect': inv.positionalArguments[0] as Rect,
          'paint_color': (inv.positionalArguments[1] as Paint).color,
        });
      });

      lineChartPainter.drawRangeAnnotation(mockCanvasWrapper, holder);
      expect(results.length, 2);

      expect(results[0]['rect'], const Rect.fromLTRB(0, 0, 20, 60));
      expect(results[0]['paint_color'], isSameColorAs(MockData.color1));

      expect(results[1]['rect'], const Rect.fromLTRB(0, -40, 20, -20));
      expect(results[1]['paint_color'], isSameColorAs(MockData.color2));
    });

    test('test 3 - vertical', () {
      const viewSize = Size(20, 100);

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        titlesData: const FlTitlesData(show: false),
        rangeAnnotations: RangeAnnotations(
          verticalRangeAnnotations: [
            VerticalRangeAnnotation(x1: 1, x2: 2, color: MockData.color1),
            VerticalRangeAnnotation(x1: 4, x2: 5, color: MockData.color2),
          ],
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());

      final results = <Map<String, dynamic>>[];
      when(mockCanvasWrapper.drawRect(captureAny, captureAny))
          .thenAnswer((inv) {
        results.add({
          'rect': inv.positionalArguments[0] as Rect,
          'paint_color': (inv.positionalArguments[1] as Paint).color,
        });
      });

      lineChartPainter.drawRangeAnnotation(mockCanvasWrapper, holder);
      expect(results.length, 2);

      expect(results[0]['rect'], const Rect.fromLTRB(2, 0, 4, 100));
      expect(results[0]['paint_color'], isSameColorAs(MockData.color1));

      expect(results[1]['rect'], const Rect.fromLTRB(8, 0, 10, 100));
      expect(results[1]['paint_color'], isSameColorAs(MockData.color2));
    });

    test('test 4 - both', () {
      const viewSize = Size(20, 100);

      final data = LineChartData(
        minY: 0,
        maxY: 10,
        minX: 0,
        maxX: 10,
        titlesData: const FlTitlesData(show: false),
        rangeAnnotations: RangeAnnotations(
          horizontalRangeAnnotations: [
            HorizontalRangeAnnotation(y1: 4, y2: 10, color: MockData.color1),
            HorizontalRangeAnnotation(y1: 12, y2: 14, color: MockData.color2),
          ],
          verticalRangeAnnotations: [
            VerticalRangeAnnotation(x1: 1, x2: 2, color: MockData.color1),
            VerticalRangeAnnotation(x1: 4, x2: 5, color: MockData.color2),
          ],
        ),
      );

      final lineChartPainter = LineChartPainter();
      final holder =
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling);
      final mockCanvasWrapper = MockCanvasWrapper();
      when(mockCanvasWrapper.size).thenAnswer((realInvocation) => viewSize);
      when(mockCanvasWrapper.canvas).thenReturn(MockCanvas());
      lineChartPainter.drawRangeAnnotation(mockCanvasWrapper, holder);

      verify(mockCanvasWrapper.drawRect(captureAny, captureAny)).called(4);
    });
  });
}

typedef _Call = (String, List<double>);
typedef _Segment = (Offset, Offset, Offset, Offset);

class _RecordingPath implements Path {
  final calls = <_Call>[];

  @override
  void moveTo(double x, double y) => calls.add(('moveTo', [x, y]));

  @override
  void lineTo(double x, double y) => calls.add(('lineTo', [x, y]));

  @override
  void cubicTo(
    double x1,
    double y1,
    double x2,
    double y2,
    double x3,
    double y3,
  ) =>
      calls.add(('cubicTo', [x1, y1, x2, y2, x3, y3]));

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnsupportedError('${invocation.memberName}');
}

class _Data {
  _Data(
    this.name,
    this.spots, {
    required this.minX,
    required this.maxX,
    required this.minY,
    required this.maxY,
    this.size = const Size(334, 300),
  });

  final String name;
  final List<FlSpot> spots;
  final double minX;
  final double maxX;
  final double minY;
  final double maxY;
  final Size size;

  _Data get reversed => _Data(
        '$name reversed',
        spots.reversed.toList(),
        minX: minX,
        maxX: maxX,
        minY: minY,
        maxY: maxY,
        size: size,
      );

  List<_Data> get bothWays => [this, reversed];
}

final _issue1722 = _Data(
  '1722',
  const [
    FlSpot(1, 1),
    FlSpot(2, 1),
    FlSpot(20, 1),
    FlSpot(21, 2),
    FlSpot(22, 3),
  ],
  minX: 1,
  maxX: 22,
  minY: 0,
  maxY: 4,
);

final _peak = _Data(
  'peak',
  const [FlSpot.zero, FlSpot(1, 10), FlSpot(2, 8), FlSpot(3, 0)],
  minX: 0,
  maxX: 3,
  minY: 0,
  maxY: 12,
);

final _salesPerHour = _Data(
  'salesPerHour',
  const [
    FlSpot.zero,
    FlSpot(1, 0),
    FlSpot(2, 0),
    FlSpot(3, 5),
    FlSpot(4, 20),
    FlSpot(5, 3),
    FlSpot(6, 0),
    FlSpot(7, 0),
  ],
  minX: 0,
  maxX: 7,
  minY: 0,
  maxY: 25,
);

final _percent = _Data(
  'percent',
  const [
    FlSpot(0, 100),
    FlSpot(1, 100),
    FlSpot(2, 40),
    FlSpot(3, 0),
    FlSpot(4, 0),
    FlSpot(5, 60),
    FlSpot(6, 100),
  ],
  minX: 0,
  maxX: 6,
  minY: 0,
  maxY: 100,
);

final _stairs = _Data(
  'stairs',
  const [
    FlSpot(0, 1),
    FlSpot(1, 1),
    FlSpot(2, 1),
    FlSpot(3, 5),
    FlSpot(4, 5),
    FlSpot(5, 5),
    FlSpot(6, 2),
    FlSpot(7, 2),
    FlSpot(8, 2),
    FlSpot(9, 6),
    FlSpot(10, 6),
  ],
  minX: 0,
  maxX: 10,
  minY: 0,
  maxY: 7,
);

final _monoFall = _Data(
  'monoFall',
  const [FlSpot(0, 10), FlSpot(1, 9), FlSpot(2, 1), FlSpot(3, 0)],
  minX: 0,
  maxX: 3,
  minY: 0,
  maxY: 10,
);

final _sample2 = _Data(
  'sample2',
  const [
    FlSpot(0, 3),
    FlSpot(2.6, 2),
    FlSpot(4.9, 5),
    FlSpot(6.8, 3.1),
    FlSpot(8, 4),
    FlSpot(9.5, 3),
    FlSpot(11, 4),
  ],
  minX: 0,
  maxX: 11,
  minY: 0,
  maxY: 6,
);

final _unevenFall = _Data(
  'unevenFall',
  const [FlSpot(0, 10), FlSpot(1, 9), FlSpot(10, 0), FlSpot(11, 0.5)],
  minX: 0,
  maxX: 11,
  minY: 0,
  maxY: 10,
);

final _nonMonoX = _Data(
  'nonMonoX',
  const [FlSpot.zero, FlSpot(2, 1), FlSpot(1, 2), FlSpot(3, 3)],
  minX: 0,
  maxX: 3,
  minY: 0,
  maxY: 3,
);

final _dupXStairs = _Data(
  'dupXStairs',
  const [FlSpot.zero, FlSpot(1, 0), FlSpot(1, 5), FlSpot(2, 5), FlSpot(3, 5)],
  minX: 0,
  maxX: 3,
  minY: 0,
  maxY: 6,
);

final _tinyMiddle = _Data(
  'tinyMiddle',
  const [FlSpot.zero, FlSpot(1, 2), FlSpot(1.004, 2), FlSpot(2, 0)],
  minX: 0,
  maxX: 2,
  minY: 0,
  maxY: 3,
);

final _duplicateSpot = _Data(
  'duplicateSpot',
  const [FlSpot.zero, FlSpot(1, 2), FlSpot(1, 2), FlSpot(2, 0)],
  minX: 0,
  maxX: 2,
  minY: 0,
  maxY: 3,
);

final _duplicateLast = _Data(
  'duplicateLast',
  const [FlSpot.zero, FlSpot(1, 2), FlSpot(2, 0), FlSpot(2, 0)],
  minX: 0,
  maxX: 2,
  minY: 0,
  maxY: 3,
);

final _denseRise40 = _Data(
  'denseRise40',
  [for (var i = 0; i < 40; i++) FlSpot(i.toDouble(), 2.5 * i)],
  minX: 0,
  maxX: 39,
  minY: 0,
  maxY: 100,
  size: const Size(334, 600),
);

final List<(_Data, double, bool)> _cubicTensionCases = [
  (_sample2, 0.35, false),
  (_percent, 0.35, false),
  (_issue1722, 0.5, true),
  (_stairs, 0.35, true),
];

PaintHolder<LineChartData> _holder(_Data data) {
  final chartData = LineChartData(
    minX: data.minX,
    maxX: data.maxX,
    minY: data.minY,
    maxY: data.maxY,
  );
  return PaintHolder<LineChartData>(
    chartData,
    chartData,
    TextScaler.noScaling,
  );
}

List<Offset> _pixels(_Data data) {
  final painter = LineChartPainter();
  final holder = _holder(data);
  return [
    for (final spot in data.spots)
      Offset(
        painter.getPixelX(spot.x, data.size, holder),
        painter.getPixelY(spot.y, data.size, holder),
      ),
  ];
}

Path _draw(_Data data, LineChartBarData bar, {Path? appendToPath}) =>
    LineChartPainter().generateNormalBarPath(
      data.size,
      bar,
      bar.spots,
      _holder(data),
      appendToPath: appendToPath,
    );

List<_Call> _record(_Data data, LineChartBarData bar) {
  final path = _RecordingPath();
  _draw(data, bar, appendToPath: path);
  return path.calls;
}

List<_Call> _mainCubicTensionCalls(
  List<Offset> points,
  double smoothness, {
  bool prevent = false,
  double threshold = 10,
}) {
  final calls = <_Call>[
    ('lineTo', [points.first.dx, points.first.dy]),
  ];
  var temp = Offset.zero;
  for (var i = 1; i < points.length; i++) {
    final current = points[i];
    final previous = points[i - 1];
    final next = points[i + 1 < points.length ? i + 1 : i];
    final controlPoint1 = previous + temp;
    temp = ((next - previous) / 2) * smoothness;
    if (prevent) {
      if ((next - current).dy <= threshold ||
          (current - previous).dy <= threshold) {
        temp = Offset(temp.dx, 0);
      }
      if ((next - current).dx <= threshold ||
          (current - previous).dx <= threshold) {
        temp = Offset(0, temp.dy);
      }
    }
    final controlPoint2 = current - temp;
    calls.add(
      (
        'cubicTo',
        [
          controlPoint1.dx,
          controlPoint1.dy,
          controlPoint2.dx,
          controlPoint2.dy,
          current.dx,
          current.dy,
        ],
      ),
    );
  }
  return calls;
}

void _expectCalls(
  List<_Call> actual,
  List<_Call> expected, {
  required String reason,
  double tolerance = 0,
}) {
  expect(
    actual.map((call) => call.$1),
    expected.map((call) => call.$1),
    reason: reason,
  );
  for (var i = 0; i < actual.length; i++) {
    expect(actual[i].$2.length, expected[i].$2.length, reason: reason);
    for (var j = 0; j < actual[i].$2.length; j++) {
      expect(
        actual[i].$2[j],
        closeTo(expected[i].$2[j], tolerance),
        reason: '$reason, call $i',
      );
    }
  }
}

List<_Segment> _segments(List<_Call> calls) {
  var start = Offset(calls.first.$2[0], calls.first.$2[1]);
  final segments = <_Segment>[];
  for (final (name, args) in calls.skip(1)) {
    final segment = name == 'cubicTo'
        ? (
            start,
            Offset(args[0], args[1]),
            Offset(args[2], args[3]),
            Offset(args[4], args[5]),
          )
        : (start, start, Offset(args[0], args[1]), Offset(args[0], args[1]));
    segments.add(segment);
    start = segment.$4;
  }
  return segments;
}

void _expectInsideSegmentBoxes(List<_Call> calls, String reason) {
  for (final (p0, cp1, cp2, p3) in _segments(calls)) {
    for (final cp in [cp1, cp2]) {
      expect(cp.isFinite, isTrue, reason: reason);
      expect(
        cp.dx,
        inInclusiveRange(
          math.min(p0.dx, p3.dx) - 1e-9,
          math.max(p0.dx, p3.dx) + 1e-9,
        ),
        reason: reason,
      );
      expect(
        cp.dy,
        inInclusiveRange(
          math.min(p0.dy, p3.dy) - 1e-9,
          math.max(p0.dy, p3.dy) + 1e-9,
        ),
        reason: reason,
      );
    }
  }
}

List<(Offset, Offset)> _handlesOfInnerSpots(List<_Call> calls) {
  final segments = _segments(calls);
  return [
    for (var i = 0; i + 1 < segments.length; i++)
      (
        segments[i].$4 - segments[i].$3,
        segments[i + 1].$2 - segments[i].$4,
      ),
  ];
}
