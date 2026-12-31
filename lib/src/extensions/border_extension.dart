import 'package:flutter/widgets.dart';

extension BorderExtension on BoxBorder {
  bool isVisible() {
    final sides = switch (this) {
      final Border b => (b.left, b.top, b.right, b.bottom),
      final BorderDirectional b => (b.start, b.top, b.end, b.bottom),
      _ => null,
    };
    if (sides == null) {
      return true;
    }
    final (a, b, c, d) = sides;
    bool isSideHidden(BorderSide side) =>
        side.width == 0 || side.color.a == 0.0;

    return !(isSideHidden(a) &&
        isSideHidden(b) &&
        isSideHidden(c) &&
        isSideHidden(d));
  }
}
