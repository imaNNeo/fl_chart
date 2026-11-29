import 'package:fl_chart/fl_chart.dart';
import 'package:fl_chart/src/chart/base/axis_chart/axis_chart_helper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const tolerance = 0.0001;
  group('iterateThroughAxis()', () {
    test('test 1', () {
      final results = <double>[];
      AxisChartHelper()
          .iterateThroughAxis(min: 0, max: 0.1, interval: 0.001, baseLine: 0)
          .forEach(results.add);
      expect(results.length, 101);
    });

    test('test 2', () {
      final results = <double>[];
      AxisChartHelper()
          .iterateThroughAxis(
            min: 0,
            minIncluded: false,
            max: 0.1,
            maxIncluded: false,
            interval: 0.001,
            baseLine: 0,
          )
          .forEach(results.add);
      expect(results.length, 99);
      expect(results[0], closeTo(0.001, tolerance));
      expect(results[98], closeTo(0.099, tolerance));
    });

    test('test 3', () {
      final results = <double>[];
      AxisChartHelper()
          .iterateThroughAxis(min: 0, max: 1000, interval: 200, baseLine: 0)
          .forEach(results.add);
      expect(results.length, 6);
      expect(results[0], 0);
      expect(results[1], 200);
      expect(results[2], 400);
      expect(results[3], 600);
      expect(results[4], 800);
      expect(results[5], 1000);
    });

    test('test 4', () {
      final results = <double>[];
      AxisChartHelper()
          .iterateThroughAxis(min: 0, max: 10, interval: 3, baseLine: 0)
          .forEach(results.add);
      expect(results.length, 5);
      expect(results[0], 0);
      expect(results[1], 3);
      expect(results[2], 6);
      expect(results[3], 9);
      expect(results[4], 10);
    });

    test('test 5', () {
      final results = <double>[];
      AxisChartHelper()
          .iterateThroughAxis(
            min: 0,
            minIncluded: false,
            max: 10,
            maxIncluded: false,
            interval: 3,
            baseLine: 0,
          )
          .forEach(results.add);
      expect(results.length, 3);
      expect(results[0], 3);
      expect(results[1], 6);
      expect(results[2], 9);
    });

    test('test 6', () {
      final results = <double>[];
      AxisChartHelper()
          .iterateThroughAxis(min: 35, max: 130, interval: 50, baseLine: 0)
          .forEach(results.add);
      expect(results.length, 4);
      expect(results[0], 35);
      expect(results[1], 50);
      expect(results[2], 100);
      expect(results[3], 130);
    });

    test('test 7', () {
      final results = <double>[];
      AxisChartHelper()
          .iterateThroughAxis(min: 5, max: 35, interval: 10, baseLine: 5)
          .forEach(results.add);
      expect(results.length, 4);
      expect(results[0], 5);
      expect(results[1], 15);
      expect(results[2], 25);
      expect(results[3], 35);
    });

    test('large values do not drift away from the interval grid (#1473)', () {
      const min = 1698797425.0;
      const max = 1698797426.0;
      const interval = 0.1;
      final results = <double>[];
      AxisChartHelper()
          .iterateThroughAxis(
            min: min,
            max: max,
            interval: interval,
            baseLine: 0,
          )
          .forEach(results.add);

      expect(results.last, max);
      // No artifact label may sit right next to max (e.g. 1698797425.999999);
      // every neighboring pair must be roughly one interval apart.
      for (var i = 1; i < results.length; i++) {
        expect(
          results[i] - results[i - 1],
          greaterThan(interval / 2),
          reason: 'values ${results[i - 1]} and ${results[i]} are '
              'closer than half an interval',
        );
      }
    });

    List<double> iterate(
      double min,
      double max, {
      required bool minIncluded,
      required bool maxIncluded,
      double interval = 1,
    }) =>
        AxisChartHelper()
            .iterateThroughAxis(
              min: min,
              max: max,
              minIncluded: minIncluded,
              maxIncluded: maxIncluded,
              interval: interval,
              baseLine: 0,
            )
            .take(20)
            .toList();

    group('min == max', () {
      test('minIncluded and maxIncluded yield the value once', () {
        for (final v in [5.0, 5.3]) {
          expect(iterate(v, v, minIncluded: true, maxIncluded: true), [v]);
        }
      });

      test('minIncluded without maxIncluded yields the value', () {
        for (final v in [5.0, 5.3]) {
          expect(iterate(v, v, minIncluded: true, maxIncluded: false), [v]);
        }
      });

      test('maxIncluded without minIncluded yields the value', () {
        for (final v in [5.0, 5.3]) {
          expect(iterate(v, v, minIncluded: false, maxIncluded: true), [v]);
        }
      });

      test('neither minIncluded nor maxIncluded yields nothing', () {
        for (final v in [5.0, 5.3]) {
          expect(
            iterate(v, v, minIncluded: false, maxIncluded: false),
            isEmpty,
          );
        }
      });
    });

    for (final (min, max) in [(5.0, 5.000001), (5.3, 5.300001)]) {
      group('$min..$max, min overlaps the first tick within epsilon', () {
        test('minIncluded and maxIncluded yield max', () {
          expect(
            iterate(min, max, minIncluded: true, maxIncluded: true),
            [max],
          );
        });

        test('minIncluded without maxIncluded yields min', () {
          expect(
            iterate(min, max, minIncluded: true, maxIncluded: false),
            [min],
          );
        });

        test('maxIncluded without minIncluded yields max', () {
          expect(
            iterate(min, max, minIncluded: false, maxIncluded: true),
            [max],
          );
        });

        test('neither minIncluded nor maxIncluded yields nothing', () {
          expect(
            iterate(min, max, minIncluded: false, maxIncluded: false),
            isEmpty,
          );
        });
      });
    }

    group('4.9999995..5.0000005, min does not overlap the first tick', () {
      const min = 4.9999995;
      const max = 5.0000005;

      test('minIncluded and maxIncluded yield min and max', () {
        expect(
          iterate(min, max, minIncluded: true, maxIncluded: true),
          [min, max],
        );
      });

      test('minIncluded without maxIncluded yields min once', () {
        expect(
          iterate(min, max, minIncluded: true, maxIncluded: false),
          [min],
        );
      });

      test('maxIncluded without minIncluded yields max', () {
        expect(
          iterate(min, max, minIncluded: false, maxIncluded: true),
          [max],
        );
      });

      test('neither minIncluded nor maxIncluded yields nothing', () {
        expect(
          iterate(min, max, minIncluded: false, maxIncluded: false),
          isEmpty,
        );
      });
    });

    group('infinite interval', () {
      Matcher equalsOrBothNaN(List<double> expected) =>
          pairwiseCompare<double, double>(
            expected,
            (e, a) => e == a || (e.isNaN && a.isNaN),
            'equal or both NaN',
          );

      List<double> iterateInfinite({
        required bool minIncluded,
        required bool maxIncluded,
      }) =>
          iterate(
            0,
            364,
            minIncluded: minIncluded,
            maxIncluded: maxIncluded,
            interval: double.infinity,
          );

      test('minIncluded and maxIncluded', () {
        expect(
          iterateInfinite(minIncluded: true, maxIncluded: true),
          equalsOrBothNaN([double.nan, 364]),
        );
      });

      test('minIncluded without maxIncluded', () {
        expect(
          iterateInfinite(minIncluded: true, maxIncluded: false),
          equalsOrBothNaN([double.nan]),
        );
      });

      test('maxIncluded without minIncluded', () {
        expect(
          iterateInfinite(minIncluded: false, maxIncluded: true),
          equalsOrBothNaN([364]),
        );
      });

      test('neither minIncluded nor maxIncluded', () {
        expect(
          iterateInfinite(minIncluded: false, maxIncluded: false),
          equalsOrBothNaN([]),
        );
      });
    });
  });

  group('calcFitInsideOffset', () {
    group('not overflowed', () {
      test('vertical axis', () {
        const result = Offset.zero;

        final offset = AxisChartHelper().calcFitInsideOffset(
          axisSide: AxisSide.left,
          childSize: 10,
          parentAxisSize: 100,
          axisPosition: 20,
          distanceFromEdge: 0,
        );

        expect(offset, result);
      });

      test('horizontal axis', () {
        const result = Offset.zero;

        final offset = AxisChartHelper().calcFitInsideOffset(
          axisSide: AxisSide.bottom,
          childSize: 10,
          parentAxisSize: 100,
          axisPosition: 20,
          distanceFromEdge: 0,
        );

        expect(offset, result);
      });
    });

    group('overflowed', () {
      test('vertical axis at start', () {
        const result = Offset(0, 5);

        final offset = AxisChartHelper().calcFitInsideOffset(
          axisSide: AxisSide.left,
          childSize: 10,
          parentAxisSize: 100,
          axisPosition: 0,
          distanceFromEdge: 0,
        );

        expect(offset, result);
      });
      test('vertical axis at end', () {
        const result = Offset(0, -5);

        final offset = AxisChartHelper().calcFitInsideOffset(
          axisSide: AxisSide.left,
          childSize: 10,
          parentAxisSize: 100,
          axisPosition: 100,
          distanceFromEdge: 0,
        );

        expect(offset, result);
      });

      test('horizontal axis at start', () {
        const result = Offset(5, 0);

        final offset = AxisChartHelper().calcFitInsideOffset(
          axisSide: AxisSide.bottom,
          childSize: 10,
          parentAxisSize: 100,
          axisPosition: 0,
          distanceFromEdge: 0,
        );

        expect(offset, result);
      });
      test('horizontal axis at end', () {
        const result = Offset(-5, 0);

        final offset = AxisChartHelper().calcFitInsideOffset(
          axisSide: AxisSide.bottom,
          childSize: 10,
          parentAxisSize: 100,
          axisPosition: 100,
          distanceFromEdge: 0,
        );

        expect(offset, result);
      });
    });
  });
}
