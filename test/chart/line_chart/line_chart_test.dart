import 'dart:math' as math;
import 'dart:typed_data';

import 'package:fl_chart/src/chart/base/axis_chart/axis_chart_data.dart';
import 'package:fl_chart/src/chart/base/axis_chart/axis_chart_scaffold_widget.dart';
import 'package:fl_chart/src/chart/base/axis_chart/scale_axis.dart';
import 'package:fl_chart/src/chart/base/axis_chart/transformation_config.dart';
import 'package:fl_chart/src/chart/base/base_chart/base_chart_data.dart';
import 'package:fl_chart/src/chart/line_chart/line_chart.dart';
import 'package:fl_chart/src/chart/line_chart/line_chart_data.dart';
import 'package:fl_chart/src/chart/line_chart/line_chart_renderer.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget createTestWidget({
    required LineChart chart,
  }) {
    return MaterialApp(
      home: chart,
    );
  }

  group('LineChart', () {
    testWidgets('has correct default values', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          chart: LineChart(
            LineChartData(),
          ),
        ),
      );

      final lineChart = tester.widget<LineChart>(find.byType(LineChart));
      expect(lineChart.transformationConfig, const FlTransformationConfig());
    });

    testWidgets('passes interaction parameters to AxisChartScaffoldWidget',
        (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          chart: LineChart(
            LineChartData(),
          ),
        ),
      );

      final axisChartScaffoldWidget = tester.widget<AxisChartScaffoldWidget>(
        find.byType(AxisChartScaffoldWidget),
      );

      expect(
        axisChartScaffoldWidget.transformationConfig,
        const FlTransformationConfig(),
      );

      await tester.pumpAndSettle();

      final transformationController = TransformationController();
      addTearDown(transformationController.dispose);
      final transformationConfig = FlTransformationConfig(
        scaleAxis: FlScaleAxis.free,
        trackpadScrollCausesScale: true,
        maxScale: 10,
        minScale: 1.5,
        transformationController: transformationController,
      );
      await tester.pumpWidget(
        createTestWidget(
          chart: LineChart(
            LineChartData(),
            transformationConfig: transformationConfig,
          ),
        ),
      );

      final axisChartScaffoldWidget1 = tester.widget<AxisChartScaffoldWidget>(
        find.byType(AxisChartScaffoldWidget),
      );

      expect(
        axisChartScaffoldWidget1.transformationConfig,
        transformationConfig,
      );
    });

    for (final scaleAxis in FlScaleAxis.scalingEnabledAxis) {
      testWidgets('passes canBeScaled true for $scaleAxis', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            chart: LineChart(
              LineChartData(),
              transformationConfig: FlTransformationConfig(
                scaleAxis: scaleAxis,
              ),
            ),
          ),
        );

        final lineChartLeaf = tester.widget<LineChartLeaf>(
          find.byType(LineChartLeaf),
        );
        expect(lineChartLeaf.canBeScaled, true);
      });
    }

    testWidgets('passes canBeScaled false for FlScaleAxis.none',
        (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          chart: LineChart(
            LineChartData(),
            // This is for test
            // ignore: avoid_redundant_argument_values
            transformationConfig: const FlTransformationConfig(
              // This is for test
              // ignore: avoid_redundant_argument_values
              scaleAxis: FlScaleAxis.none,
            ),
          ),
        ),
      );

      final lineChartLeaf = tester.widget<LineChartLeaf>(
        find.byType(LineChartLeaf),
      );
      expect(lineChartLeaf.canBeScaled, false);
    });

    group('touch gesture', () {
      testWidgets('does not scale with FlScaleAxis.none', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            chart: LineChart(
              LineChartData(),
            ),
          ),
        );

        final lineChartCenterOffset = tester.getCenter(
          find.byType(LineChartLeaf),
        );
        final scaleStart1 = lineChartCenterOffset;
        final scaleStart2 = lineChartCenterOffset;
        final scaleEnd1 = lineChartCenterOffset + const Offset(100, 100);
        final scaleEnd2 = lineChartCenterOffset - const Offset(100, 100);

        final gesture1 = await tester.startGesture(scaleStart1);
        final gesture2 = await tester.startGesture(scaleStart2);
        await tester.pump();
        await gesture1.moveTo(scaleEnd1);
        await gesture2.moveTo(scaleEnd2);
        await tester.pump();
        await gesture1.up();
        await gesture2.up();
        await tester.pumpAndSettle();

        final lineChartLeaf = tester.widget<LineChartLeaf>(
          find.byType(LineChartLeaf),
        );

        expect(lineChartLeaf.chartVirtualRect, isNull);
      });

      testWidgets('scales freely with FlScaleAxis.free', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            chart: LineChart(
              LineChartData(),
              transformationConfig: const FlTransformationConfig(
                scaleAxis: FlScaleAxis.free,
              ),
            ),
          ),
        );

        final lineChartCenterOffset = tester.getCenter(
          find.byType(LineChartLeaf),
        );
        final scaleStart1 = lineChartCenterOffset;
        final scaleStart2 = lineChartCenterOffset;
        final scaleEnd1 = lineChartCenterOffset + const Offset(100, 100);
        final scaleEnd2 = lineChartCenterOffset - const Offset(100, 100);

        final gesture1 = await tester.startGesture(scaleStart1);
        final gesture2 = await tester.startGesture(scaleStart2);
        await tester.pump();
        await gesture1.moveTo(scaleEnd1);
        await gesture2.moveTo(scaleEnd2);
        await tester.pump();
        await gesture1.up();
        await gesture2.up();
        await tester.pumpAndSettle();

        final lineChartLeaf = tester.widget<LineChartLeaf>(
          find.byType(LineChartLeaf),
        );
        final renderBox = tester.renderObject<RenderBox>(
          find.byType(LineChartLeaf),
        );
        final chartVirtualRect = lineChartLeaf.chartVirtualRect!;

        expect(chartVirtualRect.size, greaterThan(renderBox.size));
        expect(chartVirtualRect.left, isNegative);
        expect(chartVirtualRect.top, isNegative);
      });

      testWidgets('scales horizontally with FlScaleAxis.horizontal',
          (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            chart: LineChart(
              LineChartData(),
              transformationConfig: const FlTransformationConfig(
                scaleAxis: FlScaleAxis.horizontal,
              ),
            ),
          ),
        );

        final chartCenterOffset = tester.getCenter(find.byType(LineChartLeaf));
        final scaleStart1 = chartCenterOffset;
        final scaleStart2 = chartCenterOffset;
        final scaleEnd1 = chartCenterOffset + const Offset(100, 100);
        final scaleEnd2 = chartCenterOffset - const Offset(100, 100);

        final gesture1 = await tester.startGesture(scaleStart1);
        final gesture2 = await tester.startGesture(scaleStart2);
        await tester.pump();
        await gesture1.moveTo(scaleEnd1);
        await gesture2.moveTo(scaleEnd2);
        await tester.pump();
        await gesture1.up();
        await gesture2.up();
        await tester.pumpAndSettle();

        final lineChartLeaf = tester.widget<LineChartLeaf>(
          find.byType(LineChartLeaf),
        );
        final renderBox = tester.renderObject<RenderBox>(
          find.byType(LineChartLeaf),
        );
        final chartVirtualRect = lineChartLeaf.chartVirtualRect!;

        expect(chartVirtualRect.size.height, renderBox.size.height);
        expect(chartVirtualRect.size.width, greaterThan(renderBox.size.width));
        expect(chartVirtualRect.left, isNegative);
        expect(chartVirtualRect.top, 0);
      });

      testWidgets('scales vertically with FlScaleAxis.vertical',
          (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            chart: LineChart(
              LineChartData(),
              transformationConfig: const FlTransformationConfig(
                scaleAxis: FlScaleAxis.vertical,
              ),
            ),
          ),
        );

        final chartCenterOffset = tester.getCenter(find.byType(LineChartLeaf));
        final scaleStart1 = chartCenterOffset;
        final scaleStart2 = chartCenterOffset;
        final scaleEnd1 = chartCenterOffset + const Offset(100, 100);
        final scaleEnd2 = chartCenterOffset - const Offset(100, 100);

        final gesture1 = await tester.startGesture(scaleStart1);
        final gesture2 = await tester.startGesture(scaleStart2);
        await tester.pump();
        await gesture1.moveTo(scaleEnd1);
        await gesture2.moveTo(scaleEnd2);
        await tester.pump();
        await gesture1.up();
        await gesture2.up();
        await tester.pumpAndSettle();

        final lineChartLeaf = tester.widget<LineChartLeaf>(
          find.byType(LineChartLeaf),
        );
        final renderBox = tester.renderObject<RenderBox>(
          find.byType(LineChartLeaf),
        );
        final chartVirtualRect = lineChartLeaf.chartVirtualRect!;

        expect(
          chartVirtualRect.size.height,
          greaterThan(renderBox.size.height),
        );
        expect(chartVirtualRect.size.width, renderBox.size.width);
        expect(chartVirtualRect.left, 0);
        expect(chartVirtualRect.top, isNegative);
      });

      group('pans', () {
        testWidgets('only horizontally with FlScaleAxis.horizontal',
            (tester) async {
          await tester.pumpWidget(
            createTestWidget(
              chart: LineChart(
                LineChartData(),
                transformationConfig: const FlTransformationConfig(
                  scaleAxis: FlScaleAxis.horizontal,
                ),
              ),
            ),
          );

          final chartCenterOffset = tester.getCenter(
            find.byType(LineChartLeaf),
          );
          final scaleStart1 = chartCenterOffset;
          final scaleStart2 = chartCenterOffset;
          final scaleEnd1 = chartCenterOffset + const Offset(100, 100);
          final scaleEnd2 = chartCenterOffset - const Offset(100, 100);

          final gesture1 = await tester.startGesture(scaleStart1);
          final gesture2 = await tester.startGesture(scaleStart2);
          await gesture1.moveTo(scaleEnd1);
          await gesture2.moveTo(scaleEnd2);
          await gesture1.up();
          await gesture2.up();
          await tester.pumpAndSettle();

          final lineChartLeafBeforePan = tester.widget<LineChartLeaf>(
            find.byType(LineChartLeaf),
          );
          final chartVirtualRectBeforePan =
              lineChartLeafBeforePan.chartVirtualRect!;
          expect(chartVirtualRectBeforePan.top, 0);

          const panOffset = Offset(100, 100);
          await tester.dragFrom(chartCenterOffset, panOffset);
          await tester.pumpAndSettle();

          final lineChartLeafAfterPan = tester.widget<LineChartLeaf>(
            find.byType(LineChartLeaf),
          );
          final chartVirtualRectAfterPan =
              lineChartLeafAfterPan.chartVirtualRect!;

          expect(chartVirtualRectBeforePan.size, chartVirtualRectAfterPan.size);
          expect(
            chartVirtualRectAfterPan.left,
            greaterThan(chartVirtualRectBeforePan.left),
          );
          expect(chartVirtualRectAfterPan.top, 0);
        });

        testWidgets('only vertically with FlScaleAxis.vertical',
            (tester) async {
          await tester.pumpWidget(
            createTestWidget(
              chart: LineChart(
                LineChartData(),
                transformationConfig: const FlTransformationConfig(
                  scaleAxis: FlScaleAxis.vertical,
                ),
              ),
            ),
          );

          final chartCenterOffset = tester.getCenter(
            find.byType(LineChartLeaf),
          );
          final scaleStart1 = chartCenterOffset;
          final scaleStart2 = chartCenterOffset;
          final scaleEnd1 = chartCenterOffset + const Offset(100, 100);
          final scaleEnd2 = chartCenterOffset - const Offset(100, 100);

          final gesture1 = await tester.startGesture(scaleStart1);
          final gesture2 = await tester.startGesture(scaleStart2);
          await gesture1.moveTo(scaleEnd1);
          await gesture2.moveTo(scaleEnd2);
          await gesture1.up();
          await gesture2.up();
          await tester.pumpAndSettle();

          final lineChartLeafBeforePan = tester.widget<LineChartLeaf>(
            find.byType(LineChartLeaf),
          );
          final chartVirtualRectBeforePan =
              lineChartLeafBeforePan.chartVirtualRect!;
          expect(chartVirtualRectBeforePan.left, 0);

          const panOffset = Offset(100, 100);
          await tester.dragFrom(chartCenterOffset, panOffset);
          await tester.pumpAndSettle();

          final lineChartLeafAfterPan = tester.widget<LineChartLeaf>(
            find.byType(LineChartLeaf),
          );
          final chartVirtualRectAfterPan =
              lineChartLeafAfterPan.chartVirtualRect!;

          expect(chartVirtualRectAfterPan.left, 0);
          expect(
            chartVirtualRectAfterPan.top,
            greaterThan(chartVirtualRectBeforePan.top),
          );
        });

        testWidgets('freely with FlScaleAxis.free', (tester) async {
          await tester.pumpWidget(
            createTestWidget(
              chart: LineChart(
                LineChartData(),
                transformationConfig: const FlTransformationConfig(
                  scaleAxis: FlScaleAxis.free,
                ),
              ),
            ),
          );

          final chartCenterOffset = tester.getCenter(
            find.byType(LineChartLeaf),
          );
          final scaleStart1 = chartCenterOffset;
          final scaleStart2 = chartCenterOffset;
          final scaleEnd1 = chartCenterOffset + const Offset(100, 100);
          final scaleEnd2 = chartCenterOffset - const Offset(100, 100);

          final gesture1 = await tester.startGesture(scaleStart1);
          final gesture2 = await tester.startGesture(scaleStart2);
          await gesture1.moveTo(scaleEnd1);
          await gesture2.moveTo(scaleEnd2);
          await gesture1.up();
          await gesture2.up();
          await tester.pumpAndSettle();

          final lineChartLeafBeforePan = tester.widget<LineChartLeaf>(
            find.byType(LineChartLeaf),
          );
          final chartVirtualRectBeforePan =
              lineChartLeafBeforePan.chartVirtualRect!;
          expect(chartVirtualRectBeforePan.left, isNegative);
          expect(chartVirtualRectBeforePan.top, isNegative);

          const panOffset = Offset(100, 100);
          await tester.dragFrom(chartCenterOffset, panOffset);
          await tester.pumpAndSettle();

          final lineChartLeafAfterPan = tester.widget<LineChartLeaf>(
            find.byType(LineChartLeaf),
          );
          final chartVirtualRectAfterPan =
              lineChartLeafAfterPan.chartVirtualRect!;

          expect(
            chartVirtualRectAfterPan.left,
            greaterThan(chartVirtualRectBeforePan.left),
          );
          expect(
            chartVirtualRectAfterPan.top,
            greaterThan(chartVirtualRectBeforePan.top),
          );
        });
      });
    });

    group('trackpad scroll', () {
      group('pans', () {
        testWidgets('only horizontally with FlScaleAxis.horizontal',
            (tester) async {
          await tester.pumpWidget(
            createTestWidget(
              chart: LineChart(
                LineChartData(),
                transformationConfig: const FlTransformationConfig(
                  scaleAxis: FlScaleAxis.horizontal,
                ),
              ),
            ),
          );

          final chartCenterOffset = tester.getCenter(
            find.byType(LineChartLeaf),
          );
          final scaleStart1 = chartCenterOffset;
          final scaleStart2 = chartCenterOffset;
          final scaleEnd1 = chartCenterOffset + const Offset(100, 100);
          final scaleEnd2 = chartCenterOffset - const Offset(100, 100);

          final gesture1 = await tester.startGesture(scaleStart1);
          final gesture2 = await tester.startGesture(scaleStart2);
          await tester.pump();
          await gesture1.moveTo(scaleEnd1);
          await gesture2.moveTo(scaleEnd2);
          await tester.pump();
          await gesture1.up();
          await gesture2.up();
          await tester.pumpAndSettle();

          final lineChartLeafBeforePan = tester.widget<LineChartLeaf>(
            find.byType(LineChartLeaf),
          );

          final chartVirtualRectBeforePan =
              lineChartLeafBeforePan.chartVirtualRect!;
          expect(chartVirtualRectBeforePan.top, 0);

          final pointer = TestPointer(1, PointerDeviceKind.trackpad);
          const leftAndUp = Offset(-100, -100);
          await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
          await tester.pump();
          await tester.sendEventToBinding(pointer.scroll(leftAndUp));
          await tester.pump();

          final lineChartLeafAfterPan = tester.widget<LineChartLeaf>(
            find.byType(LineChartLeaf),
          );
          final chartVirtualRectAfterPan =
              lineChartLeafAfterPan.chartVirtualRect!;

          expect(
            chartVirtualRectAfterPan.left,
            greaterThan(chartVirtualRectBeforePan.left),
          );
          expect(chartVirtualRectAfterPan.top, 0);
        });

        testWidgets('vertically with FlScaleAxis.vertical', (tester) async {
          await tester.pumpWidget(
            createTestWidget(
              chart: LineChart(
                LineChartData(),
                transformationConfig: const FlTransformationConfig(
                  scaleAxis: FlScaleAxis.vertical,
                ),
              ),
            ),
          );

          final chartCenterOffset = tester.getCenter(
            find.byType(LineChartLeaf),
          );
          final scaleStart1 = chartCenterOffset;
          final scaleStart2 = chartCenterOffset;
          final scaleEnd1 = chartCenterOffset + const Offset(100, 100);
          final scaleEnd2 = chartCenterOffset - const Offset(100, 100);

          final gesture1 = await tester.startGesture(scaleStart1);
          final gesture2 = await tester.startGesture(scaleStart2);
          await tester.pump();
          await gesture1.moveTo(scaleEnd1);
          await gesture2.moveTo(scaleEnd2);
          await tester.pump();
          await gesture1.up();
          await gesture2.up();
          await tester.pumpAndSettle();

          final lineChartLeafBeforePan = tester.widget<LineChartLeaf>(
            find.byType(LineChartLeaf),
          );

          final chartVirtualRectBeforePan =
              lineChartLeafBeforePan.chartVirtualRect!;
          expect(chartVirtualRectBeforePan.left, 0);

          final pointer = TestPointer(1, PointerDeviceKind.trackpad);
          const leftAndUp = Offset(-100, -100);
          await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
          await tester.pump();
          await tester.sendEventToBinding(pointer.scroll(leftAndUp));
          await tester.pump();

          final lineChartLeafAfterPan = tester.widget<LineChartLeaf>(
            find.byType(LineChartLeaf),
          );
          final chartVirtualRectAfterPan =
              lineChartLeafAfterPan.chartVirtualRect!;

          expect(chartVirtualRectAfterPan.left, 0);
          expect(
            chartVirtualRectAfterPan.top,
            greaterThan(chartVirtualRectBeforePan.top),
          );
        });

        testWidgets('freely with FlScaleAxis.free', (tester) async {
          await tester.pumpWidget(
            createTestWidget(
              chart: LineChart(
                LineChartData(),
                transformationConfig: const FlTransformationConfig(
                  scaleAxis: FlScaleAxis.free,
                ),
              ),
            ),
          );

          final chartCenterOffset = tester.getCenter(
            find.byType(LineChartLeaf),
          );
          final scaleStart1 = chartCenterOffset;
          final scaleStart2 = chartCenterOffset;
          final scaleEnd1 = chartCenterOffset + const Offset(100, 100);
          final scaleEnd2 = chartCenterOffset - const Offset(100, 100);

          final gesture1 = await tester.startGesture(scaleStart1);
          final gesture2 = await tester.startGesture(scaleStart2);
          await tester.pump();
          await gesture1.moveTo(scaleEnd1);
          await gesture2.moveTo(scaleEnd2);
          await tester.pump();
          await gesture1.up();
          await gesture2.up();
          await tester.pumpAndSettle();

          final lineChartLeafBeforePan = tester.widget<LineChartLeaf>(
            find.byType(LineChartLeaf),
          );

          final chartVirtualRectBeforePan =
              lineChartLeafBeforePan.chartVirtualRect!;

          final pointer = TestPointer(1, PointerDeviceKind.trackpad);
          const leftAndUp = Offset(-100, -100);
          await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
          await tester.pump();
          await tester.sendEventToBinding(pointer.scroll(leftAndUp));
          await tester.pump();

          final lineChartLeafAfterPan = tester.widget<LineChartLeaf>(
            find.byType(LineChartLeaf),
          );
          final chartVirtualRectAfterPan =
              lineChartLeafAfterPan.chartVirtualRect!;

          expect(
            chartVirtualRectAfterPan.left,
            greaterThan(chartVirtualRectBeforePan.left),
          );
          expect(
            chartVirtualRectAfterPan.top,
            greaterThan(chartVirtualRectBeforePan.top),
          );
        });
      });

      testWidgets(
        'does not scale with FlScaleAxis.none when '
        'trackpadScrollCausesScale is true',
        (tester) async {
          await tester.pumpWidget(
            createTestWidget(
              chart: LineChart(
                LineChartData(),
                transformationConfig: const FlTransformationConfig(
                  // This is for test
                  // ignore: avoid_redundant_argument_values
                  scaleAxis: FlScaleAxis.none,
                  trackpadScrollCausesScale: true,
                ),
              ),
            ),
          );

          final pointer = TestPointer(1, PointerDeviceKind.trackpad);
          final chartCenterOffset = tester.getCenter(
            find.byType(LineChartLeaf),
          );
          const scrollAmount = Offset(0, -100);

          await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
          await tester.pump();
          await tester.sendEventToBinding(pointer.scroll(scrollAmount));
          await tester.pump();

          final lineChartLeaf = tester.widget<LineChartLeaf>(
            find.byType(LineChartLeaf),
          );
          expect(lineChartLeaf.chartVirtualRect, null);
        },
      );

      for (final scaleAxis in FlScaleAxis.scalingEnabledAxis) {
        testWidgets(
          'does not scale when trackpadScrollCausesScale is false '
          'for $scaleAxis',
          (tester) async {
            await tester.pumpWidget(
              createTestWidget(
                chart: LineChart(
                  LineChartData(),
                  transformationConfig: FlTransformationConfig(
                    scaleAxis: scaleAxis,
                    // This is for test
                    // ignore: avoid_redundant_argument_values
                    trackpadScrollCausesScale: false,
                  ),
                ),
              ),
            );

            final pointer = TestPointer(1, PointerDeviceKind.trackpad);
            final chartCenterOffset = tester.getCenter(
              find.byType(LineChartLeaf),
            );
            const scrollAmount = Offset(0, -100);

            await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
            await tester.pump();
            await tester.sendEventToBinding(pointer.scroll(scrollAmount));
            await tester.pump();

            final lineChartLeaf = tester.widget<LineChartLeaf>(
              find.byType(LineChartLeaf),
            );
            expect(lineChartLeaf.chartVirtualRect, null);
          },
        );
      }

      testWidgets('scales horizontally with FlScaleAxis.horizontal',
          (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            chart: LineChart(
              LineChartData(),
              transformationConfig: const FlTransformationConfig(
                scaleAxis: FlScaleAxis.horizontal,
                trackpadScrollCausesScale: true,
              ),
            ),
          ),
        );

        final pointer = TestPointer(1, PointerDeviceKind.trackpad);
        final chartCenterOffset = tester.getCenter(find.byType(LineChartLeaf));
        const scrollAmount = Offset(0, -100);

        await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
        await tester.pump();
        await tester.sendEventToBinding(pointer.scroll(scrollAmount));
        await tester.pump();

        final lineChartLeaf = tester.widget<LineChartLeaf>(
          find.byType(LineChartLeaf),
        );
        final renderBox = tester.renderObject<RenderBox>(
          find.byType(LineChartLeaf),
        );
        final chartVirtualRect = lineChartLeaf.chartVirtualRect!;

        expect(chartVirtualRect.size.height, renderBox.size.height);
        expect(chartVirtualRect.size.width, greaterThan(renderBox.size.width));
        expect(chartVirtualRect.left, isNegative);
        expect(chartVirtualRect.top, 0);
      });

      testWidgets('scales vertically with FlScaleAxis.vertical',
          (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            chart: LineChart(
              LineChartData(),
              transformationConfig: const FlTransformationConfig(
                scaleAxis: FlScaleAxis.vertical,
                trackpadScrollCausesScale: true,
              ),
            ),
          ),
        );

        final pointer = TestPointer(1, PointerDeviceKind.trackpad);
        final chartCenterOffset = tester.getCenter(find.byType(LineChartLeaf));
        const scrollAmount = Offset(0, -100);

        await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
        await tester.pump();
        await tester.sendEventToBinding(pointer.scroll(scrollAmount));
        await tester.pump();

        final lineChartLeaf = tester.widget<LineChartLeaf>(
          find.byType(LineChartLeaf),
        );
        final renderBox = tester.renderObject<RenderBox>(
          find.byType(LineChartLeaf),
        );
        final chartVirtualRect = lineChartLeaf.chartVirtualRect!;

        expect(
          chartVirtualRect.size.height,
          greaterThan(renderBox.size.height),
        );
        expect(chartVirtualRect.size.width, renderBox.size.width);
        expect(chartVirtualRect.left, 0);
        expect(chartVirtualRect.top, isNegative);
      });

      testWidgets('scales freely with FlScaleAxis.free', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            chart: LineChart(
              LineChartData(),
              transformationConfig: const FlTransformationConfig(
                scaleAxis: FlScaleAxis.free,
                trackpadScrollCausesScale: true,
              ),
            ),
          ),
        );

        final pointer = TestPointer(1, PointerDeviceKind.trackpad);
        final chartCenterOffset = tester.getCenter(find.byType(LineChartLeaf));
        const scrollAmount = Offset(0, -100);

        await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
        await tester.pump();
        await tester.sendEventToBinding(pointer.scroll(scrollAmount));
        await tester.pump();

        final lineChartLeaf =
            tester.widget<LineChartLeaf>(find.byType(LineChartLeaf));
        final renderBox = tester.renderObject<RenderBox>(
          find.byType(LineChartLeaf),
        );
        final chartVirtualRect = lineChartLeaf.chartVirtualRect!;

        expect(chartVirtualRect.size, greaterThan(renderBox.size));
        expect(chartVirtualRect.left, isNegative);
        expect(chartVirtualRect.top, isNegative);
      });
    });

    group('built-in touch', () {
      testWidgets('rebuilds only when the touched spots change',
          (tester) async {
        var touchCallbacks = 0;
        await tester.pumpWidget(
          createTestWidget(
            chart: LineChart(
              LineChartData(
                minX: 0,
                maxX: 10,
                minY: 0,
                maxY: 10,
                titlesData: const FlTitlesData(show: false),
                lineTouchData: LineTouchData(
                  touchSpotThreshold: 5,
                  touchCallback: (_, __) => touchCallbacks++,
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: List.generate(
                      11,
                      (i) => FlSpot(i.toDouble(), i.toDouble()),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final rect = tester.getRect(find.byType(LineChartLeaf));
        Offset spotPosition(int index) =>
            Offset(rect.left + rect.width * index / 10, rect.center.dy);
        LineChartLeaf leaf() =>
            tester.widget<LineChartLeaf>(find.byType(LineChartLeaf));

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: rect.topLeft - const Offset(10, 10));
        await mouse.moveTo(spotPosition(3));
        await tester.pump();
        final touchedLeaf = leaf();
        expect(touchedLeaf.data.lineBarsData.first.showingIndicators, [3]);

        // Still on spot 3: no rebuild, but the callback is still called.
        final callbacksBefore = touchCallbacks;
        await mouse.moveTo(spotPosition(3) + const Offset(1, 0));
        await tester.pump();
        expect(leaf(), same(touchedLeaf));
        expect(touchCallbacks, callbacksBefore + 1);

        await mouse.moveTo(spotPosition(6));
        await tester.pump();
        expect(leaf(), isNot(same(touchedLeaf)));
        expect(leaf().data.lineBarsData.first.showingIndicators, [6]);

        // Between two spots, further than touchSpotThreshold: cleared once.
        final between = (spotPosition(6) + spotPosition(7)) / 2;
        await mouse.moveTo(between);
        await tester.pump();
        final clearedLeaf = leaf();
        expect(clearedLeaf.data.lineBarsData.first.showingIndicators, isEmpty);

        await mouse.moveTo(between + const Offset(1, 0));
        await tester.pump();
        expect(leaf(), same(clearedLeaf));
      });
    });

    group('range annotations with clipData', () {
      // The chart takes (50..250) of a 300x300 white box; counts the amber
      // pixels strictly above the chart rect.
      Future<int> amberAboveChart(
        WidgetTester tester,
        LineChartData data,
      ) async {
        final key = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            home: Center(
              child: RepaintBoundary(
                key: key,
                child: Container(
                  color: Colors.white,
                  width: 300,
                  height: 300,
                  padding: const EdgeInsets.all(50),
                  child: LineChart(data, duration: Duration.zero),
                ),
              ),
            ),
          ),
        );
        await tester.pump();
        var amberAbove = 0;
        await tester.runAsync(() async {
          final b =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final img = await b.toImage();
          final d = (await img.toByteData())!;
          for (var y = 0; y < 48; y++) {
            for (var x = 60; x < 240; x++) {
              final i = (y * img.width + x) * 4;
              if (d.getUint8(i) > 200 &&
                  d.getUint8(i + 1) > 150 &&
                  d.getUint8(i + 2) < 120) {
                amberAbove++;
              }
            }
          }
        });
        return amberAbove;
      }

      final data1944 = LineChartData(
        clipData: const FlClipData.all(),
        titlesData: const FlTitlesData(show: false),
        gridData: const FlGridData(show: false),
        minX: 0,
        maxX: 100,
        minY: 0,
        maxY: 100,
        rangeAnnotations: RangeAnnotations(
          horizontalRangeAnnotations: [
            HorizontalRangeAnnotation(
              y1: 150,
              y2: 0,
              color: const Color(0xFFFFC107),
            ),
          ],
        ),
        lineBarsData: [
          LineChartBarData(spots: const [FlSpot.zero, FlSpot(100, 200)]),
        ],
      );

      testWidgets(
          'horizontal range annotation beyond maxY stays inside chart with clipData.all (#1944)',
          (tester) async {
        expect(await amberAboveChart(tester, data1944), 0);
      });

      testWidgets(
          'horizontal range annotation beyond maxY stays inside chart with clipData.all and no lines',
          (tester) async {
        expect(
          await amberAboveChart(tester, data1944.copyWith(lineBarsData: [])),
          0,
        );
      });

      testWidgets(
          'horizontal range annotation beyond maxY is not clipped with clipData.none',
          (tester) async {
        expect(
          await amberAboveChart(
            tester,
            data1944.copyWith(clipData: const FlClipData.none()),
          ),
          greaterThan(0),
        );
      });

      testWidgets(
          'vertical range annotation does not cover the axis names with clipData.all (#1763)',
          (t) async {
        final key = GlobalKey();
        await t.pumpWidget(
          MaterialApp(
            home: Scaffold(
              backgroundColor: Colors.white,
              body: Center(
                child: RepaintBoundary(
                  key: key,
                  child: ColoredBox(
                    color: Colors.white,
                    child: SizedBox(
                      width: 300,
                      height: 300,
                      child: LineChart(
                        LineChartData(
                          minX: 0,
                          maxX: 5,
                          minY: 0,
                          maxY: 5,
                          clipData: const FlClipData.all(),
                          titlesData: const FlTitlesData(
                            leftTitles: AxisTitles(
                              axisNameSize: 48,
                              axisNameWidget: SizedBox(),
                            ),
                            rightTitles: AxisTitles(
                              axisNameSize: 48,
                              axisNameWidget: SizedBox(),
                            ),
                          ),
                          rangeAnnotations: RangeAnnotations(
                            verticalRangeAnnotations: [
                              VerticalRangeAnnotation(
                                x1: -3,
                                x2: 8,
                                color: Colors.red,
                              ),
                            ],
                          ),
                          lineBarsData: [
                            LineChartBarData(
                              spots: const [FlSpot(0, 1), FlSpot(5, 2)],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await t.runAsync(() async {
          final b =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final img = await b.toImage();
          final data = (await img.toByteData())!;
          // x=10 is inside the 48px left axis-name area, outside the plot
          int px(int x, int y) {
            final o = (y * img.width + x) * 4;
            return data.getUint8(o) << 16 |
                data.getUint8(o + 1) << 8 |
                data.getUint8(o + 2);
          }

          expect(
            px(10, 150),
            0xffffff,
            reason: 'annotation leaked into axis area',
          );
        });
      });
    });

    group('extra line labels with clipData (#1425)', () {
      const blue = Color(0xFF0000FF);
      const red = Color(0xFFFF0000);
      bool isBlue(int r, int g, int b) => r < 80 && g < 80 && b > 200;
      bool isRed(int r, int g, int b) => r > 200 && g < 80 && b < 80;

      const clips = {
        'all': FlClipData.all(),
        'vertical': FlClipData.vertical(),
        'horizontal': FlClipData.horizontal(),
        'top': FlClipData(top: true, bottom: false, left: false, right: false),
      };
      const none = FlClipData.none();

      Widget emptyTitle(double value, TitleMeta meta) =>
          const SizedBox.shrink();

      FlTitlesData titles(double reservedSize) {
        AxisTitles side() => AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: reservedSize,
                getTitlesWidget: emptyTitle,
              ),
            );
        return FlTitlesData(
          leftTitles: side(),
          topTitles: side(),
          rightTitles: side(),
          bottomTitles: side(),
        );
      }

      final transparentBar = LineChartBarData(
        spots: const [FlSpot.zero, FlSpot(10, 10)],
        color: Colors.transparent,
        dotData: const FlDotData(show: false),
      );

      const labelStyle = TextStyle(color: blue, fontSize: 20);

      HorizontalLine horizontalLine(
        double y,
        Alignment alignment, {
        double fontSize = 20,
        EdgeInsets padding = const EdgeInsets.all(6),
        Color color = Colors.transparent,
        double strokeWidth = 0,
      }) =>
          HorizontalLine(
            y: y,
            color: color,
            strokeWidth: strokeWidth,
            label: HorizontalLineLabel(
              show: true,
              labelResolver: (_) => 'A',
              style: labelStyle.copyWith(fontSize: fontSize),
              alignment: alignment,
              padding: padding,
            ),
          );

      VerticalLine verticalLine(
        double x,
        Alignment alignment, {
        double fontSize = 20,
        EdgeInsets padding = const EdgeInsets.all(6),
        LabelDirection direction = LabelDirection.horizontal,
      }) =>
          VerticalLine(
            x: x,
            color: Colors.transparent,
            strokeWidth: 0,
            label: VerticalLineLabel(
              show: true,
              labelResolver: (_) => 'A',
              style: labelStyle.copyWith(fontSize: fontSize),
              alignment: alignment,
              padding: padding,
              direction: direction,
            ),
          );

      Future<(ByteData, int)> pumpChart(
        WidgetTester tester,
        LineChartData data,
      ) async {
        final key = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            home: Align(
              alignment: Alignment.topLeft,
              child: RepaintBoundary(
                key: key,
                child: ColoredBox(
                  color: Colors.white,
                  child: Padding(
                    padding: const EdgeInsets.all(50),
                    child: SizedBox(
                      width: 300,
                      height: 300,
                      child: LineChart(data, duration: Duration.zero),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        late ByteData bytes;
        late int width;
        await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await boundary.toImage();
          bytes = (await image.toByteData())!;
          width = image.width;
        });
        return (bytes, width);
      }

      int countIn(
        (ByteData, int) image,
        Rect area,
        bool Function(int r, int g, int b) matches,
      ) {
        final (bytes, width) = image;
        var count = 0;
        for (var y = area.top.toInt(); y < area.bottom; y++) {
          for (var x = area.left.toInt(); x < area.right; x++) {
            final i = (y * width + x) * 4;
            if (matches(
              bytes.getUint8(i),
              bytes.getUint8(i + 1),
              bytes.getUint8(i + 2),
            )) {
              count++;
            }
          }
        }
        return count;
      }

      testWidgets(
          'labels inside the widget are drawn like with clipData.none on every side',
          (tester) async {
        LineChartData data(FlClipData clip, FlBorderData borderData) =>
            LineChartData(
              minX: 0,
              maxX: 10,
              minY: 0,
              maxY: 10,
              clipData: clip,
              borderData: borderData,
              gridData: const FlGridData(show: false),
              titlesData: titles(40),
              lineBarsData: [transparentBar],
              extraLinesData: ExtraLinesData(
                horizontalLines: [
                  horizontalLine(10, Alignment.topLeft),
                  horizontalLine(0, Alignment.bottomLeft),
                ],
                verticalLines: [
                  verticalLine(
                    0,
                    Alignment.bottomLeft,
                    direction: LabelDirection.vertical,
                  ),
                  verticalLine(10, Alignment.topRight),
                ],
              ),
            );

        const areas = {
          'top': Rect.fromLTRB(50, 50, 350, 90),
          'bottom': Rect.fromLTRB(50, 310, 350, 350),
          'left': Rect.fromLTRB(50, 90, 90, 310),
          'right': Rect.fromLTRB(310, 90, 350, 310),
        };
        final borders = {
          'visible border': FlBorderData(border: Border.all(width: 4)),
          'transparent border': FlBorderData(
            border: Border.all(color: Colors.transparent, width: 4),
          ),
        };

        final mismatches = <String>[];
        for (final border in borders.entries) {
          final unclipped = await pumpChart(tester, data(none, border.value));
          for (final clip in clips.entries) {
            final clipped =
                await pumpChart(tester, data(clip.value, border.value));
            for (final area in areas.entries) {
              final expected = countIn(unclipped, area.value, isBlue);
              final actual = countIn(clipped, area.value, isBlue);
              if (expected == 0 || actual != expected) {
                mismatches.add(
                  '${clip.key}, ${border.key}, ${area.key}: '
                  '$actual (none: $expected)',
                );
              }
            }
          }
        }
        expect(mismatches, isEmpty);
      });

      testWidgets(
          'labels are clipped at the widget edge only on the sides clipData clips',
          (tester) async {
        LineChartData data(FlClipData clip) => LineChartData(
              minX: 0,
              maxX: 10,
              minY: 0,
              maxY: 10,
              clipData: clip,
              borderData: FlBorderData(show: false),
              gridData: const FlGridData(show: false),
              titlesData: titles(20),
              lineBarsData: [transparentBar],
              extraLinesData: ExtraLinesData(
                horizontalLines: [
                  horizontalLine(
                    10,
                    Alignment.topLeft,
                    fontSize: 40,
                    padding: const EdgeInsets.only(left: 100),
                  ),
                  horizontalLine(
                    0,
                    Alignment.bottomLeft,
                    fontSize: 40,
                    padding: const EdgeInsets.only(left: 100),
                  ),
                ],
                verticalLines: [
                  verticalLine(
                    0,
                    Alignment.centerLeft,
                    fontSize: 40,
                    padding: EdgeInsets.zero,
                  ),
                  verticalLine(
                    10,
                    Alignment.centerRight,
                    fontSize: 40,
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
            );

        const rings = {
          'top': Rect.fromLTRB(0, 0, 400, 50),
          'bottom': Rect.fromLTRB(0, 350, 400, 400),
          'left': Rect.fromLTRB(0, 50, 50, 350),
          'right': Rect.fromLTRB(350, 50, 400, 350),
        };

        final unclipped = await pumpChart(tester, data(none));
        final mismatches = <String>[];
        for (final clip in clips.entries) {
          final clipsSide = {
            'top': clip.value.top,
            'bottom': clip.value.bottom,
            'left': clip.value.left,
            'right': clip.value.right,
          };
          final clipped = await pumpChart(tester, data(clip.value));
          for (final ring in rings.entries) {
            final noClip = countIn(unclipped, ring.value, isBlue);
            final actual = countIn(clipped, ring.value, isBlue);
            final expected = clipsSide[ring.key]! ? 0 : noClip;
            if (noClip == 0 || actual != expected) {
              mismatches.add(
                '${clip.key}, ${ring.key}: $actual '
                '(expected: $expected, none: $noClip)',
              );
            }
          }
        }
        expect(mismatches, isEmpty);
      });

      testWidgets('the labels of the issue are drawn like with clipData.none',
          (tester) async {
        LineChartData data(FlClipData clip) => LineChartData(
              minX: 0,
              maxX: 14,
              minY: 0,
              maxY: 4,
              clipData: clip,
              gridData: const FlGridData(show: false),
              borderData: FlBorderData(
                border: const Border(
                  bottom: BorderSide(color: Colors.transparent, width: 4),
                  left: BorderSide(color: Colors.transparent),
                  right: BorderSide(color: Colors.transparent),
                  top: BorderSide(color: Colors.transparent),
                ),
              ),
              titlesData: FlTitlesData(
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 32,
                    getTitlesWidget: emptyTitle,
                  ),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    getTitlesWidget: emptyTitle,
                  ),
                ),
                rightTitles: const AxisTitles(),
                topTitles: const AxisTitles(),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: const [FlSpot(0, 1), FlSpot(14, 1)],
                  color: Colors.transparent,
                  dotData: const FlDotData(show: false),
                ),
              ],
              extraLinesData: ExtraLinesData(
                verticalLines: [
                  VerticalLine(
                    x: 1,
                    color: Colors.transparent,
                    strokeWidth: 0,
                    label: VerticalLineLabel(
                      labelResolver: (_) => 'Line 2',
                      show: true,
                      style: const TextStyle(color: Colors.black),
                      padding: const EdgeInsets.only(top: 10),
                      alignment: Alignment.bottomCenter,
                    ),
                  ),
                ],
                horizontalLines: [
                  HorizontalLine(
                    y: 4,
                    color: Colors.transparent,
                    strokeWidth: 0,
                    label: HorizontalLineLabel(
                      labelResolver: (_) => 'Line 1',
                      show: true,
                      style: const TextStyle(color: Colors.black),
                      alignment: Alignment.bottomCenter,
                      padding: const EdgeInsets.only(top: 20),
                    ),
                  ),
                ],
              ),
            );

        Future<List<int>> paintedBounds(LineChartData data) async {
          final key = GlobalKey();
          await tester.pumpWidget(
            Directionality(
              textDirection: TextDirection.ltr,
              child: Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.all(50),
                  child: RepaintBoundary(
                    key: key,
                    child: SizedBox(
                      width: 400,
                      height: 325,
                      child: LineChart(data, duration: Duration.zero),
                    ),
                  ),
                ),
              ),
            ),
          );
          late List<int> bounds;
          await tester.runAsync(() async {
            final boundary = key.currentContext!.findRenderObject()!
                as RenderRepaintBoundary;
            final image = await boundary.toImage();
            final bytes = (await image.toByteData())!;
            var count = 0;
            var minX = image.width;
            var minY = image.height;
            var maxX = -1;
            var maxY = -1;
            for (var y = 0; y < image.height; y++) {
              for (var x = 0; x < image.width; x++) {
                if (bytes.getUint8((y * image.width + x) * 4 + 3) > 0) {
                  count++;
                  minX = math.min(minX, x);
                  minY = math.min(minY, y);
                  maxX = math.max(maxX, x);
                  maxY = math.max(maxY, y);
                }
              }
            }
            bounds = [count, minX, minY, maxX, maxY];
          });
          return bounds;
        }

        final unclipped = await paintedBounds(data(none));
        expect(unclipped.first, greaterThan(0));
        expect(await paintedBounds(data(const FlClipData.all())), unclipped);
      });

      testWidgets(
          'extra lines stay clipped to the border while their labels are not',
          (tester) async {
        LineChartData data(FlClipData clip) => LineChartData(
              minX: 0,
              maxX: 10,
              minY: 0,
              maxY: 10,
              clipData: clip,
              borderData: FlBorderData(show: false),
              gridData: const FlGridData(show: false),
              titlesData: titles(40),
              lineBarsData: [transparentBar],
              extraLinesData: ExtraLinesData(
                horizontalLines: [
                  horizontalLine(5, Alignment.topLeft),
                  horizontalLine(
                    10,
                    Alignment.topLeft,
                    color: red,
                    strokeWidth: 20,
                  ),
                ],
              ),
            );
        const abovePlot = Rect.fromLTRB(50, 50, 350, 90);

        final clipped = await pumpChart(tester, data(const FlClipData.all()));
        final unclipped = await pumpChart(tester, data(none));

        expect(countIn(clipped, abovePlot, isRed), 0);
        expect(countIn(unclipped, abovePlot, isRed), greaterThan(0));
        expect(countIn(clipped, abovePlot, isBlue), greaterThan(0));
      });

      testWidgets('an extra line outside of the chart draws no label',
          (tester) async {
        const everything = Rect.fromLTRB(0, 0, 400, 400);
        for (final clip in [const FlClipData.all(), none]) {
          final image = await pumpChart(
            tester,
            LineChartData(
              minX: 0,
              maxX: 10,
              minY: 0,
              maxY: 10,
              clipData: clip,
              gridData: const FlGridData(show: false),
              titlesData: titles(40),
              lineBarsData: [transparentBar],
              extraLinesData: ExtraLinesData(
                horizontalLines: [
                  horizontalLine(
                    10.5,
                    Alignment.topLeft,
                    color: red,
                    strokeWidth: 4,
                  ),
                ],
              ),
            ),
          );
          expect(countIn(image, everything, isBlue), 0);
          expect(countIn(image, everything, isRed), 0);
        }
      });
    });
  });
}
