import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'disposes the TextPainters it creates while painting',
    (tester) async {
      final created = <Object>{};
      final disposed = <Object>{};

      void listener(ObjectEvent event) {
        if (event.object is! TextPainter) {
          return;
        }
        if (event is ObjectCreated) {
          created.add(event.object);
        } else if (event is ObjectDisposed) {
          disposed.add(event.object);
        }
      }

      FlutterMemoryAllocations.instance.addListener(listener);
      addTearDown(
        () => FlutterMemoryAllocations.instance.removeListener(listener),
      );

      await tester.pumpWidget(const _PieChartHost());
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      // Unmounting the chart disposes the painters it created.
      await tester.pumpWidget(const SizedBox());

      expect(created, isNotEmpty);
      expect(disposed, containsAll(created));
    },
  );
}

class _PieChartHost extends StatelessWidget {
  const _PieChartHost();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 300,
        height: 300,
        child: PieChart(
          PieChartData(
            sections: [
              PieChartSectionData(value: 1, title: 'a'),
              PieChartSectionData(value: 2, title: 'b'),
            ],
          ),
        ),
      ),
    );
  }
}
