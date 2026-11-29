import 'package:fl_chart/fl_chart.dart';
import 'package:fl_chart/src/chart/gauge_chart/gauge_chart_renderer.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('GaugeChart widget', () {
    testWidgets('builds with initial data and renders leaf', (tester) async {
      final data = GaugeChartData(
        rings: const [
          GaugeProgressRing(value: 0.4, color: Colors.red, width: 8),
        ],
      );

      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: const MediaQueryData(),
            child: GaugeChart(data),
          ),
        ),
      );

      expect(find.byType(GaugeChart), findsOneWidget);
      expect(find.byType(GaugeChartLeaf), findsOneWidget);
    });

    testWidgets(
      'updates tween when data changes (implicit animation)',
      (tester) async {
        final dataA = GaugeChartData(
          rings: const [
            GaugeProgressRing(value: 0.2, color: Colors.red, width: 6),
          ],
          sweepAngle: 180,
        );

        final dataB = GaugeChartData(
          rings: const [
            GaugeProgressRing(value: 0.8, color: Colors.blue, width: 10),
          ],
          startDegreeOffset: 30,
        );

        Widget build(GaugeChartData d) => Directionality(
              textDirection: TextDirection.ltr,
              child: MediaQuery(
                data: const MediaQueryData(),
                child: GaugeChart(
                  d,
                  // Short animation for test speed
                  duration: const Duration(milliseconds: 50),
                ),
              ),
            );

        await tester.pumpWidget(build(dataA));
        expect(find.byType(GaugeChartLeaf), findsOneWidget);

        // Update with new data should start an implicit animation
        await tester.pumpWidget(build(dataB));

        // Advance half of the animation
        await tester.pump(const Duration(milliseconds: 25));
        expect(find.byType(GaugeChartLeaf), findsOneWidget);

        // Finish the animation
        await tester.pumpAndSettle();
        expect(find.byType(GaugeChartLeaf), findsOneWidget);
      },
    );
  });

  group('GaugeChart hit test', () {
    late int below;
    late List<(FlTouchEvent, GaugeTouchResponse?)> events;

    setUp(() {
      below = 0;
      events = [];
    });

    const onValue = Offset(32.8, 32.8);
    const offValue = Offset(167.2, 32.8);
    const outsideSweep = Offset(100, 170);

    GaugeChartData createData({
      GaugeRing ring = const GaugeProgressRing(
        value: 0.5,
        color: Colors.red,
        width: 10,
      ),
      bool enabled = true,
    }) {
      return GaugeChartData(
        startDegreeOffset: 180,
        sweepAngle: 180,
        rings: [ring],
        touchData: GaugeTouchData(
          enabled: enabled,
          touchCallback: (event, response) => events.add((event, response)),
        ),
      );
    }

    Widget overWidgetBelow(GaugeChartData data) {
      return Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(
            width: 200,
            height: 200,
            child: Stack(
              children: [
                Positioned.fill(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => below++,
                  ),
                ),
                GaugeChart(data),
              ],
            ),
          ),
        ),
      );
    }

    Offset chartOffset(WidgetTester tester, Offset local) =>
        tester.getTopLeft(find.byType(GaugeChart)) + local;

    testWidgets(
        'a tap outside the sweep or at the center reaches the widget below',
        (tester) async {
      await tester.pumpWidget(overWidgetBelow(createData()));

      await tester.tapAt(chartOffset(tester, outsideSweep));
      await tester.pumpAndSettle();
      expect(below, 1);

      await tester.tapAt(chartOffset(tester, const Offset(100, 100)));
      await tester.pumpAndSettle();
      expect(below, 2);
      expect(events, isEmpty);
    });

    testWidgets('a tap on the ring still goes to the chart', (tester) async {
      await tester.pumpWidget(overWidgetBelow(createData()));

      for (final position in [onValue, offValue]) {
        events.clear();
        await tester.tapAt(chartOffset(tester, position));
        await tester.pumpAndSettle();
        expect(events, isNotEmpty);
        expect(events.last.$2!.touchedRing!.touchedRingIndex, 0);
      }
      expect(below, 0);

      events.clear();
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(
        overWidgetBelow(
          createData(
            ring: const GaugeZonesRing(
              zones: [GaugeZone(from: 0, to: 0.3, color: Colors.green)],
              width: 10,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tapAt(chartOffset(tester, offValue));
      await tester.pumpAndSettle();
      expect(events, isNotEmpty);
      expect(events.last.$2!.touchedRing!.touchedRingIndex, 0);
      expect(events.last.$2!.touchedRing!.touchedZone, isNull);
      expect(below, 0);
    });

    testWidgets('a disabled touch lets a tap on the ring through',
        (tester) async {
      await tester.pumpWidget(overWidgetBelow(createData(enabled: false)));

      await tester.tapAt(chartOffset(tester, onValue));
      await tester.pumpAndSettle();

      expect(below, 1);
    });

    testWidgets('a mouse moving off the ring gets an exit event',
        (tester) async {
      await tester.pumpWidget(overWidgetBelow(createData()));

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer();
      addTearDown(gesture.removePointer);
      await gesture.moveTo(chartOffset(tester, onValue));
      await tester.pump();
      await gesture.moveTo(chartOffset(tester, outsideSweep));
      await tester.pump();

      expect(events.map((e) => e.$1), contains(isA<FlPointerExitEvent>()));
    });

    testWidgets('a drag that starts on the ring and leaves still ends',
        (tester) async {
      await tester.pumpWidget(overWidgetBelow(createData()));

      final gesture = await tester.startGesture(chartOffset(tester, onValue));
      await gesture.moveTo(chartOffset(tester, outsideSweep));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(events.map((e) => e.$1), contains(isA<FlPanEndEvent>()));
    });

    testWidgets('the hit test path holds the chart only on the ring',
        (tester) async {
      await tester.pumpWidget(overWidgetBelow(createData()));

      bool hitsChart(Offset local) => tester
          .hitTestOnBinding(chartOffset(tester, local))
          .path
          .any((entry) => entry.target is RenderGaugeChart);

      expect(hitsChart(onValue), isTrue);
      expect(hitsChart(outsideSweep), isFalse);
    });

    testWidgets('an opaque ancestor gets a tap outside the ring',
        (tester) async {
      var ancestor = 0;
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: Center(
            child: SizedBox(
              width: 200,
              height: 200,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => ancestor++,
                child: GaugeChart(createData()),
              ),
            ),
          ),
        ),
      );

      await tester.tapAt(chartOffset(tester, outsideSweep));
      await tester.pumpAndSettle();

      expect(ancestor, 1);
      expect(events, isEmpty);
    });
  });
}
