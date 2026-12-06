import 'dart:math' show pi;

import 'package:fl_chart/fl_chart.dart';
import 'package:fl_chart/src/chart/radar_chart/radar_chart_renderer.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('RadarChart hit test', () {
    late int below;
    late List<(FlTouchEvent, RadarTouchResponse?)> events;

    setUp(() {
      below = 0;
      events = [];
    });

    const center = Offset(100, 100);
    const axis2Angle = 0.3 * pi;
    final maxSpot = center + Offset.fromDirection(axis2Angle, 80);

    RadarChartData createData({RadarShape radarShape = RadarShape.polygon}) {
      return RadarChartData(
        radarShape: radarShape,
        dataSets: [
          RadarDataSet(
            dataEntries: const [
              RadarEntry(value: 1),
              RadarEntry(value: 2),
              RadarEntry(value: 3),
              RadarEntry(value: 2),
              RadarEntry(value: 1),
            ],
          ),
        ],
        getTitle: (index, angle) => RadarChartTitle(text: 'T$index'),
        radarTouchData: RadarTouchData(
          touchCallback: (event, response) => events.add((event, response)),
        ),
      );
    }

    Widget overWidgetBelow(RadarChartData data) {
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
                RadarChart(data),
              ],
            ),
          ),
        ),
      );
    }

    Offset chartOffset(WidgetTester tester, Offset local) =>
        tester.getTopLeft(find.byType(RadarChart)) + local;

    testWidgets('a tap outside the polygon border reaches the widget below',
        (tester) async {
      await tester.pumpWidget(overWidgetBelow(createData()));

      await tester.tapAt(chartOffset(tester, const Offset(5, 5)));
      await tester.pumpAndSettle();
      expect(below, 1);

      final title2 = center + Offset.fromDirection(axis2Angle, 103);
      await tester.tapAt(chartOffset(tester, title2));
      await tester.pumpAndSettle();
      expect(below, 2);
      expect(events, isEmpty);
    });

    testWidgets('a tap outside the circle border reaches the widget below',
        (tester) async {
      await tester.pumpWidget(
        overWidgetBelow(createData(radarShape: RadarShape.circle)),
      );

      final outside = center + Offset.fromDirection(0.1 * pi, 85);
      await tester.tapAt(chartOffset(tester, outside));
      await tester.pumpAndSettle();

      expect(below, 1);
      expect(events, isEmpty);
    });

    testWidgets(
        'a tap on a spot on the border or just outside it goes to the chart',
        (tester) async {
      await tester.pumpWidget(overWidgetBelow(createData()));

      await tester.tapAt(chartOffset(tester, maxSpot));
      await tester.pumpAndSettle();
      expect(events, isNotEmpty);
      expect(events.last.$2!.touchedSpot!.touchedRadarEntryIndex, 2);

      events.clear();
      final justOutside = maxSpot + Offset.fromDirection(axis2Angle, 5);
      await tester.tapAt(chartOffset(tester, justOutside));
      await tester.pumpAndSettle();
      expect(events, isNotEmpty);
      expect(events.last.$2!.touchedSpot!.touchedRadarEntryIndex, 2);
      expect(below, 0);
    });

    testWidgets('a tap inside the border off the spots goes to the chart',
        (tester) async {
      await tester.pumpWidget(overWidgetBelow(createData()));

      await tester.tapAt(chartOffset(tester, center));
      await tester.pumpAndSettle();

      expect(events, isNotEmpty);
      expect(events.last.$2!.touchedSpot, isNull);
      expect(below, 0);
    });

    testWidgets('a mouse moving off the border gets an exit event',
        (tester) async {
      await tester.pumpWidget(overWidgetBelow(createData()));

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer();
      addTearDown(gesture.removePointer);
      await gesture.moveTo(chartOffset(tester, maxSpot));
      await tester.pump();
      await gesture.moveTo(chartOffset(tester, const Offset(5, 5)));
      await tester.pump();

      expect(events.map((e) => e.$1), contains(isA<FlPointerExitEvent>()));
    });

    testWidgets('a drag that starts on a spot and leaves still ends',
        (tester) async {
      await tester.pumpWidget(overWidgetBelow(createData()));

      final gesture = await tester.startGesture(chartOffset(tester, maxSpot));
      await gesture.moveTo(chartOffset(tester, const Offset(5, 5)));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(events.map((e) => e.$1), contains(isA<FlPanEndEvent>()));
    });

    testWidgets('the hit test path holds the chart only inside the border',
        (tester) async {
      await tester.pumpWidget(overWidgetBelow(createData()));

      bool hitsChart(Offset local) => tester
          .hitTestOnBinding(chartOffset(tester, local))
          .path
          .any((entry) => entry.target is RenderRadarChart);

      expect(hitsChart(center), isTrue);
      expect(hitsChart(const Offset(5, 5)), isFalse);
    });

    testWidgets('an opaque ancestor gets a tap outside the border',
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
                child: RadarChart(createData()),
              ),
            ),
          ),
        ),
      );

      await tester.tapAt(chartOffset(tester, const Offset(5, 5)));
      await tester.pumpAndSettle();

      expect(ancestor, 1);
      expect(events, isEmpty);
    });
  });
}
