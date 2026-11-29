import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

FlTitlesData _titles(List<String> out, Set<String> sides) {
  AxisTitles axis(String side) => sides.contains(side)
      ? AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            maxIncluded: false,
            getTitlesWidget: (value, meta) {
              out.add('$side:$value');
              return const SizedBox();
            },
          ),
        )
      : const AxisTitles();
  return FlTitlesData(
    leftTitles: axis('left'),
    topTitles: axis('top'),
    rightTitles: axis('right'),
    bottomTitles: axis('bottom'),
  );
}

Future<void> _pump(WidgetTester tester, Widget chart) => tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Center(
          child: SizedBox(width: 400, height: 300, child: chart),
        ),
      ),
    );

void main() {
  group('SideTitlesWidget with minIncluded and without maxIncluded', () {
    testWidgets('a single spot shows its value on both axes', (tester) async {
      final out = <String>[];
      await _pump(
        tester,
        LineChart(
          LineChartData(
            titlesData: _titles(out, {'bottom', 'left'}),
            lineBarsData: [
              LineChartBarData(spots: const [FlSpot(3, 4)]),
            ],
          ),
        ),
      );
      expect(out, ['bottom:3.0', 'left:4.0']);
    });

    testWidgets('minX == maxX set by the user shows minX', (tester) async {
      final out = <String>[];
      await _pump(
        tester,
        LineChart(
          LineChartData(
            minX: 2,
            maxX: 2,
            titlesData: _titles(out, {'bottom'}),
            lineBarsData: [
              LineChartBarData(spots: const [FlSpot(1, 1), FlSpot(5, 6)]),
            ],
          ),
        ),
      );
      expect(out, ['bottom:2.0']);
    });

    group('charts without data show no titles', () {
      testWidgets('LineChart with empty spots', (tester) async {
        final out = <String>[];
        await _pump(
          tester,
          LineChart(
            LineChartData(
              titlesData: _titles(out, {'bottom', 'left'}),
              lineBarsData: [LineChartBarData()],
            ),
          ),
        );
        expect(out, isEmpty);
      });

      testWidgets('LineChart with only null spots', (tester) async {
        final out = <String>[];
        await _pump(
          tester,
          LineChart(
            LineChartData(
              titlesData: _titles(out, {'bottom', 'left'}),
              lineBarsData: [
                LineChartBarData(spots: const [FlSpot.nullSpot]),
              ],
            ),
          ),
        );
        expect(out, isEmpty);
      });

      testWidgets('BarChart without bar groups', (tester) async {
        final out = <String>[];
        await _pump(
          tester,
          BarChart(
            BarChartData(
              titlesData: _titles(out, {'bottom', 'left'}),
              barGroups: const [],
            ),
          ),
        );
        expect(out, isEmpty);
      });

      testWidgets('ScatterChart without spots', (tester) async {
        final out = <String>[];
        await _pump(
          tester,
          ScatterChart(
            ScatterChartData(
              titlesData: _titles(out, {'bottom', 'left'}),
              scatterSpots: const [],
            ),
          ),
        );
        expect(out, isEmpty);
      });

      testWidgets('CandlestickChart without spots', (tester) async {
        final out = <String>[];
        await _pump(
          tester,
          CandlestickChart(
            CandlestickChartData(
              titlesData: _titles(out, {'bottom', 'left'}),
              candlestickSpots: const [],
            ),
          ),
        );
        expect(out, isEmpty);
      });
    });
  });
}
