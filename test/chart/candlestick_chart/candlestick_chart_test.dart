import 'package:fl_chart/src/chart/base/axis_chart/axis_chart_data.dart';
import 'package:fl_chart/src/chart/base/axis_chart/axis_chart_scaffold_widget.dart';
import 'package:fl_chart/src/chart/base/axis_chart/scale_axis.dart';
import 'package:fl_chart/src/chart/base/axis_chart/transformation_config.dart';
import 'package:fl_chart/src/chart/base/base_chart/fl_touch_event.dart';
import 'package:fl_chart/src/chart/candlestick_chart/candlestick_chart.dart';
import 'package:fl_chart/src/chart/candlestick_chart/candlestick_chart_data.dart';
import 'package:fl_chart/src/chart/candlestick_chart/candlestick_chart_renderer.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget createTestWidget({
    required CandlestickChart chart,
  }) {
    return MaterialApp(
      home: chart,
    );
  }

  group('CandlestickChart', () {
    testWidgets('has correct default values', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          chart: CandlestickChart(
            CandlestickChartData(),
          ),
        ),
      );

      final candlestickChart = tester.widget<CandlestickChart>(
        find.byType(CandlestickChart),
      );
      expect(
        candlestickChart.transformationConfig,
        const FlTransformationConfig(),
      );
    });

    testWidgets('passes interaction parameters to AxisChartScaffoldWidget',
        (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          chart: CandlestickChart(
            CandlestickChartData(),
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
          chart: CandlestickChart(
            CandlestickChartData(),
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
            chart: CandlestickChart(
              CandlestickChartData(),
              transformationConfig: FlTransformationConfig(
                scaleAxis: scaleAxis,
              ),
            ),
          ),
        );

        final candlestickChartLeaf = tester.widget<CandlestickChartLeaf>(
          find.byType(CandlestickChartLeaf),
        );
        expect(candlestickChartLeaf.canBeScaled, true);
      });
    }

    testWidgets('passes canBeScaled false for FlScaleAxis.none',
        (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          chart: CandlestickChart(
            CandlestickChartData(),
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

      final candlestickChartLeaf = tester.widget<CandlestickChartLeaf>(
        find.byType(CandlestickChartLeaf),
      );
      expect(candlestickChartLeaf.canBeScaled, false);
    });

    group('touch gesture', () {
      testWidgets('does not scale with FlScaleAxis.none', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            chart: CandlestickChart(
              CandlestickChartData(),
            ),
          ),
        );

        final candlestickChartCenterOffset =
            tester.getCenter(find.byType(CandlestickChartLeaf));
        final scaleStart1 = candlestickChartCenterOffset;
        final scaleStart2 = candlestickChartCenterOffset;
        final scaleEnd1 = candlestickChartCenterOffset + const Offset(100, 100);
        final scaleEnd2 = candlestickChartCenterOffset - const Offset(100, 100);

        final gesture1 = await tester.startGesture(scaleStart1);
        final gesture2 = await tester.startGesture(scaleStart2);
        await tester.pump();
        await gesture1.moveTo(scaleEnd1);
        await gesture2.moveTo(scaleEnd2);
        await tester.pump();
        await gesture1.up();
        await gesture2.up();
        await tester.pumpAndSettle();

        final candlestickChartLeaf = tester.widget<CandlestickChartLeaf>(
          find.byType(CandlestickChartLeaf),
        );

        expect(candlestickChartLeaf.chartVirtualRect, isNull);
      });

      testWidgets('scales freely with FlScaleAxis.free', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            chart: CandlestickChart(
              CandlestickChartData(),
              transformationConfig: const FlTransformationConfig(
                scaleAxis: FlScaleAxis.free,
              ),
            ),
          ),
        );

        final candlestickChartCenterOffset =
            tester.getCenter(find.byType(CandlestickChartLeaf));
        final scaleStart1 = candlestickChartCenterOffset;
        final scaleStart2 = candlestickChartCenterOffset;
        final scaleEnd1 = candlestickChartCenterOffset + const Offset(100, 100);
        final scaleEnd2 = candlestickChartCenterOffset - const Offset(100, 100);

        final gesture1 = await tester.startGesture(scaleStart1);
        final gesture2 = await tester.startGesture(scaleStart2);
        await tester.pump();
        await gesture1.moveTo(scaleEnd1);
        await gesture2.moveTo(scaleEnd2);
        await tester.pump();
        await gesture1.up();
        await gesture2.up();
        await tester.pumpAndSettle();

        final candlestickChartLeaf = tester.widget<CandlestickChartLeaf>(
          find.byType(CandlestickChartLeaf),
        );
        final renderBox = tester.renderObject<RenderBox>(
          find.byType(CandlestickChartLeaf),
        );
        final chartVirtualRect = candlestickChartLeaf.chartVirtualRect!;

        expect(chartVirtualRect.size, greaterThan(renderBox.size));
        expect(chartVirtualRect.left, isNegative);
        expect(chartVirtualRect.top, isNegative);
      });

      testWidgets('scales horizontally with FlScaleAxis.horizontal',
          (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            chart: CandlestickChart(
              CandlestickChartData(),
              transformationConfig: const FlTransformationConfig(
                scaleAxis: FlScaleAxis.horizontal,
              ),
            ),
          ),
        );

        final chartCenterOffset =
            tester.getCenter(find.byType(CandlestickChartLeaf));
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

        final candlestickChartLeaf = tester.widget<CandlestickChartLeaf>(
          find.byType(CandlestickChartLeaf),
        );
        final renderBox = tester.renderObject<RenderBox>(
          find.byType(CandlestickChartLeaf),
        );
        final chartVirtualRect = candlestickChartLeaf.chartVirtualRect!;

        expect(chartVirtualRect.size.height, renderBox.size.height);
        expect(chartVirtualRect.size.width, greaterThan(renderBox.size.width));
        expect(chartVirtualRect.left, isNegative);
        expect(chartVirtualRect.top, 0);
      });

      testWidgets('scales vertically with FlScaleAxis.vertical',
          (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            chart: CandlestickChart(
              CandlestickChartData(),
              transformationConfig: const FlTransformationConfig(
                scaleAxis: FlScaleAxis.vertical,
              ),
            ),
          ),
        );

        final chartCenterOffset =
            tester.getCenter(find.byType(CandlestickChartLeaf));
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

        final candlestickChartLeaf = tester.widget<CandlestickChartLeaf>(
          find.byType(CandlestickChartLeaf),
        );
        final renderBox = tester.renderObject<RenderBox>(
          find.byType(CandlestickChartLeaf),
        );
        final chartVirtualRect = candlestickChartLeaf.chartVirtualRect!;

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
              chart: CandlestickChart(
                CandlestickChartData(),
                transformationConfig: const FlTransformationConfig(
                  scaleAxis: FlScaleAxis.horizontal,
                ),
              ),
            ),
          );

          final chartCenterOffset =
              tester.getCenter(find.byType(CandlestickChartLeaf));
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

          final candlestickChartLeafBeforePan =
              tester.widget<CandlestickChartLeaf>(
            find.byType(CandlestickChartLeaf),
          );
          final chartVirtualRectBeforePan =
              candlestickChartLeafBeforePan.chartVirtualRect!;
          expect(chartVirtualRectBeforePan.top, 0);

          const panOffset = Offset(100, 100);
          await tester.dragFrom(chartCenterOffset, panOffset);
          await tester.pumpAndSettle();

          final candlestickChartLeafAfterPan =
              tester.widget<CandlestickChartLeaf>(
            find.byType(CandlestickChartLeaf),
          );
          final chartVirtualRectAfterPan =
              candlestickChartLeafAfterPan.chartVirtualRect!;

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
              chart: CandlestickChart(
                CandlestickChartData(),
                transformationConfig: const FlTransformationConfig(
                  scaleAxis: FlScaleAxis.vertical,
                ),
              ),
            ),
          );

          final chartCenterOffset =
              tester.getCenter(find.byType(CandlestickChartLeaf));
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

          final candlestickChartLeafBeforePan =
              tester.widget<CandlestickChartLeaf>(
            find.byType(CandlestickChartLeaf),
          );
          final chartVirtualRectBeforePan =
              candlestickChartLeafBeforePan.chartVirtualRect!;
          expect(chartVirtualRectBeforePan.left, 0);

          const panOffset = Offset(100, 100);
          await tester.dragFrom(chartCenterOffset, panOffset);
          await tester.pumpAndSettle();

          final candlestickChartLeafAfterPan =
              tester.widget<CandlestickChartLeaf>(
            find.byType(CandlestickChartLeaf),
          );
          final chartVirtualRectAfterPan =
              candlestickChartLeafAfterPan.chartVirtualRect!;

          expect(chartVirtualRectAfterPan.left, 0);
          expect(
            chartVirtualRectAfterPan.top,
            greaterThan(chartVirtualRectBeforePan.top),
          );
        });

        testWidgets('freely with FlScaleAxis.free', (tester) async {
          await tester.pumpWidget(
            createTestWidget(
              chart: CandlestickChart(
                CandlestickChartData(),
                transformationConfig: const FlTransformationConfig(
                  scaleAxis: FlScaleAxis.free,
                ),
              ),
            ),
          );

          final chartCenterOffset =
              tester.getCenter(find.byType(CandlestickChartLeaf));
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

          final candlestickChartLeafBeforePan =
              tester.widget<CandlestickChartLeaf>(
            find.byType(CandlestickChartLeaf),
          );
          final chartVirtualRectBeforePan =
              candlestickChartLeafBeforePan.chartVirtualRect!;
          expect(chartVirtualRectBeforePan.top, isNegative);
          expect(chartVirtualRectBeforePan.left, isNegative);

          const panOffset = Offset(100, 100);
          await tester.dragFrom(chartCenterOffset, panOffset);
          await tester.pumpAndSettle();

          final candlestickChartLeafAfterPan =
              tester.widget<CandlestickChartLeaf>(
            find.byType(CandlestickChartLeaf),
          );
          final chartVirtualRectAfterPan =
              candlestickChartLeafAfterPan.chartVirtualRect!;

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
              chart: CandlestickChart(
                CandlestickChartData(),
                transformationConfig: const FlTransformationConfig(
                  scaleAxis: FlScaleAxis.horizontal,
                ),
              ),
            ),
          );

          final chartCenterOffset =
              tester.getCenter(find.byType(CandlestickChartLeaf));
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

          final candlestickChartLeafBeforePan =
              tester.widget<CandlestickChartLeaf>(
            find.byType(CandlestickChartLeaf),
          );

          final chartVirtualRectBeforePan =
              candlestickChartLeafBeforePan.chartVirtualRect!;
          expect(chartVirtualRectBeforePan.top, 0);

          final pointer = TestPointer(1, PointerDeviceKind.trackpad);
          const leftAndUp = Offset(-100, -100);
          await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
          await tester.pump();
          await tester.sendEventToBinding(pointer.scroll(leftAndUp));
          await tester.pump();

          final candlestickChartLeafAfterPan =
              tester.widget<CandlestickChartLeaf>(
            find.byType(CandlestickChartLeaf),
          );
          final chartVirtualRectAfterPan =
              candlestickChartLeafAfterPan.chartVirtualRect!;

          expect(
            chartVirtualRectAfterPan.left,
            greaterThan(chartVirtualRectBeforePan.left),
          );
          expect(chartVirtualRectAfterPan.top, 0);
        });

        testWidgets('vertically with FlScaleAxis.vertical', (tester) async {
          await tester.pumpWidget(
            createTestWidget(
              chart: CandlestickChart(
                CandlestickChartData(),
                transformationConfig: const FlTransformationConfig(
                  scaleAxis: FlScaleAxis.vertical,
                ),
              ),
            ),
          );

          final chartCenterOffset =
              tester.getCenter(find.byType(CandlestickChartLeaf));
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

          final candlestickChartLeafBeforePan =
              tester.widget<CandlestickChartLeaf>(
            find.byType(CandlestickChartLeaf),
          );

          final chartVirtualRectBeforePan =
              candlestickChartLeafBeforePan.chartVirtualRect!;
          expect(chartVirtualRectBeforePan.left, 0);

          final pointer = TestPointer(1, PointerDeviceKind.trackpad);
          const leftAndUp = Offset(-100, -100);
          await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
          await tester.pump();
          await tester.sendEventToBinding(pointer.scroll(leftAndUp));
          await tester.pump();

          final candlestickChartLeafAfterPan =
              tester.widget<CandlestickChartLeaf>(
            find.byType(CandlestickChartLeaf),
          );
          final chartVirtualRectAfterPan =
              candlestickChartLeafAfterPan.chartVirtualRect!;

          expect(chartVirtualRectAfterPan.left, 0);
          expect(
            chartVirtualRectAfterPan.top,
            greaterThan(chartVirtualRectBeforePan.top),
          );
        });

        testWidgets('freely with FlScaleAxis.free', (tester) async {
          await tester.pumpWidget(
            createTestWidget(
              chart: CandlestickChart(
                CandlestickChartData(),
                transformationConfig: const FlTransformationConfig(
                  scaleAxis: FlScaleAxis.free,
                ),
              ),
            ),
          );

          final chartCenterOffset =
              tester.getCenter(find.byType(CandlestickChartLeaf));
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

          final candlestickChartLeafBeforePan =
              tester.widget<CandlestickChartLeaf>(
            find.byType(CandlestickChartLeaf),
          );

          final chartVirtualRectBeforePan =
              candlestickChartLeafBeforePan.chartVirtualRect!;

          final pointer = TestPointer(1, PointerDeviceKind.trackpad);
          const leftAndUp = Offset(-100, -100);
          await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
          await tester.pump();
          await tester.sendEventToBinding(pointer.scroll(leftAndUp));
          await tester.pump();

          final candlestickChartLeafAfterPan =
              tester.widget<CandlestickChartLeaf>(
            find.byType(CandlestickChartLeaf),
          );
          final chartVirtualRectAfterPan =
              candlestickChartLeafAfterPan.chartVirtualRect!;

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
              chart: CandlestickChart(
                CandlestickChartData(),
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
          final chartCenterOffset =
              tester.getCenter(find.byType(CandlestickChartLeaf));
          const scrollAmount = Offset(0, -100);

          await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
          await tester.pump();
          await tester.sendEventToBinding(pointer.scroll(scrollAmount));
          await tester.pump();

          final candlestickChartLeaf = tester.widget<CandlestickChartLeaf>(
            find.byType(CandlestickChartLeaf),
          );
          expect(candlestickChartLeaf.chartVirtualRect, null);
        },
      );

      for (final scaleAxis in FlScaleAxis.scalingEnabledAxis) {
        testWidgets(
          'does not scale when trackpadScrollCausesScale is false '
          'for $scaleAxis',
          (tester) async {
            await tester.pumpWidget(
              createTestWidget(
                chart: CandlestickChart(
                  CandlestickChartData(),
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
              find.byType(CandlestickChartLeaf),
            );
            const scrollAmount = Offset(0, -100);

            await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
            await tester.pump();
            await tester.sendEventToBinding(pointer.scroll(scrollAmount));
            await tester.pump();

            final candlestickChartLeaf = tester.widget<CandlestickChartLeaf>(
              find.byType(CandlestickChartLeaf),
            );
            expect(candlestickChartLeaf.chartVirtualRect, null);
          },
        );
      }

      testWidgets('scales horizontally with FlScaleAxis.horizontal',
          (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            chart: CandlestickChart(
              CandlestickChartData(),
              transformationConfig: const FlTransformationConfig(
                scaleAxis: FlScaleAxis.horizontal,
                trackpadScrollCausesScale: true,
              ),
            ),
          ),
        );

        final pointer = TestPointer(1, PointerDeviceKind.trackpad);
        final chartCenterOffset =
            tester.getCenter(find.byType(CandlestickChartLeaf));
        const scrollAmount = Offset(0, -100);

        await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
        await tester.pump();
        await tester.sendEventToBinding(pointer.scroll(scrollAmount));
        await tester.pump();

        final candlestickChartLeaf = tester.widget<CandlestickChartLeaf>(
          find.byType(CandlestickChartLeaf),
        );
        final renderBox = tester.renderObject<RenderBox>(
          find.byType(CandlestickChartLeaf),
        );
        final chartVirtualRect = candlestickChartLeaf.chartVirtualRect!;

        expect(chartVirtualRect.size.height, renderBox.size.height);
        expect(chartVirtualRect.size.width, greaterThan(renderBox.size.width));
        expect(chartVirtualRect.left, isNegative);
        expect(chartVirtualRect.top, 0);
      });

      testWidgets('scales vertically with FlScaleAxis.vertical',
          (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            chart: CandlestickChart(
              CandlestickChartData(),
              transformationConfig: const FlTransformationConfig(
                scaleAxis: FlScaleAxis.vertical,
                trackpadScrollCausesScale: true,
              ),
            ),
          ),
        );

        final pointer = TestPointer(1, PointerDeviceKind.trackpad);
        final chartCenterOffset =
            tester.getCenter(find.byType(CandlestickChartLeaf));
        const scrollAmount = Offset(0, -100);

        await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
        await tester.pump();
        await tester.sendEventToBinding(pointer.scroll(scrollAmount));
        await tester.pump();

        final candlestickChartLeaf = tester.widget<CandlestickChartLeaf>(
          find.byType(CandlestickChartLeaf),
        );
        final renderBox = tester.renderObject<RenderBox>(
          find.byType(CandlestickChartLeaf),
        );
        final chartVirtualRect = candlestickChartLeaf.chartVirtualRect!;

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
            chart: CandlestickChart(
              CandlestickChartData(),
              transformationConfig: const FlTransformationConfig(
                scaleAxis: FlScaleAxis.free,
                trackpadScrollCausesScale: true,
              ),
            ),
          ),
        );

        final pointer = TestPointer(1, PointerDeviceKind.trackpad);
        final chartCenterOffset =
            tester.getCenter(find.byType(CandlestickChartLeaf));
        const scrollAmount = Offset(0, -100);

        await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
        await tester.pump();
        await tester.sendEventToBinding(pointer.scroll(scrollAmount));
        await tester.pump();

        final candlestickChartLeaf = tester
            .widget<CandlestickChartLeaf>(find.byType(CandlestickChartLeaf));
        final renderBox = tester.renderObject<RenderBox>(
          find.byType(CandlestickChartLeaf),
        );
        final chartVirtualRect = candlestickChartLeaf.chartVirtualRect!;

        expect(chartVirtualRect.size, greaterThan(renderBox.size));
        expect(chartVirtualRect.left, isNegative);
        expect(chartVirtualRect.top, isNegative);
      });
    });

    group('pan events while scalable', () {
      final leafFinder = find.byType(CandlestickChartLeaf);

      TransformationController zoomedController() {
        final controller =
            TransformationController(Matrix4.diagonal3Values(3, 3, 1));
        addTearDown(controller.dispose);
        return controller;
      }

      Widget zoomedChart(
        TransformationController controller,
        CandlestickTouchData candlestickTouchData,
      ) {
        return createTestWidget(
          chart: CandlestickChart(
            CandlestickChartData(
              minX: 0,
              maxX: 10,
              minY: 0,
              maxY: 10,
              titlesData: const FlTitlesData(show: false),
              gridData: const FlGridData(show: false),
              candlestickTouchData: candlestickTouchData,
              candlestickSpots: List.generate(
                11,
                (i) => CandlestickSpot(
                  x: i.toDouble(),
                  open: 4,
                  high: 8,
                  low: 2,
                  close: 6,
                ),
              ),
            ),
            transformationConfig: FlTransformationConfig(
              scaleAxis: FlScaleAxis.horizontal,
              maxScale: 10,
              transformationController: controller,
            ),
          ),
        );
      }

      testWidgets('sends pan events when dragging a zoomed chart',
          (tester) async {
        final events = <(FlTouchEvent, CandlestickTouchResponse?)>[];
        final controller = zoomedController();
        await tester.pumpWidget(
          zoomedChart(
            controller,
            CandlestickTouchData(
              touchCallback: (event, response) => events.add((event, response)),
            ),
          ),
        );
        final translationBefore = controller.value.getTranslation().x;

        final gesture = await tester.startGesture(tester.getCenter(leafFinder));
        await tester.pump(const Duration(milliseconds: 20));
        await gesture.moveBy(const Offset(-30, 0));
        await gesture.moveBy(const Offset(-30, 0));
        await gesture.up();
        await tester.pump(const Duration(seconds: 1));

        final pans = events
            .where(
              (e) =>
                  e.$1 is FlPanStartEvent ||
                  e.$1 is FlPanUpdateEvent ||
                  e.$1 is FlPanEndEvent,
            )
            .toList();
        expect(
          pans.map((e) => e.$1.runtimeType),
          [FlPanStartEvent, FlPanUpdateEvent, FlPanEndEvent],
        );
        final (start, startResponse) = pans.first;
        expect(startResponse!.touchLocation, start.localPosition);
        expect(controller.value.getTranslation().x, isNot(translationBefore));
      });

      testWidgets('keeps the built-in tooltip while panning a zoomed chart',
          (tester) async {
        final controller = zoomedController();
        await tester.pumpWidget(
          zoomedChart(
            controller,
            CandlestickTouchData(touchCallback: (_, __) {}),
          ),
        );
        CandlestickChartData data() =>
            tester.widget<CandlestickChartLeaf>(leafFinder).data;
        (double?, double?) indicatorPosition() =>
            (data().touchedPointIndicator?.x, data().touchedPointIndicator?.y);
        final rect = tester.getRect(leafFinder);
        final spot = Offset(rect.left + rect.width * 0.3, rect.center.dy);

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: rect.topLeft - const Offset(10, 10));
        await mouse.moveTo(spot);
        await tester.pump();
        expect(data().showingTooltipIndicators, [1]);
        expect(data().touchedPointIndicator, isNotNull);
        final indicatorBefore = indicatorPosition();

        await mouse.down(spot);
        await tester.pump(const Duration(milliseconds: 20));
        await mouse.moveBy(const Offset(-30, 0));
        await mouse.moveBy(const Offset(-30, 0));
        await tester.pump();
        expect(data().showingTooltipIndicators, [1]);
        expect(indicatorPosition(), indicatorBefore);

        await mouse.up();
        await tester.pump(const Duration(seconds: 1));
        expect(data().showingTooltipIndicators, [1]);
        expect(indicatorPosition(), indicatorBefore);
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
                return CandlestickChart(
                  CandlestickChartData(
                    minX: 0,
                    maxX: 10,
                    minY: 0,
                    maxY: 10,
                    titlesData: const FlTitlesData(show: false),
                    gridData: const FlGridData(show: false),
                    candlestickTouchData:
                        CandlestickTouchData(touchCallback: (_, __) {}),
                    candlestickSpots: List.generate(
                      11,
                      (i) => CandlestickSpot(
                        x: i.toDouble(),
                        open: 4,
                        high: 8,
                        low: 2,
                        close: 6,
                      ),
                    ),
                  ),
                  transformationConfig: FlTransformationConfig(
                    scaleAxis: scaleAxis,
                    transformationController: controller,
                  ),
                );
              },
            ),
          ),
        );
        CandlestickChartData data() =>
            tester.widget<CandlestickChartLeaf>(leafFinder).data;
        final rect = tester.getRect(leafFinder);

        final gesture = await tester.startGesture(
          Offset(rect.left + rect.width * 0.5, rect.center.dy),
        );
        await tester.pump(const Duration(milliseconds: 20));
        await gesture.moveBy(const Offset(0, 20));
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump();
        expect(data().showingTooltipIndicators, [5]);

        setScaleAxis(() => scaleAxis = FlScaleAxis.horizontal);
        await tester.pump();
        await gesture.moveBy(const Offset(0, 10));
        await gesture.up();
        await tester.pump(const Duration(seconds: 1));

        expect(data().showingTooltipIndicators, isEmpty);
        expect(data().touchedPointIndicator, isNull);
      });
    });
  });
}
