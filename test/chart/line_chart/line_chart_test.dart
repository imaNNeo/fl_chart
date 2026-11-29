import 'package:fl_chart/src/chart/base/axis_chart/axis_chart_data.dart';
import 'package:fl_chart/src/chart/base/axis_chart/axis_chart_scaffold_widget.dart';
import 'package:fl_chart/src/chart/base/axis_chart/scale_axis.dart';
import 'package:fl_chart/src/chart/base/axis_chart/transformation_config.dart';
import 'package:fl_chart/src/chart/base/base_chart/base_chart_data.dart';
import 'package:fl_chart/src/chart/base/base_chart/fl_touch_event.dart';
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

    group('pan events while scalable', () {
      bool isPan(FlTouchEvent event) =>
          event is FlPanDownEvent ||
          event is FlPanStartEvent ||
          event is FlPanUpdateEvent ||
          event is FlPanEndEvent ||
          event is FlPanCancelEvent;

      final leafFinder = find.byType(LineChartLeaf);

      TransformationController zoomedController() {
        final controller =
            TransformationController(Matrix4.diagonal3Values(3, 3, 1));
        addTearDown(controller.dispose);
        return controller;
      }

      LineChart zoomedLineChart(
        TransformationController controller,
        LineTouchData lineTouchData, {
        FlScaleAxis scaleAxis = FlScaleAxis.horizontal,
        bool panEnabled = true,
      }) {
        return LineChart(
          LineChartData(
            minX: 0,
            maxX: 10,
            minY: 0,
            maxY: 10,
            titlesData: const FlTitlesData(show: false),
            gridData: const FlGridData(show: false),
            lineTouchData: lineTouchData,
            lineBarsData: [
              LineChartBarData(
                spots: List.generate(
                  11,
                  (i) => FlSpot(i.toDouble(), i.toDouble()),
                ),
              ),
            ],
          ),
          transformationConfig: FlTransformationConfig(
            scaleAxis: scaleAxis,
            maxScale: 10,
            panEnabled: panEnabled,
            transformationController: controller,
          ),
        );
      }

      Widget zoomedChart(
        TransformationController controller,
        LineTouchData lineTouchData, {
        FlScaleAxis scaleAxis = FlScaleAxis.horizontal,
        bool panEnabled = true,
      }) {
        return createTestWidget(
          chart: zoomedLineChart(
            controller,
            lineTouchData,
            scaleAxis: scaleAxis,
            panEnabled: panEnabled,
          ),
        );
      }

      Future<void> drag(
        WidgetTester tester,
        Offset from, {
        PointerDeviceKind kind = PointerDeviceKind.touch,
      }) async {
        final gesture = await tester.startGesture(from, kind: kind);
        await tester.pump(const Duration(milliseconds: 20));
        await gesture.moveBy(const Offset(-30, 0));
        await gesture.moveBy(const Offset(-30, 0));
        await gesture.up();
        await tester.pump(const Duration(seconds: 1));
      }

      double translationX(TransformationController controller) =>
          controller.value.getTranslation().x;

      testWidgets(
          'sends pan start, update and end when dragging a zoomed chart',
          (tester) async {
        final events = <FlTouchEvent>[];
        final controller = zoomedController();
        await tester.pumpWidget(
          zoomedChart(
            controller,
            LineTouchData(touchCallback: (event, _) => events.add(event)),
          ),
        );
        final translationBefore = translationX(controller);

        await drag(tester, tester.getCenter(leafFinder));

        expect(
          events.where(isPan).map((event) => event.runtimeType),
          [FlPanStartEvent, FlPanUpdateEvent, FlPanEndEvent],
        );
        expect(translationX(controller), isNot(translationBefore));
      });

      testWidgets('positions forwarded pan events at the focal point',
          (tester) async {
        final events = <(FlTouchEvent, LineTouchResponse?)>[];
        final controller = zoomedController();
        await tester.pumpWidget(
          zoomedChart(
            controller,
            LineTouchData(
              touchCallback: (event, response) => events.add((event, response)),
            ),
          ),
        );
        final press = tester.getCenter(leafFinder);
        final p0 = press - tester.getTopLeft(leafFinder);
        final expectedStartResponse = tester
            .renderObject<RenderLineChart>(leafFinder)
            .getResponseAtLocation(p0 + const Offset(-30, 0));

        await drag(tester, press);

        final pans = events.where((e) => isPan(e.$1)).toList();
        expect(
          pans.map((e) => e.$1.runtimeType),
          [FlPanStartEvent, FlPanUpdateEvent, FlPanEndEvent],
        );

        final (start as FlPanStartEvent, startResponse) = pans[0];
        expect(start.localPosition, p0 + const Offset(-30, 0));
        expect(start.details.globalPosition, press + const Offset(-30, 0));
        expect(startResponse!.touchLocation, start.localPosition);
        expect(
          startResponse.touchChartCoordinate,
          expectedStartResponse.touchChartCoordinate,
        );

        final update = pans[1].$1 as FlPanUpdateEvent;
        expect(update.localPosition, p0 + const Offset(-60, 0));
        expect(update.details.globalPosition, press + const Offset(-60, 0));
        expect(update.details.delta, const Offset(-30, 0));
        expect(update.details.kind, PointerDeviceKind.touch);

        final end = pans[2].$1 as FlPanEndEvent;
        expect(end.localPosition, p0 + const Offset(-60, 0));
        expect(end.details.globalPosition, press + const Offset(-60, 0));
      });

      testWidgets('positions forwarded pan events of a mouse drag',
          (tester) async {
        final pans = <FlTouchEvent>[];
        final controller = zoomedController();
        await tester.pumpWidget(
          zoomedChart(
            controller,
            LineTouchData(
              handleBuiltInTouches: false,
              touchCallback: (event, _) {
                if (isPan(event)) pans.add(event);
              },
            ),
          ),
        );

        await drag(
          tester,
          tester.getCenter(leafFinder),
          kind: PointerDeviceKind.mouse,
        );

        expect(
          pans.map((event) => event.runtimeType),
          [FlPanStartEvent, FlPanUpdateEvent, FlPanUpdateEvent, FlPanEndEvent],
        );
        expect(
          pans.whereType<FlPanUpdateEvent>().map((e) => e.details.delta),
          [const Offset(-30, 0), const Offset(-30, 0)],
        );
        expect(
          pans.whereType<FlPanUpdateEvent>().map((e) => e.details.kind),
          [PointerDeviceKind.mouse, PointerDeviceKind.mouse],
        );
        expect(
          pans.last.localPosition! - pans.first.localPosition!,
          const Offset(-30, 0),
        );
      });

      testWidgets('keeps the built-in indicators while panning a zoomed chart',
          (tester) async {
        final controller = zoomedController();
        await tester.pumpWidget(
          zoomedChart(controller, LineTouchData(touchCallback: (_, __) {})),
        );
        LineChartLeaf leaf() => tester.widget<LineChartLeaf>(leafFinder);
        List<List<int>> showingIndicators() => leaf()
            .data
            .lineBarsData
            .map((barData) => barData.showingIndicators)
            .toList();
        final rect = tester.getRect(leafFinder);
        final spot = Offset(rect.left + rect.width * 0.3, rect.center.dy);

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: rect.topLeft - const Offset(10, 10));
        await mouse.moveTo(spot);
        await tester.pump();
        final tooltipsBefore = List.of(leaf().data.showingTooltipIndicators);
        final indicatorsBefore = showingIndicators().map(List.of).toList();
        expect(tooltipsBefore, isNotEmpty);

        await mouse.down(spot);
        await tester.pump(const Duration(milliseconds: 20));
        await mouse.moveBy(const Offset(-30, 0));
        await mouse.moveBy(const Offset(-30, 0));
        await tester.pump();
        expect(leaf().data.showingTooltipIndicators, tooltipsBefore);
        expect(showingIndicators(), indicatorsBefore);

        await mouse.up();
        await tester.pump(const Duration(seconds: 1));
        expect(leaf().data.showingTooltipIndicators, tooltipsBefore);
        expect(showingIndicators(), indicatorsBefore);
      });

      testWidgets('does not ask mouseCursorResolver about forwarded pan events',
          (tester) async {
        var resolverCalls = 0;
        var panResolverCalls = 0;
        final controller = zoomedController();
        await tester.pumpWidget(
          zoomedChart(
            controller,
            LineTouchData(
              touchCallback: (_, __) {},
              mouseCursorResolver: (event, _) {
                resolverCalls++;
                if (isPan(event)) panResolverCalls++;
                return MouseCursor.defer;
              },
            ),
          ),
        );
        final press = tester.getCenter(leafFinder);

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: press + const Offset(10, 0));
        await mouse.moveTo(press);
        await tester.pump();
        expect(resolverCalls, greaterThan(0));

        await mouse.down(press);
        await tester.pump(const Duration(milliseconds: 20));
        await mouse.moveBy(const Offset(-30, 0));
        await mouse.moveBy(const Offset(-30, 0));
        await mouse.up();
        await tester.pump(const Duration(seconds: 1));

        expect(panResolverCalls, 0);
      });

      testWidgets(
          'handles its own pan events after becoming scalable during a drag',
          (tester) async {
        var scaleAxis = FlScaleAxis.none;
        late StateSetter setScaleAxis;
        final controller = TransformationController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          MaterialApp(
            home: StatefulBuilder(
              builder: (context, setState) {
                setScaleAxis = setState;
                return zoomedLineChart(
                  controller,
                  LineTouchData(touchCallback: (_, __) {}),
                  scaleAxis: scaleAxis,
                );
              },
            ),
          ),
        );
        LineChartLeaf leaf() => tester.widget<LineChartLeaf>(leafFinder);
        final rect = tester.getRect(leafFinder);

        final gesture = await tester.startGesture(
          Offset(rect.left + rect.width * 0.5, rect.center.dy),
        );
        await tester.pump(const Duration(milliseconds: 20));
        await gesture.moveBy(const Offset(0, 20));
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump();
        expect(leaf().data.showingTooltipIndicators, isNotEmpty);

        setScaleAxis(() => scaleAxis = FlScaleAxis.horizontal);
        await tester.pump();
        await gesture.moveBy(const Offset(0, 10));
        await gesture.up();
        await tester.pump(const Duration(seconds: 1));

        expect(leaf().data.showingTooltipIndicators, isEmpty);
      });

      testWidgets('sends no pan events when the touch is disabled',
          (tester) async {
        var callbacks = 0;
        final controller = zoomedController();
        await tester.pumpWidget(
          zoomedChart(
            controller,
            LineTouchData(
              enabled: false,
              touchCallback: (_, __) => callbacks++,
            ),
          ),
        );
        final translationBefore = translationX(controller);

        await drag(tester, tester.getCenter(leafFinder));

        expect(translationX(controller), isNot(translationBefore));
        expect(callbacks, 0);
      });

      testWidgets(
          'sends the whole pan sequence when the touch is disabled during it',
          (tester) async {
        final pans = <FlTouchEvent>[];
        var enabled = true;
        late StateSetter setEnabled;
        final controller = zoomedController();
        await tester.pumpWidget(
          MaterialApp(
            home: StatefulBuilder(
              builder: (context, setState) {
                setEnabled = setState;
                return zoomedLineChart(
                  controller,
                  LineTouchData(
                    enabled: enabled,
                    handleBuiltInTouches: false,
                    touchCallback: (event, _) {
                      if (isPan(event)) pans.add(event);
                      if (event is FlPanStartEvent) {
                        setEnabled(() => enabled = false);
                      }
                    },
                  ),
                );
              },
            ),
          ),
        );

        final gesture = await tester.startGesture(tester.getCenter(leafFinder));
        await tester.pump(const Duration(milliseconds: 20));
        await gesture.moveBy(const Offset(-30, 0));
        await tester.pump();
        await gesture.moveBy(const Offset(-30, 0));
        await tester.pump();
        await gesture.moveBy(const Offset(-30, 0));
        await gesture.up();
        await tester.pump(const Duration(seconds: 1));

        expect(pans.first, isA<FlPanStartEvent>());
        expect(pans.whereType<FlPanUpdateEvent>(), isNotEmpty);
        expect(pans.last, isA<FlPanEndEvent>());
      });

      testWidgets('sends no pan events for mouse wheel or trackpad scroll',
          (tester) async {
        final events = <FlTouchEvent>[];
        final controller = zoomedController();
        await tester.pumpWidget(
          zoomedChart(
            controller,
            LineTouchData(touchCallback: (event, _) => events.add(event)),
          ),
        );
        final center = tester.getCenter(leafFinder);

        final scaleBefore = controller.value.getMaxScaleOnAxis();
        final mouse = TestPointer(50, PointerDeviceKind.mouse);
        await tester.sendEventToBinding(mouse.hover(center));
        await tester.sendEventToBinding(mouse.scroll(const Offset(0, -100)));
        await tester.pump();
        expect(controller.value.getMaxScaleOnAxis(), isNot(scaleBefore));

        final translationBefore = translationX(controller);
        final trackpad = TestPointer(51, PointerDeviceKind.trackpad);
        await tester.sendEventToBinding(trackpad.hover(center));
        await tester.sendEventToBinding(
          trackpad.scroll(const Offset(-100, 0)),
        );
        await tester.pump();
        expect(translationX(controller), isNot(translationBefore));

        expect(events.where(isPan), isEmpty);
      });

      testWidgets('sends one pan sequence when the wheel scrolls during a drag',
          (tester) async {
        final events = <FlTouchEvent>[];
        final controller = zoomedController();
        await tester.pumpWidget(
          zoomedChart(
            controller,
            LineTouchData(touchCallback: (event, _) => events.add(event)),
          ),
        );
        final center = tester.getCenter(leafFinder);

        final gesture = await tester.startGesture(center);
        await tester.pump(const Duration(milliseconds: 20));
        await gesture.moveBy(const Offset(-30, 0));
        await gesture.moveBy(const Offset(-30, 0));
        final mouse = TestPointer(50, PointerDeviceKind.mouse);
        await tester.sendEventToBinding(mouse.hover(center));
        await tester.sendEventToBinding(mouse.scroll(const Offset(0, -100)));
        await tester.pump();
        await gesture.moveBy(const Offset(-30, 0));
        await gesture.up();
        await tester.pump(const Duration(seconds: 1));

        expect(events.whereType<FlPanStartEvent>(), hasLength(1));
        expect(events.whereType<FlPanEndEvent>(), hasLength(1));
      });

      testWidgets('sends pan events when panEnabled is false', (tester) async {
        final events = <FlTouchEvent>[];
        final controller = zoomedController();
        await tester.pumpWidget(
          zoomedChart(
            controller,
            LineTouchData(touchCallback: (event, _) => events.add(event)),
            panEnabled: false,
          ),
        );
        final translationBefore = translationX(controller);

        await drag(tester, tester.getCenter(leafFinder));

        expect(translationX(controller), translationBefore);
        expect(events.whereType<FlPanStartEvent>(), hasLength(1));
        expect(events.whereType<FlPanEndEvent>(), hasLength(1));
      });

      testWidgets('sends pan events while pinching', (tester) async {
        final events = <FlTouchEvent>[];
        final controller = zoomedController();
        await tester.pumpWidget(
          zoomedChart(
            controller,
            LineTouchData(touchCallback: (event, _) => events.add(event)),
          ),
        );
        final center = tester.getCenter(leafFinder);
        final scaleBefore = controller.value.getMaxScaleOnAxis();

        final gesture1 = await tester.startGesture(center);
        final gesture2 = await tester.startGesture(center);
        await gesture1.moveTo(center + const Offset(100, 100));
        await gesture2.moveTo(center - const Offset(100, 100));
        await gesture1.up();
        await gesture2.up();
        await tester.pump(const Duration(seconds: 1));

        expect(controller.value.getMaxScaleOnAxis(), isNot(scaleBefore));
        expect(events.whereType<FlPanStartEvent>(), hasLength(1));
        expect(events.whereType<FlPanUpdateEvent>(), isNotEmpty);
        expect(events.whereType<FlPanEndEvent>(), hasLength(1));
      });

      testWidgets('sends no pan events during the fling after the pan end',
          (tester) async {
        final events = <FlTouchEvent>[];
        final controller = zoomedController();
        await tester.pumpWidget(
          zoomedChart(
            controller,
            LineTouchData(touchCallback: (event, _) => events.add(event)),
          ),
        );

        await tester.fling(leafFinder, const Offset(-200, 0), 3000);

        final end = events.whereType<FlPanEndEvent>().single;
        expect(events.last, end);
        expect(end.details.velocity.pixelsPerSecond.dx, lessThan(0));
        final eventsAtEnd = events.length;
        await tester.pump();
        final translationAtEnd = translationX(controller);
        for (var i = 0; i < 10; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(translationX(controller), isNot(translationAtEnd));
        expect(events, hasLength(eventsAtEnd));
      });

      testWidgets('keeps the tap events of a zoomed chart', (tester) async {
        final events = <FlTouchEvent>[];
        final controller = zoomedController();
        await tester.pumpWidget(
          zoomedChart(
            controller,
            LineTouchData(touchCallback: (event, _) => events.add(event)),
          ),
        );

        await tester.tapAt(tester.getCenter(leafFinder));
        await tester.pump(const Duration(seconds: 1));

        expect(
          events.map((event) => event.runtimeType),
          [FlTapDownEvent, FlTapUpEvent],
        );
      });

      testWidgets('keeps the long press events of a zoomed chart',
          (tester) async {
        final events = <FlTouchEvent>[];
        final controller = zoomedController();
        await tester.pumpWidget(
          zoomedChart(
            controller,
            LineTouchData(touchCallback: (event, _) => events.add(event)),
          ),
        );

        final gesture = await tester.startGesture(tester.getCenter(leafFinder));
        await tester
            .pump(kLongPressTimeout + const Duration(milliseconds: 100));
        await gesture.up();
        await tester.pump(const Duration(seconds: 1));

        expect(
          events.map((event) => event.runtimeType),
          [FlTapDownEvent, FlTapCancelEvent, FlLongPressStart, FlLongPressEnd],
        );
      });

      testWidgets('keeps the pan events of a chart that cannot scale',
          (tester) async {
        final events = <FlTouchEvent>[];
        final controller = zoomedController();
        await tester.pumpWidget(
          zoomedChart(
            controller,
            LineTouchData(touchCallback: (event, _) => events.add(event)),
            scaleAxis: FlScaleAxis.none,
          ),
        );

        await drag(tester, tester.getCenter(leafFinder));

        expect(events.first, isA<FlPanDownEvent>());
        expect(events.last, isA<FlPanEndEvent>());
      });

      testWidgets('sends no pan events when a parent ListView wins the drag',
          (tester) async {
        final events = <FlTouchEvent>[];
        final controller = zoomedController();
        final scrollController = ScrollController();
        addTearDown(scrollController.dispose);
        await tester.pumpWidget(
          MaterialApp(
            home: ListView(
              controller: scrollController,
              children: [
                SizedBox(
                  height: 300,
                  child: zoomedLineChart(
                    controller,
                    LineTouchData(
                      touchCallback: (event, _) => events.add(event),
                    ),
                  ),
                ),
                const SizedBox(height: 2000),
              ],
            ),
          ),
        );

        final gesture = await tester.startGesture(tester.getCenter(leafFinder));
        await tester.pump(const Duration(milliseconds: 20));
        for (var i = 0; i < 10; i++) {
          await gesture.moveBy(const Offset(0, -10));
        }
        await gesture.up();
        await tester.pump(const Duration(seconds: 1));

        expect(scrollController.offset, greaterThan(0));
        expect(events.where(isPan), isEmpty);
      });

      testWidgets(
          'sends no pan events for stylus drags or trackpad pan-zoom gestures',
          (tester) async {
        final events = <FlTouchEvent>[];
        final controller = zoomedController();
        await tester.pumpWidget(
          zoomedChart(
            controller,
            LineTouchData(touchCallback: (event, _) => events.add(event)),
          ),
        );
        final center = tester.getCenter(leafFinder);

        var translationBefore = translationX(controller);
        await drag(tester, center, kind: PointerDeviceKind.stylus);
        expect(translationX(controller), isNot(translationBefore));
        expect(events.where(isPan), isEmpty);

        controller.value = Matrix4.diagonal3Values(3, 3, 1);
        await tester.pump();
        events.clear();
        translationBefore = translationX(controller);
        final trackpad = TestPointer(50, PointerDeviceKind.trackpad);
        await tester.sendEventToBinding(trackpad.panZoomStart(center));
        await tester.pump(const Duration(milliseconds: 20));
        await tester.sendEventToBinding(
          trackpad.panZoomUpdate(center, pan: const Offset(-40, 0)),
        );
        await tester.pump(const Duration(milliseconds: 20));
        await tester.sendEventToBinding(
          trackpad.panZoomUpdate(center, pan: const Offset(-80, 0)),
        );
        await tester.pump(const Duration(milliseconds: 20));
        await tester.sendEventToBinding(trackpad.panZoomEnd());
        await tester.pump(const Duration(seconds: 1));
        expect(translationX(controller), isNot(translationBefore));
        expect(events.where(isPan), isEmpty);
      });

      testWidgets('sends a new pan sequence when a finger lifts during a pinch',
          (tester) async {
        final events = <FlTouchEvent>[];
        final controller = zoomedController();
        await tester.pumpWidget(
          zoomedChart(
            controller,
            LineTouchData(touchCallback: (event, _) => events.add(event)),
          ),
        );
        final center = tester.getCenter(leafFinder);
        final scaleBefore = controller.value.getMaxScaleOnAxis();

        final gesture1 =
            await tester.startGesture(center - const Offset(10, 0));
        final gesture2 =
            await tester.startGesture(center + const Offset(10, 0));
        await tester.pump(const Duration(milliseconds: 20));
        await gesture1.moveBy(const Offset(-50, 0));
        await gesture2.moveBy(const Offset(50, 0));
        await tester.pump();
        expect(controller.value.getMaxScaleOnAxis(), greaterThan(scaleBefore));

        await gesture1.up();
        await gesture2.moveBy(const Offset(40, 0));
        await gesture2.moveBy(const Offset(40, 0));
        await gesture2.up();
        await tester.pump(const Duration(seconds: 1));

        expect(
          events
              .where((e) => e is FlPanStartEvent || e is FlPanEndEvent)
              .map((event) => event.runtimeType),
          [FlPanStartEvent, FlPanEndEvent, FlPanStartEvent, FlPanEndEvent],
        );
      });

      testWidgets(
          'gives forwarded pan updates the response of the last painted frame',
          (tester) async {
        final updates = <(double, Rect, FlPanUpdateEvent)>[];
        final controller = zoomedController();
        await tester.pumpWidget(
          zoomedChart(
            controller,
            LineTouchData(
              touchCallback: (event, response) {
                if (event is FlPanUpdateEvent) {
                  updates.add(
                    (
                      response!.touchChartCoordinate.dx,
                      tester
                          .widget<LineChartLeaf>(leafFinder)
                          .chartVirtualRect!,
                      event,
                    ),
                  );
                }
              },
            ),
          ),
        );

        await drag(tester, tester.getCenter(leafFinder));

        final (touchedX, lastPaintedRect, update) = updates.first;
        expect(
          touchedX,
          closeTo(
            (update.localPosition.dx - lastPaintedRect.left) /
                lastPaintedRect.width *
                10,
            1e-9,
          ),
        );
      });
    });
  });
}
