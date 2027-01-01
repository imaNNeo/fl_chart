import 'package:fl_chart/fl_chart.dart';
import 'package:fl_chart/src/extensions/fl_border_data_extension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('test allSidesPadding', () {
    expect(
      FlBorderData(
        show: false,
        border: Border.all(
          color: Colors.red,
          width: 10,
        ),
      ).allSidesPadding,
      EdgeInsets.zero,
    );

    expect(
      FlBorderData(
        show: true,
        border: Border(
          left: const BorderSide(
            color: Colors.transparent,
          ),
          top: BorderSide(
            width: 10,
            color: Colors.red.withValues(alpha: 0.5),
          ),
          bottom: const BorderSide(
            width: 4,
            color: Colors.red,
          ),
        ),
      ).allSidesPadding,
      const EdgeInsets.fromLTRB(1, 10, 0, 4),
    );

    final directional = FlBorderData(
      show: true,
      border: const BorderDirectional(
        start: BorderSide(width: 8, color: Colors.red),
        end: BorderSide(width: 2, color: Colors.blue),
        top: BorderSide(width: 4, color: Colors.green),
        bottom: BorderSide(width: 6, color: Colors.yellow),
      ),
    );

    expect(
      directional.allSidesPaddingFor(TextDirection.ltr),
      const EdgeInsets.fromLTRB(8, 4, 2, 6),
    );
    expect(
      directional.allSidesPaddingFor(TextDirection.rtl),
      const EdgeInsets.fromLTRB(2, 4, 8, 6),
    );
    expect(
      directional.copyWith(show: false).allSidesPaddingFor(TextDirection.rtl),
      EdgeInsets.zero,
    );
  });
}
