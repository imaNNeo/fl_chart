import 'package:fl_chart/src/extensions/border_extension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('Border isVisible()', () {
    test('test 1', () {
      final border = Border(
        left: BorderSide(
          color: Colors.red.withValues(alpha: 0.00001),
          width: 10,
        ),
      );
      expect(border.isVisible(), true);
    });

    test('test 2', () {
      final border = Border.all(width: 0);
      expect(border.isVisible(), false);
    });

    test('test 3', () {
      final border = Border.all(
        color: Colors.red.withValues(alpha: 0),
        width: 10,
      );
      expect(border.isVisible(), false);
    });

    test('BorderDirectional visible', () {
      const border = BorderDirectional(
        start: BorderSide(color: Colors.red, width: 4),
      );
      expect(border.isVisible(), true);
    });

    test('BorderDirectional zero width', () {
      const border = BorderDirectional(
        start: BorderSide(width: 0),
        end: BorderSide(width: 0),
        top: BorderSide(width: 0),
        bottom: BorderSide(width: 0),
      );
      expect(border.isVisible(), false);
    });

    test('BorderDirectional transparent', () {
      final border = BorderDirectional(
        start: BorderSide(color: Colors.red.withValues(alpha: 0), width: 4),
        end: BorderSide(color: Colors.red.withValues(alpha: 0), width: 4),
      );
      expect(border.isVisible(), false);
    });
  });
}
