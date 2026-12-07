import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget chart(RadarChartData data) => MaterialApp(
      home: Scaffold(
        body: Center(
          child: SizedBox(width: 300, height: 300, child: RadarChart(data)),
        ),
      ),
    );

void main() {
  group('RadarChart with no data', () {
    test('RadarChartData accepts an empty dataSets list', () {
      final data = RadarChartData(dataSets: const []);

      expect(data.dataSets, isEmpty);
      expect(data.titleCount, 0);
    });

    test('maxEntry and minEntry are zero when there are no entries', () {
      final data = RadarChartData(
        dataSets: [RadarDataSet(dataEntries: const [])],
      );

      expect(data.maxEntry.value, 0);
      expect(data.minEntry.value, 0);
    });

    testWidgets('renders without throwing when dataSets is empty',
        (tester) async {
      await tester.pumpWidget(chart(RadarChartData(dataSets: const [])));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });

    testWidgets('renders without throwing when a dataSet has no entries',
        (tester) async {
      await tester.pumpWidget(
        chart(RadarChartData(dataSets: [RadarDataSet(dataEntries: const [])])),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    });
  });
}
