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

  group('extra line labels with clipData (#1425)', () {
    final utilsMainInstance = Utils();

    setUp(() {
      final mockUtils = MockUtils();
      Utils.changeInstance(mockUtils);
      when(mockUtils.getThemeAwareTextStyle(any, any))
          .thenAnswer((inv) => inv.positionalArguments[1] as TextStyle);
      when(mockUtils.radians(any)).thenAnswer(
        (inv) => (inv.positionalArguments[0] as double) * math.pi / 180,
      );
    });

    tearDown(() => Utils.changeInstance(utilsMainInstance));

    final bar = LineChartBarData(
      spots: const [FlSpot.zero, FlSpot(10, 10)],
      dotData: const FlDotData(show: false),
    );

    HorizontalLineLabel horizontalLabel(
      String text, [
      LabelDirection direction = LabelDirection.horizontal,
    ]) =>
        HorizontalLineLabel(
          show: true,
          labelResolver: (_) => text,
          direction: direction,
        );

    VerticalLineLabel verticalLabel(
      String text, [
      LabelDirection direction = LabelDirection.horizontal,
    ]) =>
        VerticalLineLabel(
          show: true,
          labelResolver: (_) => text,
          direction: direction,
        );

    MockCanvasWrapper canvasWrapperLoggingTo(List<Object> log, Size size) {
      final canvasWrapper = MockCanvasWrapper();
      when(canvasWrapper.size).thenAnswer((_) => size);
      when(canvasWrapper.canvas).thenReturn(MockCanvas());
      when(canvasWrapper.save()).thenAnswer((_) => log.add('save'));
      when(canvasWrapper.restore()).thenAnswer((_) => log.add('restore'));
      when(canvasWrapper.clipRect(any)).thenAnswer(
        (inv) => log.add(inv.positionalArguments[0] as Rect),
      );
      when(canvasWrapper.drawText(any, any, any)).thenAnswer(
        (inv) => log.add(
          (inv.positionalArguments[0] as TextPainter).text!.toPlainText(),
        ),
      );
      return canvasWrapper;
    }

    test('keeps the drawing order of the labels', () {
      const viewSize = Size(200, 200);
      final indicatorDot = FlDotCirclePainter(radius: 7);
      for (final extraLinesOnTop in [false, true]) {
        final data = LineChartData(
          minX: 0,
          maxX: 10,
          minY: 0,
          maxY: 10,
          clipData: const FlClipData.all(),
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          lineBarsData: [
            bar.copyWith(showingIndicators: [1]),
          ],
          lineTouchData: LineTouchData(
            getTouchedSpotIndicator: (barData, indexes) => indexes
                .map(
                  (_) => TouchedSpotIndicatorData(
                    const FlLine(),
                    FlDotData(
                      getDotPainter: (_, __, ___, ____) => indicatorDot,
                    ),
                  ),
                )
                .toList(),
          ),
          extraLinesData: ExtraLinesData(
            extraLinesOnTop: extraLinesOnTop,
            horizontalLines: [
              HorizontalLine(
                y: 2,
                dashArray: [1, 1],
                label: horizontalLabel('h1'),
              ),
              HorizontalLine(
                y: 4,
                dashArray: [2, 2],
                label: horizontalLabel('h2'),
              ),
            ],
            verticalLines: [
              VerticalLine(x: 5, dashArray: [3, 3], label: verticalLabel('v')),
            ],
          ),
        );
        final canvasWrapper = MockCanvasWrapper();
        when(canvasWrapper.size).thenAnswer((_) => viewSize);
        when(canvasWrapper.canvas).thenReturn(MockCanvas());

        LineChartPainter().paint(
          MockBuildContext(),
          canvasWrapper,
          PaintHolder<LineChartData>(data, data, TextScaler.noScaling),
        );

        Matcher text(String value) => isA<TextPainter>()
            .having((tp) => tp.text!.toPlainText(), 'text', value);
        if (extraLinesOnTop) {
          verifyInOrder([
            canvasWrapper.drawPath(any, any),
            canvasWrapper.drawDashedLine(any, any, any, [1, 1]),
            canvasWrapper.drawText(argThat(text('h1')), any, any),
            canvasWrapper.drawDashedLine(any, any, any, [2, 2]),
            canvasWrapper.drawText(argThat(text('h2')), any, any),
            canvasWrapper.drawDashedLine(any, any, any, [3, 3]),
            canvasWrapper.drawText(argThat(text('v')), any, any),
            canvasWrapper.drawDot(indicatorDot, any, any),
          ]);
        } else {
          verifyInOrder([
            canvasWrapper.drawDashedLine(any, any, any, [1, 1]),
            canvasWrapper.drawText(argThat(text('h1')), any, any),
            canvasWrapper.drawDashedLine(any, any, any, [2, 2]),
            canvasWrapper.drawText(argThat(text('h2')), any, any),
            canvasWrapper.drawDashedLine(any, any, any, [3, 3]),
            canvasWrapper.drawText(argThat(text('v')), any, any),
            canvasWrapper.drawPath(any, any),
            canvasWrapper.drawDot(indicatorDot, any, any),
          ]);
        }
      }
    });

    test('clips each label to the widget on the sides clipData clips', () {
      const viewSize = Size(200, 200);
      const reservedTitles = FlTitlesData(
        leftTitles: AxisTitles(
          sideTitles: SideTitles(showTitles: true, reservedSize: 40),
        ),
        topTitles: AxisTitles(
          sideTitles: SideTitles(showTitles: true, reservedSize: 44),
        ),
        rightTitles: AxisTitles(
          sideTitles: SideTitles(showTitles: true, reservedSize: 20),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(showTitles: true, reservedSize: 32),
        ),
      );
      final visibleBorder = FlBorderData(border: Border.all(width: 4));
      final transparentBorder = FlBorderData(
        border: Border.all(color: const Color(0x00000000), width: 4),
      );
      const top =
          FlClipData(top: true, bottom: false, left: false, right: false);
      const largest = Rect.largest;

      LineChartData data(
        FlClipData clip,
        FlBorderData borderData, [
        FlTitlesData titlesData = reservedTitles,
      ]) =>
          LineChartData(
            minX: 0,
            maxX: 10,
            minY: 0,
            maxY: 10,
            clipData: clip,
            borderData: borderData,
            titlesData: titlesData,
            gridData: const FlGridData(show: false),
            lineBarsData: [bar],
            extraLinesData: ExtraLinesData(
              horizontalLines: [
                HorizontalLine(y: 5, label: horizontalLabel('h')),
              ],
            ),
          );

      final cases = <String, (LineChartData, LineChartData, Rect)>{
        'all, visible border': (
          data(const FlClipData.all(), visibleBorder),
          data(const FlClipData.all(), visibleBorder),
          const Rect.fromLTRB(-44, -48, 224, 236),
        ),
        'vertical, visible border': (
          data(const FlClipData.vertical(), visibleBorder),
          data(const FlClipData.vertical(), visibleBorder),
          Rect.fromLTRB(largest.left, -48, largest.right, 236),
        ),
        'horizontal, visible border': (
          data(const FlClipData.horizontal(), visibleBorder),
          data(const FlClipData.horizontal(), visibleBorder),
          Rect.fromLTRB(-44, largest.top, 224, largest.bottom),
        ),
        'top, visible border': (
          data(top, visibleBorder),
          data(top, visibleBorder),
          Rect.fromLTRB(largest.left, -48, largest.right, largest.bottom),
        ),
        'all, transparent border': (
          data(const FlClipData.all(), transparentBorder),
          data(const FlClipData.all(), transparentBorder),
          const Rect.fromLTRB(-40, -44, 220, 232),
        ),
        'vertical, transparent border': (
          data(const FlClipData.vertical(), transparentBorder),
          data(const FlClipData.vertical(), transparentBorder),
          Rect.fromLTRB(largest.left, -44, largest.right, 232),
        ),
        'horizontal, transparent border': (
          data(const FlClipData.horizontal(), transparentBorder),
          data(const FlClipData.horizontal(), transparentBorder),
          Rect.fromLTRB(-40, largest.top, 220, largest.bottom),
        ),
        'top, transparent border': (
          data(top, transparentBorder),
          data(top, transparentBorder),
          Rect.fromLTRB(largest.left, -44, largest.right, largest.bottom),
        ),
        'all, animating to other titles': (
          data(
            const FlClipData.all(),
            visibleBorder,
            const FlTitlesData(
              leftTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: true, reservedSize: 10),
              ),
              topTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: true, reservedSize: 10),
              ),
              rightTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: true, reservedSize: 10),
              ),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(showTitles: true, reservedSize: 10),
              ),
            ),
          ),
          data(const FlClipData.all(), visibleBorder),
          const Rect.fromLTRB(-44, -48, 224, 236),
        ),
      };

      for (final entry in cases.entries) {
        final (current, target, labelClip) = entry.value;
        final log = <Object>[];
        LineChartPainter().paint(
          MockBuildContext(),
          canvasWrapperLoggingTo(log, viewSize),
          PaintHolder<LineChartData>(current, target, TextScaler.noScaling),
        );

        expect(log, hasLength(12), reason: entry.key);
        final [_, lineClip, borderClip, ...] = log;
        expect(
          log,
          [
            'save',
            lineClip,
            borderClip,
            'restore',
            'save',
            labelClip,
            'h',
            'restore',
            'save',
            lineClip,
            borderClip,
            'restore',
          ],
          reason: entry.key,
        );
        expect(lineClip, const Rect.fromLTRB(0, -40, 240, 200));
        expect((log[5] as Rect).isFinite, isTrue, reason: entry.key);
      }
    });

    test('leaves the canvas save count as it found it with labels', () {
      const viewSize = Size(200, 200);
      const clips = {
        'all': FlClipData.all(),
        'none': FlClipData.none(),
        'top': FlClipData(top: true, bottom: false, left: false, right: false),
      };
      final unbalanced = <String>[];
      for (final clip in clips.entries) {
        for (final extraLinesOnTop in [true, false]) {
          for (final zoom in [false, true]) {
            final data = LineChartData(
              clipData: clip.value,
              minX: 0,
              maxX: 10,
              minY: 0,
              maxY: 10,
              gridData: const FlGridData(show: false),
              lineBarsData: [bar],
              extraLinesData: ExtraLinesData(
                extraLinesOnTop: extraLinesOnTop,
                horizontalLines: [
                  HorizontalLine(y: 2, label: horizontalLabel('h')),
                  HorizontalLine(
                    y: 4,
                    label: horizontalLabel(
                      'h mirrored',
                      LabelDirection.horizontalMirrored,
                    ),
                  ),
                ],
                verticalLines: [
                  VerticalLine(
                    x: 3,
                    label: verticalLabel('v', LabelDirection.vertical),
                  ),
                  VerticalLine(
                    x: 6,
                    label: verticalLabel(
                      'v mirrored',
                      LabelDirection.verticalMirrored,
                    ),
                  ),
                ],
              ),
            );
            final recorder = PictureRecorder();
            final canvas = Canvas(recorder)
              ..save()
              ..translate(10, 10);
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
              unbalanced.add(
                'clip=${clip.key} onTop=$extraLinesOnTop zoom=$zoom delta=$delta',
              );
            }
            canvas.restore();
            recorder.endRecording();
          }
        }
      }
      expect(unbalanced, isEmpty);
    });

    test('does not clip the labels of a zoomed chart', () {
      const viewSize = Size(200, 200);
      final data = LineChartData(
        minX: 0,
        maxX: 10,
        minY: 0,
        maxY: 10,
        clipData: const FlClipData.all(),
        gridData: const FlGridData(show: false),
        lineBarsData: [bar],
        extraLinesData: ExtraLinesData(
          horizontalLines: [HorizontalLine(y: 5, label: horizontalLabel('h'))],
          verticalLines: [VerticalLine(x: 5, label: verticalLabel('v'))],
        ),
      );
      final log = <Object>[];
      LineChartPainter().paint(
        MockBuildContext(),
        canvasWrapperLoggingTo(log, viewSize),
        PaintHolder<LineChartData>(
          data,
          data,
          TextScaler.noScaling,
          Offset.zero & const Size(400, 400),
        ),
      );

      expect(log, [
        'save',
        Offset.zero & viewSize,
        'restore',
        'h',
        'v',
        'save',
        Offset.zero & viewSize,
        'restore',
      ]);
    });
  });
}
