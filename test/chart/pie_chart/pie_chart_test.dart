import 'package:fl_chart/fl_chart.dart';
import 'package:fl_chart/src/chart/pie_chart/pie_chart_renderer.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('PieChart hit test', () {
    late int below;
    late List<(FlTouchEvent, PieTouchResponse?)> events;

    setUp(() {
      below = 0;
      events = [];
    });

    PieChartData createData({
      double section1Radius = 30,
      Widget? badge,
      double? centerSpaceRadius = 20,
      FlBorderData? borderData,
    }) {
      return PieChartData(
        centerSpaceRadius: centerSpaceRadius,
        borderData: borderData,
        sections: [
          PieChartSectionData(
            value: 1,
            radius: 30,
            badgeWidget: badge,
            badgePositionPercentageOffset: 2,
          ),
          PieChartSectionData(value: 1, radius: section1Radius),
        ],
        pieTouchData: PieTouchData(
          touchCallback: (event, response) => events.add((event, response)),
        ),
      );
    }

    Widget overWidgetBelow(PieChartData data) {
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
                PieChart(data),
              ],
            ),
          ),
        ),
      );
    }

    Offset chartOffset(WidgetTester tester, Offset local) =>
        tester.getTopLeft(find.byType(PieChart)) + local;

    testWidgets('a tap outside the circle reaches the widget below',
        (tester) async {
      await tester.pumpWidget(overWidgetBelow(createData()));

      await tester.tapAt(chartOffset(tester, const Offset(5, 5)));
      await tester.pumpAndSettle();

      expect(below, 1);
      expect(events, isEmpty);
    });

    testWidgets(
        'a tap on the center space or a sections space gap reaches the widget below',
        (tester) async {
      await tester.pumpWidget(overWidgetBelow(createData()));

      await tester.tapAt(chartOffset(tester, const Offset(100, 100)));
      await tester.pumpAndSettle();
      expect(below, 1);

      await tester.tapAt(chartOffset(tester, const Offset(135, 100)));
      await tester.pumpAndSettle();
      expect(below, 2);
      expect(events, isEmpty);
    });

    testWidgets('a tap on a section still goes to the chart', (tester) async {
      await tester.pumpWidget(overWidgetBelow(createData()));

      await tester.tapAt(chartOffset(tester, const Offset(100, 135)));
      await tester.pumpAndSettle();

      expect(events, isNotEmpty);
      expect(events.last.$2!.touchedSection!.touchedSectionIndex, 0);
      expect(below, 0);
    });

    testWidgets(
        'a tap past the edge of a shorter section reaches the widget below',
        (tester) async {
      await tester.pumpWidget(
        overWidgetBelow(createData(section1Radius: 10)),
      );

      await tester.tapAt(chartOffset(tester, const Offset(100, 60)));
      await tester.pumpAndSettle();

      expect(below, 1);
      expect(events, isEmpty);
    });

    testWidgets('a tap on a badge outside the circle still goes to the chart',
        (tester) async {
      await tester.pumpWidget(
        overWidgetBelow(
          createData(
            badge: const SizedBox.square(
              dimension: 20,
              child: ColoredBox(color: Colors.red),
            ),
          ),
        ),
      );

      await tester.tapAt(tester.getCenter(find.byType(ColoredBox)));
      await tester.pumpAndSettle();

      expect(below, 0);
      expect(events, isNotEmpty);
    });

    testWidgets('the hit area follows the chart rect inside a visible border',
        (tester) async {
      await tester.pumpWidget(
        overWidgetBelow(
          createData(
            centerSpaceRadius: double.infinity,
            borderData: FlBorderData(
              show: true,
              border: Border.all(width: 10),
            ),
          ),
        ),
      );

      await tester.tapAt(chartOffset(tester, const Offset(100, 165)));
      await tester.pumpAndSettle();
      expect(events, isNotEmpty);
      expect(events.last.$2!.touchedSection!.touchedSectionIndex, 0);
      expect(below, 0);

      final eventCount = events.length;
      await tester.tapAt(chartOffset(tester, const Offset(5, 5)));
      await tester.pumpAndSettle();
      expect(below, 1);
      expect(events.length, eventCount);
    });

    testWidgets('a mouse moving off the sections gets an exit event',
        (tester) async {
      await tester.pumpWidget(overWidgetBelow(createData()));

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await gesture.addPointer();
      addTearDown(gesture.removePointer);
      await gesture.moveTo(chartOffset(tester, const Offset(100, 135)));
      await tester.pump();
      await gesture.moveTo(chartOffset(tester, const Offset(5, 5)));
      await tester.pump();

      expect(events.map((e) => e.$1), contains(isA<FlPointerExitEvent>()));
    });

    testWidgets('a drag that starts on a section and leaves still ends',
        (tester) async {
      await tester.pumpWidget(overWidgetBelow(createData()));

      final gesture = await tester
          .startGesture(chartOffset(tester, const Offset(100, 135)));
      await gesture.moveTo(chartOffset(tester, const Offset(5, 5)));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(events.map((e) => e.$1), contains(isA<FlPanEndEvent>()));
    });

    testWidgets('the hit test path holds the chart only on a section',
        (tester) async {
      await tester.pumpWidget(overWidgetBelow(createData()));

      bool hitsChart(Offset local) => tester
          .hitTestOnBinding(chartOffset(tester, local))
          .path
          .any((entry) => entry.target is RenderPieChart);

      expect(hitsChart(const Offset(100, 135)), isTrue);
      expect(hitsChart(const Offset(5, 5)), isFalse);
    });

    testWidgets('an opaque ancestor gets a tap outside the circle',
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
                child: PieChart(createData()),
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
