import 'package:fl_chart/fl_chart.dart';
import 'package:fl_chart/src/chart/bar_chart/bar_chart_painter.dart';
import 'package:fl_chart/src/chart/base/base_chart/base_chart_painter.dart';
import 'package:fl_chart/src/chart/candlestick_chart/candlestick_chart_painter.dart';
import 'package:fl_chart/src/chart/line_chart/line_chart_painter.dart';
import 'package:fl_chart/src/chart/scatter_chart/scatter_chart_painter.dart';
import 'package:fl_chart/src/extensions/bar_chart_data_extension.dart';
import 'package:fl_chart/src/utils/canvas_wrapper.dart';
import 'package:fl_chart/src/utils/utils.dart';
import 'package:flutter/material.dart' as material;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

class _CapturedTooltip {
  Paint? bgPaint;
  TextPainter? textPainter;
}

class _CapturingCanvasWrapper extends CanvasWrapper {
  _CapturingCanvasWrapper(super.canvas, super.size);

  final captured = _CapturedTooltip();
  int _rrectCount = 0;

  @override
  void drawRotated({
    required Size size,
    Offset rotationOffset = Offset.zero,
    Offset drawOffset = Offset.zero,
    required double angle,
    required DrawCallback drawCallback,
  }) {
    drawCallback();
  }

  @override
  void drawRRect(RRect rrect, Paint paint) {
    if (_rrectCount == 0) {
      captured.bgPaint = Paint()
        ..color = paint.color
        ..style = paint.style;
    }
    _rrectCount++;
  }

  @override
  void drawText(TextPainter tp, Offset offset, [double? rotateAngle]) {
    captured.textPainter = tp;
  }
}

class _NoOpCanvas implements Canvas {
  @override
  dynamic noSuchMethod(Invocation invocation) => null;
}

Future<_CapturedTooltip> _captureInTheme(
  WidgetTester tester, {
  required material.ThemeData theme,
  material.TooltipThemeData? tooltipTheme,
  required void Function(BuildContext context, CanvasWrapper wrapper) draw,
}) async {
  late _CapturedTooltip result;

  Widget child = Builder(
    builder: (context) {
      final wrapper = _CapturingCanvasWrapper(
        _NoOpCanvas(),
        const Size(200, 200),
      );
      draw(context, wrapper);
      result = wrapper.captured;
      return const SizedBox.shrink();
    },
  );

  if (tooltipTheme != null) {
    child = material.TooltipTheme(data: tooltipTheme, child: child);
  }

  await tester.pumpWidget(
    material.MaterialApp(
      theme: theme,
      home: child,
    ),
  );

  return result;
}

Future<Color> _resolveColorInTheme(
  WidgetTester tester, {
  required material.ThemeData theme,
  material.TooltipThemeData? tooltipTheme,
}) async {
  late Color resolved;
  Widget child = Builder(
    builder: (context) {
      resolved = Utils().getThemeAwareTooltipColor(context);
      return const SizedBox.shrink();
    },
  );
  if (tooltipTheme != null) {
    child = material.TooltipTheme(data: tooltipTheme, child: child);
  }
  await tester.pumpWidget(
    material.MaterialApp(theme: theme, home: child),
  );
  return resolved;
}

Future<TextStyle> _resolveTextStyleInTheme(
  WidgetTester tester, {
  required material.ThemeData theme,
  material.TooltipThemeData? tooltipTheme,
  TextStyle? providedStyle,
  bool preferThemeColor = false,
}) async {
  late TextStyle resolved;
  Widget child = Builder(
    builder: (context) {
      resolved = Utils().getThemeAwareTooltipTextStyle(
        context,
        providedStyle,
        preferThemeColor: preferThemeColor,
      );
      return const SizedBox.shrink();
    },
  );
  if (tooltipTheme != null) {
    child = material.TooltipTheme(data: tooltipTheme, child: child);
  }
  await tester.pumpWidget(
    material.MaterialApp(theme: theme, home: child),
  );
  return resolved;
}

void main() {
  group('Utils tooltip theme helpers', () {
    testWidgets('uses TooltipThemeData BoxDecoration color when provided',
        (tester) async {
      const customBg = Color(0xFF123456);
      final color = await _resolveColorInTheme(
        tester,
        theme: material.ThemeData(
          tooltipTheme: const material.TooltipThemeData(
            decoration: BoxDecoration(color: customBg),
          ),
        ),
      );
      expect(color, isSameColorAs(customBg));
    });

    testWidgets('nested TooltipTheme overrides ThemeData.tooltipTheme',
        (tester) async {
      const nestedBg = Color(0xFF654321);
      final color = await _resolveColorInTheme(
        tester,
        theme: material.ThemeData(
          tooltipTheme: const material.TooltipThemeData(
            decoration: BoxDecoration(color: Color(0xFF111111)),
          ),
        ),
        tooltipTheme: const material.TooltipThemeData(
          decoration: BoxDecoration(color: nestedBg),
        ),
      );
      expect(color, isSameColorAs(nestedBg));
    });

    testWidgets('falls back to colorScheme.inverseSurface in light theme',
        (tester) async {
      final theme = material.ThemeData.light();
      final color = await _resolveColorInTheme(tester, theme: theme);
      expect(color, isSameColorAs(theme.colorScheme.inverseSurface));
    });

    testWidgets('falls back to colorScheme.inverseSurface in dark theme',
        (tester) async {
      final theme = material.ThemeData.dark();
      final color = await _resolveColorInTheme(tester, theme: theme);
      expect(color, isSameColorAs(theme.colorScheme.inverseSurface));
    });

    testWidgets('falls back to inverseSurface for non-BoxDecoration',
        (tester) async {
      final theme = material.ThemeData(
        tooltipTheme: const material.TooltipThemeData(
          decoration: ShapeDecoration(
            color: Color(0xFFABCDEF),
            shape: RoundedRectangleBorder(),
          ),
        ),
      );
      final color = await _resolveColorInTheme(tester, theme: theme);
      expect(color, isSameColorAs(theme.colorScheme.inverseSurface));
    });

    testWidgets('merges providedStyle onto TooltipThemeData.textStyle',
        (tester) async {
      const themeTextColor = Color(0xFF00AAFF);
      final style = await _resolveTextStyleInTheme(
        tester,
        theme: material.ThemeData(
          tooltipTheme: const material.TooltipThemeData(
            textStyle: TextStyle(color: themeTextColor, fontSize: 18),
          ),
        ),
        providedStyle: const TextStyle(fontWeight: FontWeight.bold),
      );
      expect(style.color, isSameColorAs(themeTextColor));
      expect(style.fontSize, 18);
      expect(style.fontWeight, FontWeight.bold);
    });

    testWidgets('preserves explicit color when preferThemeColor is false',
        (tester) async {
      const explicitColor = Color(0xFFFF0000);
      final style = await _resolveTextStyleInTheme(
        tester,
        theme: material.ThemeData(
          tooltipTheme: const material.TooltipThemeData(
            textStyle: TextStyle(color: Color(0xFF00FF00)),
          ),
        ),
        providedStyle: const TextStyle(color: explicitColor),
      );
      expect(style.color, isSameColorAs(explicitColor));
    });

    testWidgets('overrides color when preferThemeColor is true',
        (tester) async {
      const themeTextColor = Color(0xFF00FF00);
      final style = await _resolveTextStyleInTheme(
        tester,
        theme: material.ThemeData(
          tooltipTheme: const material.TooltipThemeData(
            textStyle: TextStyle(color: themeTextColor),
          ),
        ),
        providedStyle: const TextStyle(color: Color(0xFFFF0000)),
        preferThemeColor: true,
      );
      expect(style.color, isSameColorAs(themeTextColor));
    });

    testWidgets(
        'falls back to colorScheme.onInverseSurface when preferThemeColor is true',
        (tester) async {
      final theme = material.ThemeData.dark();
      final style = await _resolveTextStyleInTheme(
        tester,
        theme: theme,
        providedStyle: const TextStyle(color: Color(0xFFFFFFFF)),
        preferThemeColor: true,
      );
      expect(style.color, isSameColorAs(theme.colorScheme.onInverseSurface));
    });
  });

  group('Chart painters default tooltip theme integration', () {
    testWidgets('BarChart uses TooltipThemeData colors by default',
        (tester) async {
      const bg = Color(0xFF102030);
      const fg = Color(0xFFE0F0FF);
      final group = BarChartGroupData(
        x: 0,
        barRods: [BarChartRodData(toY: 5, color: const Color(0xFF123456))],
      );
      final data = BarChartData(barGroups: [group], minY: 0, maxY: 10);
      final painter = BarChartPainter();
      final holder = PaintHolder(data, data, TextScaler.noScaling);
      final positions = painter.calculateGroupAndBarsPosition(
        const Size(200, 200),
        data.calculateGroupsX(200),
        data.barGroups,
      );

      final captured = await _captureInTheme(
        tester,
        theme: material.ThemeData(
          tooltipTheme: const material.TooltipThemeData(
            decoration: BoxDecoration(color: bg),
            textStyle: TextStyle(color: fg),
          ),
        ),
        draw: (context, wrapper) => painter.drawTouchTooltip(
          context,
          wrapper,
          positions,
          data.barTouchData.touchTooltipData,
          group,
          0,
          group.barRods[0],
          0,
          holder,
        ),
      );

      expect(captured.bgPaint?.color, isSameColorAs(bg));
      expect(captured.textPainter?.text?.style?.color, isSameColorAs(fg));
    });

    for (final (name, theme) in [
      ('light', material.ThemeData.light()),
      ('dark', material.ThemeData.dark()),
    ]) {
      testWidgets('BarChart adapts to $name theme defaults', (tester) async {
        final group = BarChartGroupData(
          x: 0,
          barRods: [BarChartRodData(toY: 5, color: const Color(0xFFFFFFFF))],
        );
        final data = BarChartData(barGroups: [group], minY: 0, maxY: 10);
        final painter = BarChartPainter();
        final holder = PaintHolder(data, data, TextScaler.noScaling);
        final positions = painter.calculateGroupAndBarsPosition(
          const Size(200, 200),
          data.calculateGroupsX(200),
          data.barGroups,
        );

        final captured = await _captureInTheme(
          tester,
          theme: theme,
          draw: (context, wrapper) => painter.drawTouchTooltip(
            context,
            wrapper,
            positions,
            data.barTouchData.touchTooltipData,
            group,
            0,
            group.barRods[0],
            0,
            holder,
          ),
        );
        expect(
          captured.bgPaint?.color,
          isSameColorAs(theme.colorScheme.inverseSurface),
        );
        expect(
          captured.textPainter?.text?.style?.color,
          isSameColorAs(theme.colorScheme.onInverseSurface),
        );
      });
    }

    testWidgets('BarChart respects explicit getTooltipColor override',
        (tester) async {
      const explicitBg = Color(0xFFAA00BB);
      final group = BarChartGroupData(
        x: 0,
        barRods: [BarChartRodData(toY: 5, color: const Color(0xFF00CCDD))],
      );
      final data = BarChartData(
        barGroups: [group],
        minY: 0,
        maxY: 10,
        barTouchData: BarTouchData(
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (_) => explicitBg,
          ),
        ),
      );
      final painter = BarChartPainter();
      final holder = PaintHolder(data, data, TextScaler.noScaling);
      final positions = painter.calculateGroupAndBarsPosition(
        const Size(200, 200),
        data.calculateGroupsX(200),
        data.barGroups,
      );

      final captured = await _captureInTheme(
        tester,
        theme: material.ThemeData(
          tooltipTheme: const material.TooltipThemeData(
            decoration: BoxDecoration(color: Color(0xFF111111)),
            textStyle: TextStyle(color: Color(0xFF222222)),
          ),
        ),
        draw: (context, wrapper) => painter.drawTouchTooltip(
          context,
          wrapper,
          positions,
          data.barTouchData.touchTooltipData,
          group,
          0,
          group.barRods[0],
          0,
          holder,
        ),
      );

      expect(captured.bgPaint?.color, isSameColorAs(explicitBg));
      expect(
        captured.textPainter?.text?.style?.color,
        isSameColorAs(const Color(0xFF00CCDD)),
      );
    });

    testWidgets('LineChart uses TooltipThemeData bg and keeps series color',
        (tester) async {
      const bg = Color(0xFF223344);
      const seriesColor = Color(0xFFFF5500);
      final barData = LineChartBarData(
        spots: const [FlSpot(1, 2)],
        color: seriesColor,
      );
      final data = LineChartData(
        lineBarsData: [barData],
        minX: 0,
        maxX: 2,
        minY: 0,
        maxY: 4,
      );
      final painter = LineChartPainter();
      final holder = PaintHolder(data, data, TextScaler.noScaling);

      final captured = await _captureInTheme(
        tester,
        theme: material.ThemeData(
          tooltipTheme: const material.TooltipThemeData(
            decoration: BoxDecoration(color: bg),
            textStyle: TextStyle(color: Color(0xFF00FF00)),
          ),
        ),
        draw: (context, wrapper) => painter.drawTouchTooltip(
          context,
          wrapper,
          data.lineTouchData.touchTooltipData,
          barData.spots.first,
          ShowingTooltipIndicators([
            LineBarSpot(barData, 0, barData.spots.first),
          ]),
          holder,
        ),
      );

      expect(captured.bgPaint?.color, isSameColorAs(bg));
      expect(
        captured.textPainter?.text?.style?.color,
        isSameColorAs(seriesColor),
      );
    });

    testWidgets('ScatterChart uses TooltipThemeData colors by default',
        (tester) async {
      const bg = Color(0xFF332211);
      const fg = Color(0xFFFFEEDD);
      final spot = ScatterSpot(1, 2);
      final data = ScatterChartData(
        scatterSpots: [spot],
        minX: 0,
        maxX: 2,
        minY: 0,
        maxY: 4,
      );
      final painter = ScatterChartPainter();
      final holder = PaintHolder(data, data, TextScaler.noScaling);

      final captured = await _captureInTheme(
        tester,
        theme: material.ThemeData(
          tooltipTheme: const material.TooltipThemeData(
            decoration: BoxDecoration(color: bg),
            textStyle: TextStyle(color: fg),
          ),
        ),
        draw: (context, wrapper) => painter.drawTouchTooltip(
          context,
          wrapper,
          data.scatterTouchData.touchTooltipData,
          spot,
          holder,
        ),
      );

      expect(captured.bgPaint?.color, isSameColorAs(bg));
      expect(captured.textPainter?.text?.style?.color, isSameColorAs(fg));
    });

    testWidgets('CandlestickChart uses TooltipThemeData bg by default',
        (tester) async {
      const bg = Color(0xFF441133);
      final spot = CandlestickSpot(x: 1, open: 10, high: 20, low: 5, close: 15);
      final data = CandlestickChartData(
        candlestickSpots: [spot],
        minX: 0,
        maxX: 2,
        minY: 0,
        maxY: 25,
      );
      final painter = CandlestickChartPainter();
      final holder = PaintHolder(data, data, TextScaler.noScaling);

      final captured = await _captureInTheme(
        tester,
        theme: material.ThemeData(
          tooltipTheme: const material.TooltipThemeData(
            decoration: BoxDecoration(color: bg),
          ),
        ),
        draw: (context, wrapper) => painter.drawTouchTooltip(
          context,
          wrapper,
          data.candlestickTouchData.touchTooltipData,
          spot,
          0,
          holder,
        ),
      );

      expect(captured.bgPaint?.color, isSameColorAs(bg));
    });
  });
}
