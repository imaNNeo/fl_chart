import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:fl_chart/src/chart/base/axis_chart/axis_chart_helper.dart';
import 'package:fl_chart/src/chart/base/axis_chart/side_titles/side_titles_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Iterable<double> _iterate({
  required double min,
  required double max,
  required double interval,
  bool minIncluded = true,
  double? visibleMin,
  double? visibleMax,
}) =>
    AxisChartHelper().iterateThroughAxis(
      min: min,
      max: max,
      minIncluded: minIncluded,
      baseLine: 0,
      interval: interval,
      visibleMin: visibleMin,
      visibleMax: visibleMax,
    );

Matcher _equalsOrBothNaN(List<double> expected) =>
    pairwiseCompare<double, double>(
      expected,
      (e, a) => e == a || (e.isNaN && a.isNaN),
      'equal or both NaN',
    );

final double _zoomedIn = math.pow(1.1, 140).toDouble();

final List<FlSpot> _spots = [
  for (var i = 0; i < 365; i++)
    FlSpot(i.toDouble(), 100 + 10 * math.sin(i / 10)),
];

FlTitlesData _bottomTitlesOnly(List<TitleMeta> metas, {double? interval}) =>
    FlTitlesData(
      leftTitles: const AxisTitles(),
      topTitles: const AxisTitles(),
      rightTitles: const AxisTitles(),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          interval: interval,
          getTitlesWidget: (value, meta) {
            metas.add(meta);
            return const SizedBox();
          },
        ),
      ),
    );

Widget _host(Widget child) => Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: SizedBox(width: 400, height: 300, child: child),
      ),
    );

void main() {
  group('iterateThroughAxis() with a visible range', () {
    test('the count depends on the visible range, not on the zoom', () {
      const interval = 0.00005;
      final axisViewSize = 400 * _zoomedIn;
      final visibleMin = -1 / axisViewSize * 364;
      final visibleMax = 401 / axisViewSize * 364;
      final count = _iterate(
        min: 0,
        max: 364,
        interval: interval,
        visibleMin: visibleMin,
        visibleMax: visibleMax,
      ).length;
      expect(
        count,
        lessThanOrEqualTo(((visibleMax - visibleMin) / interval).floor() + 7),
      );
    });

    group('falls back to iterating the whole axis', () {
      test('when min == max', () {
        expect(
          _iterate(min: 5, max: 5, interval: 1, visibleMin: 0, visibleMax: 10)
              .toList(),
          _iterate(min: 5, max: 5, interval: 1).toList(),
        );
      });

      test('when min > max', () {
        expect(
          _iterate(min: 10, max: 0, interval: 1, visibleMin: 2, visibleMax: 4)
              .take(20)
              .toList(),
          _iterate(min: 10, max: 0, interval: 1).take(20).toList(),
        );
      });

      test('when the interval is negative', () {
        expect(
          _iterate(min: 0, max: 10, interval: -1, visibleMin: 2, visibleMax: 4)
              .take(20)
              .toList(),
          _iterate(min: 0, max: 10, interval: -1).take(20).toList(),
        );
      });

      test('when the interval is infinite', () {
        expect(
          _iterate(
            min: 0,
            max: 10,
            interval: double.infinity,
            visibleMin: 2,
            visibleMax: 4,
          ).take(20).toList(),
          _equalsOrBothNaN(
            _iterate(min: 0, max: 10, interval: double.infinity)
                .take(20)
                .toList(),
          ),
        );
      });

      test('when the visible range is infinite', () {
        expect(
          _iterate(
            min: 0,
            max: 10,
            interval: 1,
            visibleMin: -double.infinity,
            visibleMax: double.infinity,
          ).take(20).toList(),
          _iterate(min: 0, max: 10, interval: 1).take(20).toList(),
        );
      });

      test('when the start index overflows to infinity', () {
        expect(
          _iterate(
            min: 0,
            max: 1e-9,
            interval: 1e-10,
            visibleMin: -1.7e308,
            visibleMax: 1e-9,
          ).toList(),
          _iterate(min: 0, max: 1e-9, interval: 1e-10).toList(),
        );
      });
    });

    group('keeps the endpoints of the whole axis', () {
      final whole = _iterate(min: 0, max: 100, interval: 1)
          .where((v) => v >= 49 && v <= 61)
          .toList();

      test('with minIncluded', () {
        final values = _iterate(
          min: 0,
          max: 100,
          interval: 1,
          visibleMin: 50.5,
          visibleMax: 60.5,
        ).toList();
        expect(
          values,
          [0.0, for (var i = 49; i <= 61; i++) i.toDouble(), 100.0],
        );
        expect(values.where((v) => v >= 49 && v <= 61).toList(), whole);
      });

      test('without minIncluded', () {
        final values = _iterate(
          min: 0,
          max: 100,
          interval: 1,
          minIncluded: false,
          visibleMin: 50.5,
          visibleMax: 60.5,
        ).toList();
        expect(values, [for (var i = 49; i <= 61; i++) i.toDouble(), 100.0]);
        expect(values.where((v) => v >= 49 && v <= 61).toList(), whole);
      });
    });
  });

  group('SideTitlesWidget.debugAxisPositionsCount', () {
    testWidgets('stays within 100 after zooming in by 1.1^140', (tester) async {
      final metas = <TitleMeta>[];
      final controller = TransformationController();
      await tester.pumpWidget(
        _host(
          LineChart(
            LineChartData(
              titlesData: _bottomTitlesOnly(metas),
              lineBarsData: [LineChartBarData(spots: _spots)],
            ),
            transformationConfig: FlTransformationConfig(
              scaleAxis: FlScaleAxis.horizontal,
              maxScale: 25,
              transformationController: controller,
            ),
          ),
        ),
      );
      SideTitlesWidget.debugAxisPositionsCount = 0;
      metas.clear();
      controller.value = Matrix4.diagonal3Values(_zoomedIn, _zoomedIn, 1);
      await tester.pump();

      final count = SideTitlesWidget.debugAxisPositionsCount;
      expect(count, greaterThan(0));
      expect(count, lessThanOrEqualTo(100));
      expect(count, greaterThan(metas.length));
    });

    testWidgets('equals the whole axis count without zoom', (tester) async {
      final metas = <TitleMeta>[];
      SideTitlesWidget.debugAxisPositionsCount = 0;
      await tester.pumpWidget(
        _host(
          LineChart(
            LineChartData(
              titlesData: _bottomTitlesOnly(metas),
              lineBarsData: [LineChartBarData(spots: _spots)],
            ),
          ),
        ),
      );

      expect(metas, isNotEmpty);
      final whole =
          _iterate(min: 0, max: 364, interval: metas.first.appliedInterval)
              .length;
      expect(SideTitlesWidget.debugAxisPositionsCount, whole);
    });

    testWidgets('equals the whole axis count when the virtual axis is empty',
        (tester) async {
      final metas = <TitleMeta>[];
      SideTitlesWidget.debugAxisPositionsCount = 0;
      await tester.pumpWidget(
        _host(
          SideTitlesWidget(
            side: AxisSide.bottom,
            axisChartData: LineChartData(
              minX: 0,
              maxX: 10,
              minY: 0,
              maxY: 10,
              titlesData: _bottomTitlesOnly(metas, interval: 1),
            ),
            parentSize: const Size(400, 300),
            chartVirtualRect: const Rect.fromLTWH(0, 0, 0, 300),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      expect(
        SideTitlesWidget.debugAxisPositionsCount,
        _iterate(min: 0, max: 10, interval: 1).length,
      );
    });

    testWidgets('is written as 0 for a BarChart without bar groups',
        (tester) async {
      final metas = <TitleMeta>[];
      SideTitlesWidget.debugAxisPositionsCount = -1;
      await tester.pumpWidget(
        _host(
          BarChart(
            BarChartData(
              titlesData: _bottomTitlesOnly(metas),
              barGroups: const [],
            ),
          ),
        ),
      );

      expect(SideTitlesWidget.debugAxisPositionsCount, 0);
      expect(metas, isEmpty);
    });
  });
}
