import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/widgets.dart';

extension FlBorderDataExtension on FlBorderData {
  EdgeInsets get allSidesPadding =>
      show ? border.dimensions.resolve(TextDirection.ltr) : EdgeInsets.zero;

  EdgeInsets allSidesPaddingFor(TextDirection textDirection) =>
      show ? border.dimensions.resolve(textDirection) : EdgeInsets.zero;
}
