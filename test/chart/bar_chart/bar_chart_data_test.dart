import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../data_pool.dart';

void main() {
  group('BarChart data equality check', () {
    test('BarChartGroupData equality test', () {
      expect(barChartGroupData1 == barChartGroupData1Clone, true);
      expect(barChartGroupData1 == barChartGroupData2, false);
      expect(barChartGroupData1 == barChartGroupData3, false);
      expect(barChartGroupData1 == barChartGroupData4, false);
      expect(barChartGroupData1 == barChartGroupData5, false);
      expect(barChartGroupData1 == barChartGroupData6, false);
      expect(barChartGroupData1 == barChartGroupData7, false);
      expect(barChartGroupData1 == barChartGroupData8, false);
      expect(barChartGroupData1 == barChartGroupData9, false);
    });

    test('BarChartRodData equality test', () {
      expect(barChartRodData1 == barChartRodData1Clone, true);
      expect(barChartRodData1 == barChartRodData2, false);
      expect(barChartRodData1 == barChartRodData3, false);
      expect(barChartRodData1 == barChartRodData4, false);
      expect(barChartRodData1 == barChartRodData5, false);
      expect(barChartRodData1 == barChartRodData6, false);
      expect(barChartRodData1 == barChartRodData7, false);
      expect(barChartRodData1 == barChartRodData8, false);
    });

    test('BarChartRodStackItem equality test', () {
      expect(barChartRodStackItem1 == barChartRodStackItem1Clone, true);
      expect(
        barChartRodStackItem1 == barChartRodStackItem1Clone.copyWith(fromY: 2),
        false,
      );
      expect(
        barChartRodStackItem1 == barChartRodStackItem1Clone.copyWith(toY: 2),
        true,
      );
      expect(
        barChartRodStackItem1 == barChartRodStackItem1Clone.copyWith(toY: 3),
        false,
      );
      expect(
        barChartRodStackItem1 ==
            barChartRodStackItem1Clone.copyWith(color: Colors.red),
        false,
      );
      expect(
        barChartRodStackItem1 ==
            barChartRodStackItem1Clone.copyWith(color: Colors.green),
        true,
      );
      expect(barChartRodStackItem1 == barChartRodStackItem2, false);
      expect(barChartRodStackItem1 == barChartRodStackItem3, false);
      expect(barChartRodStackItem2 == barChartRodStackItem4, false);
    });

    test('BackgroundBarChartRodData equality test', () {
      expect(
        backgroundBarChartRodData1 == backgroundBarChartRodData1Clone,
        true,
      );
      expect(backgroundBarChartRodData1 == backgroundBarChartRodData2, false);
      expect(backgroundBarChartRodData2 == backgroundBarChartRodData3, false);

      final changed = BackgroundBarChartRodData(
        toY: 21,
        color: Colors.blue,
        show: false,
      );

      expect(backgroundBarChartRodData1 == changed, false);

      final changed2 = BackgroundBarChartRodData(
        toY: 22,
        color: Colors.blue,
        show: true,
      );

      expect(backgroundBarChartRodData1 == changed2, false);
    });

    test('BarTouchData equality test', () {
      expect(barTouchData1 == barTouchData1Clone, true);
      expect(barTouchData1 == barTouchData2, false);
      expect(barTouchData1 == barTouchData3, false);
      expect(barTouchData1 == barTouchData4, false);
      expect(barTouchData1 == barTouchData5, false);
      expect(barTouchData1 == barTouchData6, false);
      expect(barTouchData1 == barTouchData7, false);
      expect(barTouchData1 == barTouchData8, false);
      expect(barTouchData1 == barTouchData9, false);
      expect(barTouchData1 == barTouchData10, false);
    });

    test('BarTouchTooltipData equality test', () {
      expect(barTouchTooltipData1 == barTouchTooltipData1Clone, true);
      expect(barTouchTooltipData1 == barTouchTooltipData2, false);
      expect(barTouchTooltipData1 == barTouchTooltipData3, false);
      expect(barTouchTooltipData1 == barTouchTooltipData4, false);
      expect(barTouchTooltipData1 == barTouchTooltipData5, false);
      expect(barTouchTooltipData1 == barTouchTooltipData6, false);
      expect(barTouchTooltipData1 == barTouchTooltipData7, false);
      expect(barTouchTooltipData1 == barTouchTooltipData8, false);
      expect(barTouchTooltipData1 == barTouchTooltipData9, false);
      expect(barTouchTooltipData1 == barTouchTooltipData10, false);
      expect(barTouchTooltipData1 == barTouchTooltipData11, false);
    });

    test('BarTooltipItem equality test', () {
      expect(barTooltipItem1 == barTooltipItem1Clone, true);
      expect(barTooltipItem1 == barTooltipItem2, false);
      expect(barTooltipItem1 == barTooltipItem3, false);
      expect(barTooltipItem1 == barTooltipItem4, false);
      expect(barTooltipItem1 == barTooltipItem5, false);
    });

    test('BarTouchedSpot equality test', () {
      expect(barTouchedSpot1 == barTouchedSpot1Clone, true);
      expect(barTouchedSpot1 == barTouchedSpot2, false);
      expect(barTouchedSpot1 == barTouchedSpot3, false);
      expect(barTouchedSpot1 == barTouchedSpot4, false);
      expect(barTouchedSpot1 == barTouchedSpot5, false);
      expect(barTouchedSpot1 == barTouchedSpot6, false);
      expect(barTouchedSpot1 == barTouchedSpot7, false);
    });

    test('BarChartData equality test', () {
      expect(barChartData1 == barChartData1Clone, true);
      expect(barChartData1 == barChartData2, false);
      expect(barChartData1 == barChartData3, false);
      expect(barChartData1 == barChartData4, false);
      expect(barChartData1 == barChartData5, false);
      expect(barChartData1 == barChartData6, false);
      expect(barChartData1 == barChartData7, false);
      expect(barChartData1 == barChartData8, false);
      expect(barChartData1 == barChartData9, false);
      expect(barChartData1 == barChartData10, false);
      expect(barChartData1 == barChartData11, false);
      expect(barChartData1 == barChartData12, false);
      expect(barChartData1 == barChartData13, false);
      expect(barChartData1 == barChartData14, false);
      expect(barChartData1 == barChartData15, false);
    });

    test('BarChartRodIndicator equality test', () {
      const indicator = BarChartRodIndicator(y: 4);
      expect(indicator == const BarChartRodIndicator(y: 4), true);
      expect(indicator == indicator.copyWith(y: 5), false);
      expect(
        indicator == indicator.copyWith(side: BarChartRodIndicatorSide.left),
        false,
      );
      expect(indicator == indicator.copyWith(offset: 2), false);
      expect(
        indicator ==
            indicator.copyWith(
              painter: const BarChartRodPointerPainter(color: Colors.red),
            ),
        false,
      );
      expect(
        const BarChartRodPointerPainter() ==
            const BarChartRodPointerPainter(width: 9),
        false,
      );
      expect(
        const BarChartRodPointerPainter() ==
            const BarChartRodPointerPainter(height: 9),
        false,
      );
    });

    test('BarChartRodData equality with indicators', () {
      final rod = BarChartRodData(toY: 4);
      expect(rod.indicators, isEmpty);
      final withIndicator = rod.copyWith(
        indicators: const [BarChartRodIndicator(y: 6)],
      );
      expect(rod == withIndicator, false);
      expect(
        withIndicator ==
            rod.copyWith(indicators: const [BarChartRodIndicator(y: 6)]),
        true,
      );
    });
  });

  group('BarChartRodIndicator lerp', () {
    test('lerps the values and the painter', () {
      const a = BarChartRodIndicator(
        y: 2,
        painter: BarChartRodPointerPainter(
          color: Color(0xFF000000),
          width: 4,
          height: 12,
        ),
      );
      const b = BarChartRodIndicator(
        y: 6,
        side: BarChartRodIndicatorSide.left,
        offset: 4,
        painter: BarChartRodPointerPainter(
          color: Color(0xFF000000),
          width: 10,
          height: 20,
        ),
      );
      expect(
        BarChartRodIndicator.lerp(a, b, 0.5),
        const BarChartRodIndicator(
          y: 4,
          side: BarChartRodIndicatorSide.left,
          offset: 2,
          painter: BarChartRodPointerPainter(
            color: Color(0xFF000000),
            width: 7,
            height: 16,
          ),
        ),
      );
    });

    test('returns the target painter for another painter type', () {
      const other = _OtherIndicatorPainter();
      expect(const BarChartRodPointerPainter().lerp(other, 0.3), other);
    });

    test('BarChartRodData.lerp lerps the indicators', () {
      final a = BarChartRodData(
        toY: 1,
        indicators: const [BarChartRodIndicator(y: 2)],
      );
      final b = BarChartRodData(
        toY: 1,
        indicators: const [BarChartRodIndicator(y: 4)],
      );
      expect(
        BarChartRodData.lerp(a, b, 0.5).indicators,
        const [BarChartRodIndicator(y: 3)],
      );
    });
  });
}

class _OtherIndicatorPainter extends BarChartRodIndicatorPainter {
  const _OtherIndicatorPainter();

  @override
  void draw(
    Canvas canvas,
    Offset anchor,
    BarChartRodIndicatorSide side,
    BarChartRodData rod,
  ) {}

  @override
  BarChartRodIndicatorPainter lerp(BarChartRodIndicatorPainter b, double t) =>
      b;

  @override
  List<Object?> get props => [];
}
