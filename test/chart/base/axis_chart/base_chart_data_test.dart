import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../data_pool.dart';

void main() {
  group('BaseChartData data equality check', () {
    test('FlBorderData equality test', () {
      expect(borderData1 == borderData1Clone, true);

      expect(
        borderData1 ==
            FlBorderData(
              show: false,
              border: Border.all(color: Colors.green),
            ),
        false,
      );

      expect(
        borderData1 ==
            FlBorderData(
              show: true,
            ),
        false,
      );

      final directional = FlBorderData(
        show: true,
        border: const BorderDirectional(
          start: BorderSide(color: Colors.red, width: 2),
        ),
      );
      expect(
        directional ==
            FlBorderData(
              show: true,
              border: const BorderDirectional(
                start: BorderSide(color: Colors.red, width: 2),
              ),
            ),
        true,
      );
      expect(
        directional.copyWith(
          border: const BorderDirectional(
            end: BorderSide(color: Colors.blue, width: 4),
          ),
        ),
        FlBorderData(
          show: true,
          border: const BorderDirectional(
            end: BorderSide(color: Colors.blue, width: 4),
          ),
        ),
      );
      final lerped = FlBorderData.lerp(
        FlBorderData(
          border: const BorderDirectional(
            start: BorderSide(color: Color(0xFFFF0000), width: 2),
          ),
        ),
        FlBorderData(
          border: const BorderDirectional(
            start: BorderSide(color: Color(0xFFFF0000), width: 6),
          ),
        ),
        0.5,
      );
      expect(
        lerped.border,
        const BorderDirectional(
          start: BorderSide(color: Color(0xFFFF0000), width: 4),
        ),
      );
    });
  });
}
