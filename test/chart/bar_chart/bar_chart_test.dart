import 'package:fl_chart/src/chart/bar_chart/bar_chart.dart';
import 'package:fl_chart/src/chart/bar_chart/bar_chart_data.dart';
import 'package:fl_chart/src/chart/bar_chart/bar_chart_renderer.dart';
import 'package:fl_chart/src/chart/base/axis_chart/axis_chart_data.dart';
import 'package:fl_chart/src/chart/base/axis_chart/axis_chart_scaffold_widget.dart';
import 'package:fl_chart/src/chart/base/axis_chart/scale_axis.dart';
import 'package:fl_chart/src/chart/base/axis_chart/transformation_config.dart';
import 'package:fl_chart/src/chart/base/base_chart/fl_touch_event.dart';
import 'package:fl_chart/src/extensions/bar_chart_data_extension.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget createTestWidget({
    required BarChart chart,
  }) {
    return MaterialApp(
      home: chart,
    );
  }

  group('BarChart', () {
    group('throws AssertionError for', () {
      final verticallyScalableAlignments = [
        BarChartAlignment.start,
        BarChartAlignment.center,
        BarChartAlignment.end,
      ];
      for (final alignment in verticallyScalableAlignments) {
        testWidgets('FlScaleAxis.horizontal with $alignment', (tester) async {
          expect(
            () => tester.pumpWidget(
              createTestWidget(
                chart: BarChart(
                  BarChartData(
                    alignment: alignment,
                  ),
                  transformationConfig: const FlTransformationConfig(
                    scaleAxis: FlScaleAxis.horizontal,
                  ),
                ),
              ),
            ),
            throwsAssertionError,
          );
        });
      }

      for (final alignment in verticallyScalableAlignments) {
        testWidgets('FlScaleAxis.free with $alignment', (tester) async {
          expect(
            () => tester.pumpWidget(
              createTestWidget(
                chart: BarChart(
                  BarChartData(
                    alignment: alignment,
                  ),
                  transformationConfig: const FlTransformationConfig(
                    scaleAxis: FlScaleAxis.free,
                  ),
                ),
              ),
            ),
            throwsAssertionError,
          );
        });
      }
    });

    group('allows passing', () {
      for (final alignment in BarChartAlignment.values) {
        testWidgets('FlScaleAxis.none with $alignment', (tester) async {
          await tester.pumpWidget(
            createTestWidget(
              chart: BarChart(
                BarChartData(alignment: alignment),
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
        });
      }

      for (final alignment in BarChartAlignment.values) {
        testWidgets('FlScaleAxis.vertical with $alignment', (tester) async {
          await tester.pumpWidget(
            createTestWidget(
              chart: BarChart(
                BarChartData(alignment: alignment),
                transformationConfig: const FlTransformationConfig(
                  scaleAxis: FlScaleAxis.vertical,
                ),
              ),
            ),
          );
        });
      }

      final scalableAlignments = [
        BarChartAlignment.spaceAround,
        BarChartAlignment.spaceBetween,
        BarChartAlignment.spaceEvenly,
      ];

      for (final alignment in scalableAlignments) {
        testWidgets('FlScaleAxis.free with $alignment', (tester) async {
          await tester.pumpWidget(
            createTestWidget(
              chart: BarChart(
                BarChartData(alignment: alignment),
                transformationConfig: const FlTransformationConfig(
                  scaleAxis: FlScaleAxis.free,
                ),
              ),
            ),
          );
        });
      }

      for (final alignment in scalableAlignments) {
        testWidgets('FlScaleAxis.horizontal with $alignment', (tester) async {
          await tester.pumpWidget(
            createTestWidget(
              chart: BarChart(
                BarChartData(alignment: alignment),
                transformationConfig: const FlTransformationConfig(
                  scaleAxis: FlScaleAxis.horizontal,
                ),
              ),
            ),
          );
        });
      }
    });

    group('renders axis labels with a large reserved size when rotated', () {
      BarChartData createData(int rotationQuarterTurns) {
        return BarChartData(
          rotationQuarterTurns: rotationQuarterTurns,
          minY: 0,
          maxY: 10,
          barGroups: [
            for (final x in [1, 2, 3, 4])
              BarChartGroupData(
                x: x,
                barRods: [
                  BarChartRodData(toY: x.toDouble()),
                ],
              ),
          ],
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 25,
                interval: 2,
                getTitlesWidget: (value, meta) {
                  return Text('left-${value.toInt()}');
                },
              ),
            ),
            topTitles: const AxisTitles(),
            rightTitles: const AxisTitles(),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 115,
                getTitlesWidget: (value, meta) {
                  return Text('bottom-${value.toInt()}');
                },
              ),
            ),
          ),
        );
      }

      for (final rotationQuarterTurns in [1, 3]) {
        testWidgets(
          'with rotationQuarterTurns: $rotationQuarterTurns (#1963)',
          (tester) async {
            await tester.pumpWidget(
              MaterialApp(
                home: Scaffold(
                  body: Center(
                    child: SizedBox(
                      width: 350,
                      height: 120,
                      // The 2px border insets the chart to 346x116, which is
                      // slightly shorter than the bottom titles reserved size.
                      child: Container(
                        decoration: BoxDecoration(
                          border: Border.all(width: 2),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: BarChart(createData(rotationQuarterTurns)),
                      ),
                    ),
                  ),
                ),
              ),
            );

            final chartRect = tester.getRect(find.byType(BarChart));

            for (final x in [1, 2, 3, 4]) {
              final bottomTitle = find.text('bottom-$x');
              expect(bottomTitle, findsOneWidget);
              expect(tester.getSize(bottomTitle).isEmpty, isFalse);
              expect(chartRect.overlaps(tester.getRect(bottomTitle)), isTrue);
            }
            for (var y = 0; y <= 10; y += 2) {
              final leftTitle = find.text('left-$y');
              expect(leftTitle, findsOneWidget);
              expect(tester.getSize(leftTitle).isEmpty, isFalse);
              expect(chartRect.overlaps(tester.getRect(leftTitle)), isTrue);
            }
          },
        );
      }
    });

    testWidgets('has correct default values', (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          chart: BarChart(
            BarChartData(),
          ),
        ),
      );

      final barChart = tester.widget<BarChart>(find.byType(BarChart));
      expect(barChart.transformationConfig, const FlTransformationConfig());
    });

    testWidgets('passes interaction parameters to AxisChartScaffoldWidget',
        (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          chart: BarChart(
            BarChartData(),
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
          chart: BarChart(
            BarChartData(),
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
            chart: BarChart(
              BarChartData(),
              transformationConfig: FlTransformationConfig(
                scaleAxis: scaleAxis,
              ),
            ),
          ),
        );

        final barChartLeaf = tester.widget<BarChartLeaf>(
          find.byType(BarChartLeaf),
        );
        expect(barChartLeaf.canBeScaled, true);
      });
    }

    testWidgets('passes canBeScaled false for FlScaleAxis.none',
        (tester) async {
      await tester.pumpWidget(
        createTestWidget(
          chart: BarChart(
            BarChartData(),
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

      final barChartLeaf = tester.widget<BarChartLeaf>(
        find.byType(BarChartLeaf),
      );
      expect(barChartLeaf.canBeScaled, false);
    });

    group('touch gesture', () {
      testWidgets('does not scale with FlScaleAxis.none', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            chart: BarChart(
              BarChartData(),
            ),
          ),
        );

        final barChartCenterOffset =
            tester.getCenter(find.byType(BarChartLeaf));
        final scaleStart1 = barChartCenterOffset;
        final scaleStart2 = barChartCenterOffset;
        final scaleEnd1 = barChartCenterOffset + const Offset(100, 100);
        final scaleEnd2 = barChartCenterOffset - const Offset(100, 100);

        final gesture1 = await tester.startGesture(scaleStart1);
        final gesture2 = await tester.startGesture(scaleStart2);
        await tester.pump();
        await gesture1.moveTo(scaleEnd1);
        await gesture2.moveTo(scaleEnd2);
        await tester.pump();
        await gesture1.up();
        await gesture2.up();
        await tester.pumpAndSettle();

        final barChartLeaf = tester.widget<BarChartLeaf>(
          find.byType(BarChartLeaf),
        );

        expect(barChartLeaf.chartVirtualRect, isNull);
      });

      testWidgets('scales freely with FlScaleAxis.free', (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            chart: BarChart(
              BarChartData(alignment: BarChartAlignment.spaceEvenly),
              transformationConfig: const FlTransformationConfig(
                scaleAxis: FlScaleAxis.free,
              ),
            ),
          ),
        );

        final barChartCenterOffset =
            tester.getCenter(find.byType(BarChartLeaf));
        final scaleStart1 = barChartCenterOffset;
        final scaleStart2 = barChartCenterOffset;
        final scaleEnd1 = barChartCenterOffset + const Offset(100, 100);
        final scaleEnd2 = barChartCenterOffset - const Offset(100, 100);

        final gesture1 = await tester.startGesture(scaleStart1);
        final gesture2 = await tester.startGesture(scaleStart2);
        await tester.pump();
        await gesture1.moveTo(scaleEnd1);
        await gesture2.moveTo(scaleEnd2);
        await tester.pump();
        await gesture1.up();
        await gesture2.up();
        await tester.pumpAndSettle();

        final barChartLeaf = tester.widget<BarChartLeaf>(
          find.byType(BarChartLeaf),
        );
        final renderBox = tester.renderObject<RenderBox>(
          find.byType(BarChartLeaf),
        );
        final chartVirtualRect = barChartLeaf.chartVirtualRect!;

        expect(chartVirtualRect.size, greaterThan(renderBox.size));
        expect(chartVirtualRect.left, isNegative);
        expect(chartVirtualRect.top, isNegative);
      });

      testWidgets('scales horizontally with FlScaleAxis.horizontal',
          (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            chart: BarChart(
              BarChartData(),
              transformationConfig: const FlTransformationConfig(
                scaleAxis: FlScaleAxis.horizontal,
              ),
            ),
          ),
        );

        final chartCenterOffset = tester.getCenter(find.byType(BarChartLeaf));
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

        final barChartLeaf = tester.widget<BarChartLeaf>(
          find.byType(BarChartLeaf),
        );
        final renderBox = tester.renderObject<RenderBox>(
          find.byType(BarChartLeaf),
        );
        final chartVirtualRect = barChartLeaf.chartVirtualRect!;

        expect(chartVirtualRect.size.height, renderBox.size.height);
        expect(chartVirtualRect.size.width, greaterThan(renderBox.size.width));
        expect(chartVirtualRect.left, isNegative);
        expect(chartVirtualRect.top, 0);
      });

      testWidgets('scales vertically with FlScaleAxis.vertical',
          (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            chart: BarChart(
              BarChartData(),
              transformationConfig: const FlTransformationConfig(
                scaleAxis: FlScaleAxis.vertical,
              ),
            ),
          ),
        );

        final chartCenterOffset = tester.getCenter(find.byType(BarChartLeaf));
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

        final barChartLeaf = tester.widget<BarChartLeaf>(
          find.byType(BarChartLeaf),
        );
        final renderBox = tester.renderObject<RenderBox>(
          find.byType(BarChartLeaf),
        );
        final chartVirtualRect = barChartLeaf.chartVirtualRect!;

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
              chart: BarChart(
                BarChartData(),
                transformationConfig: const FlTransformationConfig(
                  scaleAxis: FlScaleAxis.horizontal,
                ),
              ),
            ),
          );

          final chartCenterOffset = tester.getCenter(find.byType(BarChartLeaf));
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

          final barChartLeafBeforePan = tester.widget<BarChartLeaf>(
            find.byType(BarChartLeaf),
          );
          final chartVirtualRectBeforePan =
              barChartLeafBeforePan.chartVirtualRect!;
          expect(chartVirtualRectBeforePan.top, 0);

          const panOffset = Offset(100, 100);
          await tester.dragFrom(chartCenterOffset, panOffset);
          await tester.pumpAndSettle();

          final barChartLeafAfterPan = tester.widget<BarChartLeaf>(
            find.byType(BarChartLeaf),
          );
          final chartVirtualRectAfterPan =
              barChartLeafAfterPan.chartVirtualRect!;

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
              chart: BarChart(
                BarChartData(),
                transformationConfig: const FlTransformationConfig(
                  scaleAxis: FlScaleAxis.vertical,
                ),
              ),
            ),
          );

          final chartCenterOffset = tester.getCenter(find.byType(BarChartLeaf));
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

          final barChartLeafBeforePan = tester.widget<BarChartLeaf>(
            find.byType(BarChartLeaf),
          );
          final chartVirtualRectBeforePan =
              barChartLeafBeforePan.chartVirtualRect!;
          expect(chartVirtualRectBeforePan.left, 0);

          const panOffset = Offset(100, 100);
          await tester.dragFrom(chartCenterOffset, panOffset);
          await tester.pumpAndSettle();

          final barChartLeafAfterPan = tester.widget<BarChartLeaf>(
            find.byType(BarChartLeaf),
          );
          final chartVirtualRectAfterPan =
              barChartLeafAfterPan.chartVirtualRect!;

          expect(chartVirtualRectAfterPan.left, 0);
          expect(
            chartVirtualRectAfterPan.top,
            greaterThan(chartVirtualRectBeforePan.top),
          );
        });

        testWidgets('freely with FlScaleAxis.free', (tester) async {
          await tester.pumpWidget(
            createTestWidget(
              chart: BarChart(
                BarChartData(),
                transformationConfig: const FlTransformationConfig(
                  scaleAxis: FlScaleAxis.free,
                ),
              ),
            ),
          );

          final chartCenterOffset = tester.getCenter(find.byType(BarChartLeaf));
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

          final barChartLeafBeforePan = tester.widget<BarChartLeaf>(
            find.byType(BarChartLeaf),
          );
          final chartVirtualRectBeforePan =
              barChartLeafBeforePan.chartVirtualRect!;
          expect(chartVirtualRectBeforePan.top, isNegative);
          expect(chartVirtualRectBeforePan.left, isNegative);

          const panOffset = Offset(100, 100);
          await tester.dragFrom(chartCenterOffset, panOffset);
          await tester.pumpAndSettle();

          final barChartLeafAfterPan = tester.widget<BarChartLeaf>(
            find.byType(BarChartLeaf),
          );
          final chartVirtualRectAfterPan =
              barChartLeafAfterPan.chartVirtualRect!;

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
              chart: BarChart(
                BarChartData(),
                transformationConfig: const FlTransformationConfig(
                  scaleAxis: FlScaleAxis.horizontal,
                ),
              ),
            ),
          );

          final chartCenterOffset = tester.getCenter(find.byType(BarChartLeaf));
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

          final barChartLeafBeforePan = tester.widget<BarChartLeaf>(
            find.byType(BarChartLeaf),
          );

          final chartVirtualRectBeforePan =
              barChartLeafBeforePan.chartVirtualRect!;
          expect(chartVirtualRectBeforePan.top, 0);

          final pointer = TestPointer(1, PointerDeviceKind.trackpad);
          const leftAndUp = Offset(-100, -100);
          await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
          await tester.pump();
          await tester.sendEventToBinding(pointer.scroll(leftAndUp));
          await tester.pump();

          final barChartLeafAfterPan = tester.widget<BarChartLeaf>(
            find.byType(BarChartLeaf),
          );
          final chartVirtualRectAfterPan =
              barChartLeafAfterPan.chartVirtualRect!;

          expect(
            chartVirtualRectAfterPan.left,
            greaterThan(chartVirtualRectBeforePan.left),
          );
          expect(chartVirtualRectAfterPan.top, 0);
        });

        testWidgets('vertically with FlScaleAxis.vertical', (tester) async {
          await tester.pumpWidget(
            createTestWidget(
              chart: BarChart(
                BarChartData(),
                transformationConfig: const FlTransformationConfig(
                  scaleAxis: FlScaleAxis.vertical,
                ),
              ),
            ),
          );

          final chartCenterOffset = tester.getCenter(find.byType(BarChartLeaf));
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

          final barChartLeafBeforePan = tester.widget<BarChartLeaf>(
            find.byType(BarChartLeaf),
          );

          final chartVirtualRectBeforePan =
              barChartLeafBeforePan.chartVirtualRect!;
          expect(chartVirtualRectBeforePan.left, 0);

          final pointer = TestPointer(1, PointerDeviceKind.trackpad);
          const leftAndUp = Offset(-100, -100);
          await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
          await tester.pump();
          await tester.sendEventToBinding(pointer.scroll(leftAndUp));
          await tester.pump();

          final barChartLeafAfterPan = tester.widget<BarChartLeaf>(
            find.byType(BarChartLeaf),
          );
          final chartVirtualRectAfterPan =
              barChartLeafAfterPan.chartVirtualRect!;

          expect(chartVirtualRectAfterPan.left, 0);
          expect(
            chartVirtualRectAfterPan.top,
            greaterThan(chartVirtualRectBeforePan.top),
          );
        });

        testWidgets('freely with FlScaleAxis.free', (tester) async {
          await tester.pumpWidget(
            createTestWidget(
              chart: BarChart(
                BarChartData(),
                transformationConfig: const FlTransformationConfig(
                  scaleAxis: FlScaleAxis.free,
                ),
              ),
            ),
          );

          final chartCenterOffset = tester.getCenter(find.byType(BarChartLeaf));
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

          final barChartLeafBeforePan = tester.widget<BarChartLeaf>(
            find.byType(BarChartLeaf),
          );

          final chartVirtualRectBeforePan =
              barChartLeafBeforePan.chartVirtualRect!;

          final pointer = TestPointer(1, PointerDeviceKind.trackpad);
          const leftAndUp = Offset(-100, -100);
          await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
          await tester.pump();
          await tester.sendEventToBinding(pointer.scroll(leftAndUp));
          await tester.pump();

          final barChartLeafAfterPan = tester.widget<BarChartLeaf>(
            find.byType(BarChartLeaf),
          );
          final chartVirtualRectAfterPan =
              barChartLeafAfterPan.chartVirtualRect!;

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
              chart: BarChart(
                BarChartData(),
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
          final chartCenterOffset = tester.getCenter(find.byType(BarChartLeaf));
          const scrollAmount = Offset(0, -100);

          await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
          await tester.pump();
          await tester.sendEventToBinding(pointer.scroll(scrollAmount));
          await tester.pump();

          final barChartLeaf = tester.widget<BarChartLeaf>(
            find.byType(BarChartLeaf),
          );
          expect(barChartLeaf.chartVirtualRect, null);
        },
      );

      for (final scaleAxis in FlScaleAxis.scalingEnabledAxis) {
        testWidgets(
          'does not scale when trackpadScrollCausesScale is false '
          'for $scaleAxis',
          (tester) async {
            await tester.pumpWidget(
              createTestWidget(
                chart: BarChart(
                  BarChartData(),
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
              find.byType(BarChartLeaf),
            );
            const scrollAmount = Offset(0, -100);

            await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
            await tester.pump();
            await tester.sendEventToBinding(pointer.scroll(scrollAmount));
            await tester.pump();

            final barChartLeaf = tester.widget<BarChartLeaf>(
              find.byType(BarChartLeaf),
            );
            expect(barChartLeaf.chartVirtualRect, null);
          },
        );
      }

      testWidgets('scales horizontally with FlScaleAxis.horizontal',
          (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            chart: BarChart(
              BarChartData(),
              transformationConfig: const FlTransformationConfig(
                scaleAxis: FlScaleAxis.horizontal,
                trackpadScrollCausesScale: true,
              ),
            ),
          ),
        );

        final pointer = TestPointer(1, PointerDeviceKind.trackpad);
        final chartCenterOffset = tester.getCenter(find.byType(BarChartLeaf));
        const scrollAmount = Offset(0, -100);

        await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
        await tester.pump();
        await tester.sendEventToBinding(pointer.scroll(scrollAmount));
        await tester.pump();

        final barChartLeaf = tester.widget<BarChartLeaf>(
          find.byType(BarChartLeaf),
        );
        final renderBox = tester.renderObject<RenderBox>(
          find.byType(BarChartLeaf),
        );
        final chartVirtualRect = barChartLeaf.chartVirtualRect!;

        expect(chartVirtualRect.size.height, renderBox.size.height);
        expect(chartVirtualRect.size.width, greaterThan(renderBox.size.width));
        expect(chartVirtualRect.left, isNegative);
        expect(chartVirtualRect.top, 0);
      });

      testWidgets('scales vertically with FlScaleAxis.vertical',
          (tester) async {
        await tester.pumpWidget(
          createTestWidget(
            chart: BarChart(
              BarChartData(),
              transformationConfig: const FlTransformationConfig(
                scaleAxis: FlScaleAxis.vertical,
                trackpadScrollCausesScale: true,
              ),
            ),
          ),
        );

        final pointer = TestPointer(1, PointerDeviceKind.trackpad);
        final chartCenterOffset = tester.getCenter(find.byType(BarChartLeaf));
        const scrollAmount = Offset(0, -100);

        await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
        await tester.pump();
        await tester.sendEventToBinding(pointer.scroll(scrollAmount));
        await tester.pump();

        final barChartLeaf = tester.widget<BarChartLeaf>(
          find.byType(BarChartLeaf),
        );
        final renderBox = tester.renderObject<RenderBox>(
          find.byType(BarChartLeaf),
        );
        final chartVirtualRect = barChartLeaf.chartVirtualRect!;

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
            chart: BarChart(
              BarChartData(),
              transformationConfig: const FlTransformationConfig(
                scaleAxis: FlScaleAxis.free,
                trackpadScrollCausesScale: true,
              ),
            ),
          ),
        );

        final pointer = TestPointer(1, PointerDeviceKind.trackpad);
        final chartCenterOffset = tester.getCenter(find.byType(BarChartLeaf));
        const scrollAmount = Offset(0, -100);

        await tester.sendEventToBinding(pointer.hover(chartCenterOffset));
        await tester.pump();
        await tester.sendEventToBinding(pointer.scroll(scrollAmount));
        await tester.pump();

        final barChartLeaf =
            tester.widget<BarChartLeaf>(find.byType(BarChartLeaf));
        final renderBox = tester.renderObject<RenderBox>(
          find.byType(BarChartLeaf),
        );
        final chartVirtualRect = barChartLeaf.chartVirtualRect!;

        expect(chartVirtualRect.size, greaterThan(renderBox.size));
        expect(chartVirtualRect.left, isNegative);
        expect(chartVirtualRect.top, isNegative);
      });
    });

    group('built-in touch', () {
      testWidgets('rebuilds only when the touched rod changes', (tester) async {
        var touchCallbacks = 0;
        final data = BarChartData(
          minY: 0,
          maxY: 10,
          titlesData: const FlTitlesData(show: false),
          barTouchData: BarTouchData(
            touchCallback: (_, __) => touchCallbacks++,
          ),
          barGroups: List.generate(
            5,
            (i) => BarChartGroupData(
              x: i,
              barRods: [BarChartRodData(toY: 10, width: 40)],
            ),
          ),
        );
        await tester.pumpWidget(createTestWidget(chart: BarChart(data)));
        await tester.pumpAndSettle();

        final rect = tester.getRect(find.byType(BarChartLeaf));
        final groupsX = data.calculateGroupsX(rect.width);
        Offset groupPosition(int index) =>
            Offset(rect.left + groupsX[index], rect.center.dy);
        BarChartLeaf leaf() =>
            tester.widget<BarChartLeaf>(find.byType(BarChartLeaf));
        List<List<int>> showing() => leaf()
            .data
            .barGroups
            .map((group) => group.showingTooltipIndicators)
            .toList();

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: rect.topLeft - const Offset(10, 10));
        await mouse.moveTo(groupPosition(1));
        await tester.pump();
        final touchedLeaf = leaf();
        expect(showing()[1], [0]);

        // Still on the same rod: no rebuild, but the callback is still called.
        final callbacksBefore = touchCallbacks;
        await mouse.moveTo(groupPosition(1) + const Offset(1, 0));
        await tester.pump();
        expect(leaf(), same(touchedLeaf));
        expect(touchCallbacks, callbacksBefore + 1);

        await mouse.moveTo(groupPosition(3));
        await tester.pump();
        expect(leaf(), isNot(same(touchedLeaf)));
        expect(showing()[1], isEmpty);
        expect(showing()[3], [0]);

        // Between two rods: cleared once.
        final between = (groupPosition(3) + groupPosition(4)) / 2;
        await mouse.moveTo(between);
        await tester.pump();
        final clearedLeaf = leaf();
        expect(showing().every((rods) => rods.isEmpty), isTrue);

        await mouse.moveTo(between + const Offset(1, 0));
        await tester.pump();
        expect(leaf(), same(clearedLeaf));
      });
    });

    group('pan events while scalable', () {
      final leafFinder = find.byType(BarChartLeaf);

      BarChartData chartData(
        BarTouchData barTouchData, {
        int rotationQuarterTurns = 0,
      }) {
        return BarChartData(
          minY: 0,
          maxY: 10,
          titlesData: const FlTitlesData(show: false),
          gridData: const FlGridData(show: false),
          rotationQuarterTurns: rotationQuarterTurns,
          barTouchData: barTouchData,
          barGroups: List.generate(
            5,
            (i) => BarChartGroupData(
              x: i,
              barRods: [BarChartRodData(toY: 10, width: 40)],
            ),
          ),
        );
      }

      TransformationController zoomedController() {
        final controller =
            TransformationController(Matrix4.diagonal3Values(3, 3, 1));
        addTearDown(controller.dispose);
        return controller;
      }

      Widget zoomedChart(
        TransformationController controller,
        BarChartData data,
      ) {
        return createTestWidget(
          chart: BarChart(
            data,
            transformationConfig: FlTransformationConfig(
              scaleAxis: FlScaleAxis.horizontal,
              maxScale: 10,
              transformationController: controller,
            ),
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

      testWidgets('sends pan events when dragging a zoomed chart',
          (tester) async {
        final events = <(FlTouchEvent, BarTouchResponse?)>[];
        final controller = zoomedController();
        await tester.pumpWidget(
          zoomedChart(
            controller,
            chartData(
              BarTouchData(
                touchCallback: (event, response) =>
                    events.add((event, response)),
              ),
            ),
          ),
        );
        final translationBefore = controller.value.getTranslation().x;

        await drag(tester, tester.getCenter(leafFinder));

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
        final data = chartData(BarTouchData(touchCallback: (_, __) {}));
        await tester.pumpWidget(zoomedChart(controller, data));
        BarChartLeaf leaf() => tester.widget<BarChartLeaf>(leafFinder);
        List<List<int>> showing() => leaf()
            .data
            .barGroups
            .map((group) => List.of(group.showingTooltipIndicators))
            .toList();
        final rect = tester.getRect(leafFinder);
        final group0 = Offset(
          rect.left + data.calculateGroupsX(rect.width * 3)[0],
          rect.center.dy,
        );

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        addTearDown(mouse.removePointer);
        await mouse.addPointer(location: rect.topLeft - const Offset(10, 10));
        await mouse.moveTo(group0);
        await tester.pump();
        final showingBefore = showing();
        expect(showingBefore[0], [0]);

        await mouse.down(group0);
        await tester.pump(const Duration(milliseconds: 20));
        await mouse.moveBy(const Offset(-30, 0));
        await mouse.moveBy(const Offset(-30, 0));
        await tester.pump();
        expect(showing(), showingBefore);

        await mouse.up();
        await tester.pump(const Duration(seconds: 1));
        expect(showing(), showingBefore);
      });

      testWidgets(
          'handles its own pan events after becoming scalable during a drag',
          (tester) async {
        var scaleAxis = FlScaleAxis.none;
        late StateSetter setScaleAxis;
        final controller = TransformationController();
        addTearDown(controller.dispose);
        final data = chartData(BarTouchData(touchCallback: (_, __) {}));
        await tester.pumpWidget(
          MaterialApp(
            home: StatefulBuilder(
              builder: (context, setState) {
                setScaleAxis = setState;
                return BarChart(
                  data,
                  transformationConfig: FlTransformationConfig(
                    scaleAxis: scaleAxis,
                    transformationController: controller,
                  ),
                );
              },
            ),
          ),
        );
        List<List<int>> showing() => tester
            .widget<BarChartLeaf>(leafFinder)
            .data
            .barGroups
            .map((group) => group.showingTooltipIndicators)
            .toList();
        final rect = tester.getRect(leafFinder);

        final gesture = await tester.startGesture(
          Offset(
            rect.left + data.calculateGroupsX(rect.width)[0],
            rect.center.dy,
          ),
        );
        await tester.pump(const Duration(milliseconds: 20));
        await gesture.moveBy(const Offset(0, 20));
        await gesture.moveBy(const Offset(0, 10));
        await tester.pump();
        expect(showing()[0], [0]);

        setScaleAxis(() => scaleAxis = FlScaleAxis.horizontal);
        await tester.pump();
        await gesture.moveBy(const Offset(0, 10));
        await gesture.up();
        await tester.pump(const Duration(seconds: 1));

        expect(showing().every((rods) => rods.isEmpty), isTrue);
      });

      testWidgets('positions forwarded pan events in a rotated chart',
          (tester) async {
        final pans = <FlPanStartEvent>[];
        final controller = zoomedController();
        await tester.pumpWidget(
          zoomedChart(
            controller,
            chartData(
              BarTouchData(
                touchCallback: (event, _) {
                  if (event is FlPanStartEvent) pans.add(event);
                },
              ),
              rotationQuarterTurns: 1,
            ),
          ),
        );
        final press = tester.getCenter(leafFinder);
        final leafBox = tester.renderObject<RenderBox>(leafFinder);

        await drag(tester, press);

        expect(pans, hasLength(1));
        expect(
          pans.single.localPosition,
          leafBox.globalToLocal(press + const Offset(-30, 0)),
        );
      });

      testWidgets(
          'gives forwarded pan ends a velocity in the coordinates of a rotated chart',
          (tester) async {
        final pans = <FlTouchEvent>[];
        final controller = zoomedController();
        await tester.pumpWidget(
          zoomedChart(
            controller,
            chartData(
              BarTouchData(
                touchCallback: (event, _) {
                  if (event is FlPanUpdateEvent || event is FlPanEndEvent) {
                    pans.add(event);
                  }
                },
              ),
              rotationQuarterTurns: 1,
            ),
          ),
        );

        await tester.fling(leafFinder, const Offset(-200, 0), 3000);
        await tester.pumpAndSettle();

        final delta = pans.whereType<FlPanUpdateEvent>().first.details.delta;
        final velocity = pans
            .whereType<FlPanEndEvent>()
            .single
            .details
            .velocity
            .pixelsPerSecond;
        expect(delta.dx, closeTo(0, 1e-6));
        expect(delta.dy, isNot(closeTo(0, 1e-6)));
        expect(velocity.dx, closeTo(0, 1e-6));
        expect(velocity.dy.sign, delta.dy.sign);
      });
    });
  });
}
