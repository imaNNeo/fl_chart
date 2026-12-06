import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:fl_chart/src/chart/base/axis_chart/side_titles/side_titles_widget.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

// (side, axisValue, formattedValue, axisPosition, appliedInterval, min, max)
// as received by getTitlesWidget.
typedef _Title = (String, double, String, double, double, double, double);

final List<FlSpot> _spots = [
  for (var i = 0; i < 365; i++)
    FlSpot(i.toDouble(), 100 + 10 * math.sin(i / 10)),
];

FlTitlesData _titles(
  List<_Title> out,
  Map<String, double?> sides, {
  bool minIncluded = true,
  bool maxIncluded = true,
}) {
  AxisTitles axis(String side) => sides.containsKey(side)
      ? AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: sides[side],
            minIncluded: minIncluded,
            maxIncluded: maxIncluded,
            getTitlesWidget: (value, meta) {
              out.add(
                (
                  side,
                  value,
                  meta.formattedValue,
                  meta.axisPosition,
                  meta.appliedInterval,
                  meta.min,
                  meta.max,
                ),
              );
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

FlTransformationConfig _config(
  FlScaleAxis scaleAxis,
  TransformationController controller,
) =>
    FlTransformationConfig(
      scaleAxis: scaleAxis,
      maxScale: 25,
      transformationController: controller,
    );

Matrix4 _zoom(double scale, [double dx = 0, double dy = 0]) =>
    Matrix4.identity()
      ..scaleByDouble(scale, scale, 1, 1)
      ..translateByDouble(dx, dy, 0, 1);

Future<List<_Title>> _capture(
  WidgetTester tester,
  List<_Title> out,
  Widget chart, {
  TransformationController? controller,
  Matrix4? transform,
}) async {
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: SizedBox(width: 400, height: 300, child: chart),
      ),
    ),
  );
  if (controller != null && transform != null) {
    out.clear();
    controller.value = transform;
    await tester.pump();
  }
  return List.of(out);
}

const _combos = [(true, true), (true, false), (false, true), (false, false)];

BarChartData _barData(FlTitlesData titlesData) => BarChartData(
      titlesData: titlesData,
      barGroups: [
        for (var i = 0; i < 6; i++)
          BarChartGroupData(
            x: i,
            barRods: [BarChartRodData(toY: 3.0 + i * 2.5)],
          ),
      ],
    );

const _left5 = <_Title>[
  (
    'left',
    90.00009793449297,
    '90',
    276.0,
    5.0,
    90.00009793449297,
    109.9999374285702
  ),
  (
    'left',
    95.0,
    '95',
    207.0007977569717,
    5.0,
    90.00009793449297,
    109.9999374285702
  ),
  (
    'left',
    100.0,
    '100',
    138.00024400709415,
    5.0,
    90.00009793449297,
    109.9999374285702
  ),
  (
    'left',
    105.0,
    '105',
    68.99969025721661,
    5.0,
    90.00009793449297,
    109.9999374285702
  ),
  (
    'left',
    109.9999374285702,
    '110',
    0.0,
    5.0,
    90.00009793449297,
    109.9999374285702
  ),
];

const _bottomUnzoomed = <_Title>[
  ('bottom', 0.0, '0', 0.0, 50.0, 0.0, 364.0),
  ('bottom', 50.0, '50', 51.64835164835165, 50.0, 0.0, 364.0),
  ('bottom', 100.0, '100', 103.2967032967033, 50.0, 0.0, 364.0),
  ('bottom', 150.0, '150', 154.94505494505495, 50.0, 0.0, 364.0),
  ('bottom', 200.0, '200', 206.5934065934066, 50.0, 0.0, 364.0),
  ('bottom', 250.0, '250', 258.24175824175825, 50.0, 0.0, 364.0),
  ('bottom', 300.0, '300', 309.8901098901099, 50.0, 0.0, 364.0),
  ('bottom', 350.0, '350', 361.53846153846155, 50.0, 0.0, 364.0),
  ('bottom', 364.0, '364', 376.0, 50.0, 0.0, 364.0),
];

const _bottomZoomed26 = <_Title>[
  ('bottom', 60.0, '60', 5.142857142857139, 10.0, 0.0, 364.0),
  ('bottom', 70.0, '70', 32.00000000000003, 10.0, 0.0, 364.0),
  ('bottom', 80.0, '80', 58.85714285714286, 10.0, 0.0, 364.0),
  ('bottom', 90.0, '90', 85.71428571428572, 10.0, 0.0, 364.0),
  ('bottom', 100.0, '100', 112.57142857142861, 10.0, 0.0, 364.0),
  ('bottom', 110.0, '110', 139.42857142857144, 10.0, 0.0, 364.0),
  ('bottom', 120.0, '120', 166.28571428571428, 10.0, 0.0, 364.0),
  ('bottom', 130.0, '130', 193.14285714285717, 10.0, 0.0, 364.0),
  ('bottom', 140.0, '140', 220.00000000000006, 10.0, 0.0, 364.0),
  ('bottom', 150.0, '150', 246.85714285714283, 10.0, 0.0, 364.0),
  ('bottom', 160.0, '160', 273.7142857142857, 10.0, 0.0, 364.0),
  ('bottom', 170.0, '170', 300.5714285714286, 10.0, 0.0, 364.0),
  ('bottom', 180.0, '180', 327.42857142857144, 10.0, 0.0, 364.0),
  ('bottom', 190.0, '190', 354.28571428571433, 10.0, 0.0, 364.0),
];

List<_Title> _trimmed(
  List<_Title> titles, {
  required bool minIncluded,
  required bool maxIncluded,
}) =>
    [
      if (minIncluded) titles.first,
      ...titles.sublist(1, titles.length - 1),
      if (maxIncluded) titles.last,
    ];

void main() {
  group('SideTitlesWidget titles match main', () {
    testWidgets('no zoom, automatic interval, min/maxIncluded', (tester) async {
      for (final (mi, ma) in _combos) {
        final out = <_Title>[];
        final c = TransformationController();
        final r = await _capture(
          tester,
          out,
          LineChart(
            LineChartData(
              titlesData: _titles(
                out,
                {'bottom': null, 'left': null},
                minIncluded: mi,
                maxIncluded: ma,
              ),
              lineBarsData: [LineChartBarData(spots: _spots)],
            ),
            transformationConfig: _config(FlScaleAxis.horizontal, c),
          ),
        );
        expect(
          r,
          [
            ..._trimmed(_bottomUnzoomed, minIncluded: mi, maxIncluded: ma),
            ..._trimmed(_left5, minIncluded: mi, maxIncluded: ma),
          ],
          reason: 'minIncluded: $mi, maxIncluded: $ma',
        );
      }
    });

    testWidgets('no zoom, explicit interval', (tester) async {
      final out = <_Title>[];
      final c = TransformationController();
      final r = await _capture(
        tester,
        out,
        LineChart(
          LineChartData(
            titlesData: _titles(out, {'bottom': 37, 'left': 3}),
            lineBarsData: [LineChartBarData(spots: _spots)],
          ),
          transformationConfig: _config(FlScaleAxis.horizontal, c),
        ),
      );
      expect(r, const <_Title>[
        ('bottom', 0.0, '0', 0.0, 37.0, 0.0, 364.0),
        ('bottom', 37.0, '37', 38.21978021978022, 37.0, 0.0, 364.0),
        ('bottom', 74.0, '74', 76.43956043956044, 37.0, 0.0, 364.0),
        ('bottom', 111.0, '111', 114.65934065934067, 37.0, 0.0, 364.0),
        ('bottom', 148.0, '148', 152.87912087912088, 37.0, 0.0, 364.0),
        ('bottom', 185.0, '185', 191.09890109890108, 37.0, 0.0, 364.0),
        ('bottom', 222.0, '222', 229.31868131868134, 37.0, 0.0, 364.0),
        ('bottom', 259.0, '259', 267.53846153846155, 37.0, 0.0, 364.0),
        ('bottom', 296.0, '296', 305.75824175824175, 37.0, 0.0, 364.0),
        ('bottom', 333.0, '333', 343.97802197802196, 37.0, 0.0, 364.0),
        ('bottom', 364.0, '364', 376.0, 37.0, 0.0, 364.0),
        (
          'left',
          90.00009793449297,
          '90',
          276.0,
          3.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          93.0,
          '93',
          234.6010192569227,
          3.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          96.0,
          '96',
          193.20068700699616,
          3.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          99.0,
          '99',
          151.80035475706967,
          3.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          102.0,
          '102',
          110.40002250714312,
          3.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          105.0,
          '105',
          68.99969025721661,
          3.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          108.0,
          '108',
          27.59935800729008,
          3.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          109.9999374285702,
          '110',
          0.0,
          3.0,
          90.00009793449297,
          109.9999374285702
        ),
      ]);
    });

    testWidgets(
        'horizontal zoom within maxScale and pan inside the data, '
        'min/maxIncluded', (tester) async {
      for (final (mi, ma) in _combos) {
        final out = <_Title>[];
        final c = TransformationController();
        final r = await _capture(
          tester,
          out,
          LineChart(
            LineChartData(
              titlesData: _titles(
                out,
                {'bottom': null, 'left': null},
                minIncluded: mi,
                maxIncluded: ma,
              ),
              lineBarsData: [LineChartBarData(spots: _spots)],
            ),
            transformationConfig: _config(FlScaleAxis.horizontal, c),
          ),
          controller: c,
          transform: _zoom(2.6, -60),
        );
        expect(
          r,
          [
            ..._bottomZoomed26,
            ..._trimmed(_left5, minIncluded: mi, maxIncluded: ma),
          ],
          reason: 'minIncluded: $mi, maxIncluded: $ma',
        );
      }
    });

    testWidgets('free zoom, explicit interval and non-zero baselines',
        (tester) async {
      final out = <_Title>[];
      final c = TransformationController();
      final r = await _capture(
        tester,
        out,
        LineChart(
          LineChartData(
            baselineX: 2.5,
            baselineY: 1.5,
            titlesData: _titles(out, {'bottom': 7, 'left': 2}),
            lineBarsData: [LineChartBarData(spots: _spots)],
          ),
          transformationConfig: _config(FlScaleAxis.free, c),
        ),
        controller: c,
        transform: _zoom(3, -40, -30),
      );
      expect(r, const <_Title>[
        ('bottom', 44.5, '44.5', 17.901098901098905, 7.0, 0.0, 364.0),
        ('bottom', 51.5, '51.5', 39.59340659340661, 7.0, 0.0, 364.0),
        ('bottom', 58.5, '58.5', 61.28571428571432, 7.0, 0.0, 364.0),
        ('bottom', 65.5, '65.5', 82.978021978022, 7.0, 0.0, 364.0),
        ('bottom', 72.5, '72.5', 104.67032967032968, 7.0, 0.0, 364.0),
        ('bottom', 79.5, '79.5', 126.36263736263739, 7.0, 0.0, 364.0),
        ('bottom', 86.5, '86.5', 148.05494505494505, 7.0, 0.0, 364.0),
        ('bottom', 93.5, '93.5', 169.74725274725273, 7.0, 0.0, 364.0),
        ('bottom', 100.5, '100.5', 191.43956043956047, 7.0, 0.0, 364.0),
        ('bottom', 107.5, '107.5', 213.13186813186815, 7.0, 0.0, 364.0),
        ('bottom', 114.5, '114.5', 234.82417582417582, 7.0, 0.0, 364.0),
        ('bottom', 121.5, '121.5', 256.5164835164835, 7.0, 0.0, 364.0),
        ('bottom', 128.5, '128.5', 278.20879120879124, 7.0, 0.0, 364.0),
        ('bottom', 135.5, '135.5', 299.9010989010989, 7.0, 0.0, 364.0),
        ('bottom', 142.5, '142.5', 321.5934065934066, 7.0, 0.0, 364.0),
        ('bottom', 149.5, '149.5', 343.2857142857143, 7.0, 0.0, 364.0),
        ('bottom', 156.5, '156.5', 364.978021978022, 7.0, 0.0, 364.0),
        (
          'left',
          101.5,
          '101.5',
          261.9002336463927,
          2.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          103.5,
          '103.5',
          179.09956914653958,
          2.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          105.5,
          '105.5',
          96.29890464668654,
          2.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          107.5,
          '107.5',
          13.498240146833524,
          2.0,
          90.00009793449297,
          109.9999374285702
        ),
      ]);
    });

    testWidgets('pan beyond the start of the data', (tester) async {
      final out = <_Title>[];
      final c = TransformationController();
      var m = _zoom(2.6);
      for (var i = 0; i < 5; i++) {
        m = m.multiplied(Matrix4.translationValues(20, 0, 0));
      }
      final r = await _capture(
        tester,
        out,
        LineChart(
          LineChartData(
            titlesData: _titles(out, {'bottom': null}),
            lineBarsData: [LineChartBarData(spots: _spots)],
          ),
          transformationConfig: _config(FlScaleAxis.horizontal, c),
        ),
        controller: c,
        transform: m,
      );
      expect(r, const <_Title>[
        ('bottom', 0.0, '0', 259.99999999999994, 10.0, 0.0, 364.0),
        ('bottom', 10.0, '10', 288.4285714285714, 10.0, 0.0, 364.0),
        ('bottom', 20.0, '20', 316.8571428571428, 10.0, 0.0, 364.0),
        ('bottom', 30.0, '30', 345.2857142857142, 10.0, 0.0, 364.0),
        ('bottom', 40.0, '40', 373.71428571428567, 10.0, 0.0, 364.0),
      ]);
    });

    testWidgets('scale below 1', (tester) async {
      final out = <_Title>[];
      final c = TransformationController();
      final r = await _capture(
        tester,
        out,
        LineChart(
          LineChartData(
            titlesData: _titles(out, {'bottom': null}),
            lineBarsData: [LineChartBarData(spots: _spots)],
          ),
          transformationConfig: _config(FlScaleAxis.horizontal, c),
        ),
        controller: c,
        // getMaxScaleOnAxis includes z, so z must also be below 1.
        transform: Matrix4.diagonal3Values(0.9, 0.9, 0.9),
      );
      expect(r, const <_Title>[
        ('bottom', 0.0, '0', 0.0, 50.0, 0.0, 364.0),
        ('bottom', 50.0, '50', 49.203296703296715, 50.0, 0.0, 364.0),
        ('bottom', 100.0, '100', 98.40659340659343, 50.0, 0.0, 364.0),
        ('bottom', 150.0, '150', 147.60989010989013, 50.0, 0.0, 364.0),
        ('bottom', 200.0, '200', 196.81318681318686, 50.0, 0.0, 364.0),
        ('bottom', 250.0, '250', 246.01648351648356, 50.0, 0.0, 364.0),
        ('bottom', 300.0, '300', 295.21978021978026, 50.0, 0.0, 364.0),
        ('bottom', 350.0, '350', 344.42307692307696, 50.0, 0.0, 364.0),
        ('bottom', 364.0, '364', 358.20000000000005, 50.0, 0.0, 364.0),
      ]);
    });

    testWidgets('vertical zoom, left and right', (tester) async {
      final out = <_Title>[];
      final c = TransformationController();
      final r = await _capture(
        tester,
        out,
        LineChart(
          LineChartData(
            titlesData: _titles(out, {'left': null, 'right': null}),
            lineBarsData: [LineChartBarData(spots: _spots)],
          ),
          transformationConfig: _config(FlScaleAxis.vertical, c),
        ),
        controller: c,
        transform: _zoom(3, 0, -50),
      );
      const values = <(double, String, double)>[
        (100.0, '100', 297.000790370805),
        (101.0, '101', 252.3004316371886),
        (102.0, '102', 207.60007290357234),
        (103.0, '103', 162.899714169956),
        (104.0, '104', 118.19935543633969),
        (105.0, '105', 73.49899670272342),
        (106.0, '106', 28.798637969107006),
      ];
      expect(r, [
        for (final side in ['right', 'left'])
          for (final (v, f, p) in values)
            (side, v, f, p, 1.0, 90.00009793449297, 109.9999374285702),
      ]);
    });

    testWidgets('free zoom, bottom and left', (tester) async {
      final out = <_Title>[];
      final c = TransformationController();
      final r = await _capture(
        tester,
        out,
        LineChart(
          LineChartData(
            titlesData: _titles(out, {'bottom': null, 'left': null}),
            lineBarsData: [LineChartBarData(spots: _spots)],
          ),
          transformationConfig: _config(FlScaleAxis.free, c),
        ),
        controller: c,
        transform: _zoom(4, -30, -20),
      );
      expect(r, const <_Title>[
        ('bottom', 30.0, '30', 3.956043956043956, 10.0, 0.0, 364.0),
        ('bottom', 40.0, '40', 45.274725274725284, 10.0, 0.0, 364.0),
        ('bottom', 50.0, '50', 86.5934065934066, 10.0, 0.0, 364.0),
        ('bottom', 60.0, '60', 127.91208791208791, 10.0, 0.0, 364.0),
        ('bottom', 70.0, '70', 169.23076923076923, 10.0, 0.0, 364.0),
        ('bottom', 80.0, '80', 210.54945054945057, 10.0, 0.0, 364.0),
        ('bottom', 90.0, '90', 251.86813186813185, 10.0, 0.0, 364.0),
        ('bottom', 100.0, '100', 293.1868131868132, 10.0, 0.0, 364.0),
        ('bottom', 110.0, '110', 334.5054945054945, 10.0, 0.0, 364.0),
        ('bottom', 120.0, '120', 375.8241758241758, 10.0, 0.0, 364.0),
        (
          'left',
          104.0,
          '104',
          251.19920402876846,
          0.5,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          104.5,
          '104.5',
          223.59898252881743,
          0.5,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          105.0,
          '105',
          195.99876102886645,
          0.5,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          105.5,
          '105.5',
          168.3985395289154,
          0.5,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          106.0,
          '106',
          140.79831802896433,
          0.5,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          106.5,
          '106.5',
          113.19809652901338,
          0.5,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          107.0,
          '107',
          85.59787502906232,
          0.5,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          107.5,
          '107.5',
          57.997653529111375,
          0.5,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          108.0,
          '108',
          30.397432029160314,
          0.5,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          108.5,
          '108.5',
          2.797210529209238,
          0.5,
          90.00009793449297,
          109.9999374285702
        ),
      ]);
    });

    testWidgets('free zoom, top and right', (tester) async {
      final out = <_Title>[];
      final c = TransformationController();
      final r = await _capture(
        tester,
        out,
        LineChart(
          LineChartData(
            titlesData: _titles(out, {'top': null, 'right': null}),
            lineBarsData: [LineChartBarData(spots: _spots)],
          ),
          transformationConfig: _config(FlScaleAxis.free, c),
        ),
        controller: c,
        transform: _zoom(2, -50, -40),
      );
      expect(r, const <_Title>[
        (
          'right',
          98.0,
          '98',
          251.20093101409032,
          1.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'right',
          99.0,
          '99',
          223.60070951413934,
          1.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'right',
          100.0,
          '100',
          196.0004880141883,
          1.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'right',
          101.0,
          '101',
          168.40026651423725,
          1.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'right',
          102.0,
          '102',
          140.80004501428624,
          1.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'right',
          103.0,
          '103',
          113.19982351433524,
          1.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'right',
          104.0,
          '104',
          85.59960201438423,
          1.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'right',
          105.0,
          '105',
          57.99938051443323,
          1.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'right',
          106.0,
          '106',
          30.399159014482166,
          1.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'right',
          107.0,
          '107',
          2.7989375145311612,
          1.0,
          90.00009793449297,
          109.9999374285702
        ),
        ('top', 60.0, '60', 23.956043956043956, 20.0, 0.0, 364.0),
        ('top', 80.0, '80', 65.27472527472528, 20.0, 0.0, 364.0),
        ('top', 100.0, '100', 106.5934065934066, 20.0, 0.0, 364.0),
        ('top', 120.0, '120', 147.9120879120879, 20.0, 0.0, 364.0),
        ('top', 140.0, '140', 189.23076923076923, 20.0, 0.0, 364.0),
        ('top', 160.0, '160', 230.54945054945057, 20.0, 0.0, 364.0),
        ('top', 180.0, '180', 271.86813186813185, 20.0, 0.0, 364.0),
        ('top', 200.0, '200', 313.1868131868132, 20.0, 0.0, 364.0),
        ('top', 220.0, '220', 354.5054945054945, 20.0, 0.0, 364.0),
      ]);
    });

    testWidgets('rotationQuarterTurns 1 with free zoom', (tester) async {
      final out = <_Title>[];
      final c = TransformationController();
      final r = await _capture(
        tester,
        out,
        LineChart(
          LineChartData(
            rotationQuarterTurns: 1,
            titlesData: _titles(out, {'bottom': null, 'left': null}),
            lineBarsData: [LineChartBarData(spots: _spots)],
          ),
          transformationConfig: _config(FlScaleAxis.free, c),
        ),
        controller: c,
        transform: _zoom(2.5, -40, -30),
      );
      expect(r, const <_Title>[
        ('bottom', 60.0, '60', 13.736263736263751, 20.0, 0.0, 364.0),
        ('bottom', 80.0, '80', 51.648351648351664, 20.0, 0.0, 364.0),
        ('bottom', 100.0, '100', 89.5604395604396, 20.0, 0.0, 364.0),
        ('bottom', 120.0, '120', 127.47252747252749, 20.0, 0.0, 364.0),
        ('bottom', 140.0, '140', 165.38461538461542, 20.0, 0.0, 364.0),
        ('bottom', 160.0, '160', 203.2967032967033, 20.0, 0.0, 364.0),
        ('bottom', 180.0, '180', 241.20879120879124, 20.0, 0.0, 364.0),
        (
          'left',
          101.0,
          '101',
          348.00045384670835,
          1.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          102.0,
          '102',
          301.00007665476284,
          1.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          103.0,
          '103',
          253.99969946281726,
          1.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          104.0,
          '104',
          206.9993222708717,
          1.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          105.0,
          '105',
          159.99894507892617,
          1.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          106.0,
          '106',
          112.99856788698052,
          1.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          107.0,
          '107',
          65.99819069503495,
          1.0,
          90.00009793449297,
          109.9999374285702
        ),
        (
          'left',
          108.0,
          '108',
          18.997813503089404,
          1.0,
          90.00009793449297,
          109.9999374285702
        ),
      ]);
    });

    testWidgets('zoom far beyond maxScale (1.1^140)', (tester) async {
      final out = <_Title>[];
      final c = TransformationController();
      final scale = math.pow(1.1, 140).toDouble();
      final r = await _capture(
        tester,
        out,
        LineChart(
          LineChartData(
            titlesData: _titles(out, {'bottom': null}),
            lineBarsData: [LineChartBarData(spots: _spots)],
          ),
          transformationConfig: _config(FlScaleAxis.horizontal, c),
        ),
        controller: c,
        transform: Matrix4.diagonal3Values(scale, scale, 1),
      );
      expect(r, const <_Title>[
        ('bottom', 0.0, '0', 0.0, 0.00005, 0.0, 364.0),
        ('bottom', 0.00005, '0.00005', 34.097898598632554, 0.00005, 0.0, 364.0),
        ('bottom', 0.0001, '0.0001', 68.19579719726511, 0.00005, 0.0, 364.0),
        (
          'bottom',
          0.00015000000000000001,
          '0.00015',
          102.29369579589768,
          0.00005,
          0.0,
          364.0
        ),
        ('bottom', 0.0002, '0.0002', 136.39159439453022, 0.00005, 0.0, 364.0),
        ('bottom', 0.00025, '0.00025', 170.48949299316274, 0.00005, 0.0, 364.0),
        (
          'bottom',
          0.00030000000000000003,
          '0.0003',
          204.58739159179535,
          0.00005,
          0.0,
          364.0
        ),
        ('bottom', 0.00035, '0.00035', 238.68529019042785, 0.00005, 0.0, 364.0),
        ('bottom', 0.0004, '0.0004', 272.78318878906043, 0.00005, 0.0, 364.0),
        (
          'bottom',
          0.00045000000000000004,
          '0.00045',
          306.88108738769296,
          0.00005,
          0.0,
          364.0
        ),
        ('bottom', 0.0005, '0.0005', 340.9789859863255, 0.00005, 0.0, 364.0),
        ('bottom', 0.00055, '0.00055', 375.0768845849581, 0.00005, 0.0, 364.0),
      ]);
    });

    testWidgets('BarChart vertical zoom', (tester) async {
      final out = <_Title>[];
      final c = TransformationController();
      final r = await _capture(
        tester,
        out,
        BarChart(
          _barData(_titles(out, {'left': null, 'bottom': null})),
          transformationConfig: _config(FlScaleAxis.vertical, c),
        ),
        controller: c,
        transform: _zoom(3, 0, -40),
      );
      expect(r, const <_Title>[
        ('bottom', 0.0, '0', 50.857142857142854, 0.1, 0.0, 1.0),
        ('bottom', 1.0, '1', 105.71428571428571, 0.1, 0.0, 1.0),
        ('bottom', 2.0, '2', 160.57142857142856, 0.1, 0.0, 1.0),
        ('bottom', 3.0, '3', 215.42857142857142, 0.1, 0.0, 1.0),
        ('bottom', 4.0, '4', 270.2857142857143, 0.1, 0.0, 1.0),
        ('bottom', 5.0, '5', 325.1428571428571, 0.1, 0.0, 1.0),
        ('left', 9.0, '9', 227.22580645161287, 1.0, 0.0, 15.5),
        ('left', 10.0, '10', 173.80645161290323, 1.0, 0.0, 15.5),
        ('left', 11.0, '11', 120.38709677419352, 1.0, 0.0, 15.5),
        ('left', 12.0, '12', 66.96774193548391, 1.0, 0.0, 15.5),
        ('left', 13.0, '13', 13.548387096774192, 1.0, 0.0, 15.5),
      ]);
    });

    testWidgets('BarChart free zoom (spaceEvenly)', (tester) async {
      final out = <_Title>[];
      final c = TransformationController();
      final r = await _capture(
        tester,
        out,
        BarChart(
          _barData(_titles(out, {'left': null, 'bottom': null})),
          transformationConfig: _config(FlScaleAxis.free, c),
        ),
        controller: c,
        transform: _zoom(2, -30, -30),
      );
      expect(r, const <_Title>[
        ('bottom', 0.0, '0', 44.57142857142857, 0.05, 0.0, 1.0),
        ('bottom', 1.0, '1', 153.14285714285714, 0.05, 0.0, 1.0),
        ('bottom', 2.0, '2', 261.7142857142857, 0.05, 0.0, 1.0),
        ('bottom', 3.0, '3', 370.2857142857143, 0.05, 0.0, 1.0),
        ('left', 7.0, '7', 242.70967741935482, 1.0, 0.0, 15.5),
        ('left', 8.0, '8', 207.0967741935484, 1.0, 0.0, 15.5),
        ('left', 9.0, '9', 171.48387096774192, 1.0, 0.0, 15.5),
        ('left', 10.0, '10', 135.8709677419355, 1.0, 0.0, 15.5),
        ('left', 11.0, '11', 100.25806451612902, 1.0, 0.0, 15.5),
        ('left', 12.0, '12', 64.64516129032259, 1.0, 0.0, 15.5),
        ('left', 13.0, '13', 29.032258064516114, 1.0, 0.0, 15.5),
      ]);
    });

    testWidgets('reversed axis (minX > maxX) with zoom', (tester) async {
      final out = <_Title>[];
      final c = TransformationController();
      final r = await _capture(
        tester,
        out,
        LineChart(
          LineChartData(
            minX: 364,
            maxX: 0,
            titlesData: _titles(out, {'bottom': null}),
            lineBarsData: [LineChartBarData(spots: _spots)],
          ),
          transformationConfig: _config(FlScaleAxis.horizontal, c),
        ),
        controller: c,
        transform: _zoom(2),
      );
      expect(r, const <_Title>[
        ('bottom', 0.0, '0', 0.0, -19.157894736842106, 364.0, 0.0),
      ]);
    });

    testWidgets('BarChart without bar groups has no bottom titles',
        (tester) async {
      final out = <_Title>[];
      final c = TransformationController();
      final r = await _capture(
        tester,
        out,
        BarChart(
          BarChartData(
            titlesData: _titles(out, {'bottom': null}),
            barGroups: const [],
          ),
          transformationConfig: _config(FlScaleAxis.vertical, c),
        ),
        controller: c,
        transform: _zoom(2, 0, -30),
      );
      expect(r, isEmpty);
    });

    testWidgets(
        'an interval below the precision of the axis values keeps every '
        'rounded copy of a value', (tester) async {
      const min = -1137515111.329804;
      const max = -1137515111.3297403;
      const interval = 2.2744078440161978e-8;
      const size = 353.9629002481155;
      final out = <_Title>[];
      final r = await _capture(
        tester,
        out,
        SideTitlesWidget(
          side: AxisSide.bottom,
          axisChartData: LineChartData(
            minX: min,
            maxX: max,
            baselineX: -1137515111.3298426,
            minY: 0,
            maxY: 1,
            borderData: FlBorderData(show: false),
            titlesData: _titles(out, {'bottom': interval}, minIncluded: false),
          ),
          parentSize: const Size(size, 300),
          chartVirtualRect:
              const Rect.fromLTWH(-192.74390008501928, 0, size, 300),
        ),
      );
      // (axisValue, formattedValue, axisPosition, consecutive copies)
      const runs = <(double, String, double, int)>[
        (-1137515111.3297694, '-1.1375151113B', -0.5168568791138739, 11),
        (-1137515111.3297691, '-1.1375151113B', 0.8088468671337523, 10),
        (-1137515111.329769, '-1.1375151113B', 2.1345506133813785, 11),
        (-1137515111.3297687, '-1.1375151113B', 3.4602543596290047, 10),
        (-1137515111.3297684, '-1.1375151113B', 4.785958105876631, 11),
        (-1137515111.3297682, '-1.1375151113B', 6.111661852124257, 10),
        (-1137515111.329768, '-1.1375151113B', 7.437365598371883, 11),
        (-1137515111.3297677, '-1.1375151113B', 8.763069344619481, 10),
        (-1137515111.3297675, '-1.1375151113B', 10.088773090867107, 11),
        (-1137515111.3297672, '-1.1375151113B', 11.414476837114734, 10),
        (-1137515111.329767, '-1.1375151113B', 12.74018058336236, 11),
        (-1137515111.3297668, '-1.1375151113B', 14.065884329609986, 10),
        (-1137515111.3297665, '-1.1375151113B', 15.391588075857612, 11),
        (-1137515111.3297663, '-1.1375151113B', 16.71729182210524, 10),
        (-1137515111.329766, '-1.1375151113B', 18.042995568352865, 10),
        (-1137515111.3297658, '-1.1375151113B', 19.36869931460049, 11),
        (-1137515111.3297656, '-1.1375151113B', 20.694403060848117, 10),
        (-1137515111.3297653, '-1.1375151113B', 22.020106807095743, 11),
        (-1137515111.329765, '-1.1375151113B', 23.34581055334337, 10),
        (-1137515111.3297648, '-1.1375151113B', 24.671514299590967, 11),
        (-1137515111.3297646, '-1.1375151113B', 25.997218045838594, 10),
        (-1137515111.3297644, '-1.1375151113B', 27.32292179208622, 11),
        (-1137515111.3297641, '-1.1375151113B', 28.648625538333846, 10),
        (-1137515111.329764, '-1.1375151113B', 29.974329284581472, 11),
        (-1137515111.3297637, '-1.1375151113B', 31.3000330308291, 10),
        (-1137515111.3297634, '-1.1375151113B', 32.625736777076725, 11),
        (-1137515111.3297632, '-1.1375151113B', 33.95144052332435, 10),
        (-1137515111.329763, '-1.1375151113B', 35.27714426957198, 11),
        (-1137515111.3297627, '-1.1375151113B', 36.6028480158196, 10),
        (-1137515111.3297625, '-1.1375151113B', 37.92855176206723, 11),
        (-1137515111.3297622, '-1.1375151113B', 39.254255508314856, 10),
        (-1137515111.329762, '-1.1375151113B', 40.57995925456245, 11),
        (-1137515111.3297617, '-1.1375151113B', 41.90566300081008, 10),
        (-1137515111.3297615, '-1.1375151113B', 43.231366747057706, 11),
        (-1137515111.3297613, '-1.1375151113B', 44.55707049330533, 10),
        (-1137515111.329761, '-1.1375151113B', 45.88277423955296, 11),
        (-1137515111.3297608, '-1.1375151113B', 47.208477985800585, 10),
        (-1137515111.3297606, '-1.1375151113B', 48.53418173204821, 11),
        (-1137515111.3297603, '-1.1375151113B', 49.85988547829584, 10),
        (-1137515111.32976, '-1.1375151113B', 51.18558922454346, 11),
        (-1137515111.3297598, '-1.1375151113B', 52.51129297079109, 10),
        (-1137515111.3297596, '-1.1375151113B', 53.836996717038716, 11),
        (-1137515111.3297594, '-1.1375151113B', 55.16270046328634, 10),
        (-1137515111.3297591, '-1.1375151113B', 56.48840420953397, 10),
        (-1137515111.329759, '-1.1375151113B', 57.814107955781566, 11),
        (-1137515111.3297586, '-1.1375151113B', 59.13981170202919, 10),
        (-1137515111.3297584, '-1.1375151113B', 60.46551544827682, 11),
        (-1137515111.3297582, '-1.1375151113B', 61.791219194524444, 10),
        (-1137515111.329758, '-1.1375151113B', 63.11692294077207, 11),
        (-1137515111.3297577, '-1.1375151113B', 64.4426266870197, 10),
        (-1137515111.3297575, '-1.1375151113B', 65.7683304332673, 11),
        (-1137515111.3297572, '-1.1375151113B', 67.09403417951495, 10),
        (-1137515111.329757, '-1.1375151113B', 68.41973792576255, 11),
        (-1137515111.3297567, '-1.1375151113B', 69.7454416720102, 10),
        (-1137515111.3297565, '-1.1375151113B', 71.0711454182578, 11),
        (-1137515111.3297563, '-1.1375151113B', 72.39684916450545, 10),
        (-1137515111.329756, '-1.1375151113B', 73.72255291075305, 11),
        (-1137515111.3297558, '-1.1375151113B', 75.04825665700065, 10),
        (-1137515111.3297555, '-1.1375151113B', 76.3739604032483, 11),
        (-1137515111.3297553, '-1.1375151113B', 77.6996641494959, 10),
        (-1137515111.329755, '-1.1375151113B', 79.02536789574356, 11),
        (-1137515111.3297548, '-1.1375151113B', 80.35107164199115, 10),
        (-1137515111.3297546, '-1.1375151113B', 81.67677538823881, 11),
        (-1137515111.3297544, '-1.1375151113B', 83.0024791344864, 10),
        (-1137515111.329754, '-1.1375151113B', 84.32818288073406, 11),
        (-1137515111.3297539, '-1.1375151113B', 85.65388662698166, 10),
        (-1137515111.3297536, '-1.1375151113B', 86.97959037322931, 11),
        (-1137515111.3297534, '-1.1375151113B', 88.30529411947691, 10),
        (-1137515111.3297532, '-1.1375151113B', 89.63099786572451, 11),
        (-1137515111.329753, '-1.1375151113B', 90.95670161197216, 10),
        (-1137515111.3297527, '-1.1375151113B', 92.28240535821976, 11),
        (-1137515111.3297524, '-1.1375151113B', 93.60810910446742, 10),
        (-1137515111.3297522, '-1.1375151113B', 94.93381285071501, 10),
        (-1137515111.329752, '-1.1375151113B', 96.25951659696267, 11),
        (-1137515111.3297517, '-1.1375151113B', 97.58522034321027, 10),
        (-1137515111.3297515, '-1.1375151113B', 98.91092408945792, 11),
        (-1137515111.3297513, '-1.1375151113B', 100.23662783570552, 10),
        (-1137515111.329751, '-1.1375151113B', 101.56233158195317, 11),
        (-1137515111.3297508, '-1.1375151113B', 102.88803532820077, 10),
        (-1137515111.3297505, '-1.1375151113B', 104.21373907444843, 11),
        (-1137515111.3297503, '-1.1375151113B', 105.53944282069602, 10),
        (-1137515111.32975, '-1.1375151113B', 106.86514656694362, 11),
        (-1137515111.3297498, '-1.1375151113B', 108.19085031319128, 10),
        (-1137515111.3297496, '-1.1375151113B', 109.51655405943887, 11),
        (-1137515111.3297493, '-1.1375151113B', 110.84225780568653, 10),
        (-1137515111.329749, '-1.1375151113B', 112.16796155193413, 11),
        (-1137515111.3297489, '-1.1375151113B', 113.49366529818178, 10),
        (-1137515111.3297486, '-1.1375151113B', 114.81936904442938, 11),
        (-1137515111.3297484, '-1.1375151113B', 116.14507279067703, 10),
        (-1137515111.3297482, '-1.1375151113B', 117.47077653692463, 11),
        (-1137515111.329748, '-1.1375151113B', 118.79648028317229, 10),
        (-1137515111.3297477, '-1.1375151113B', 120.12218402941988, 11),
        (-1137515111.3297474, '-1.1375151113B', 121.44788777566748, 10),
        (-1137515111.3297472, '-1.1375151113B', 122.77359152191514, 11),
        (-1137515111.329747, '-1.1375151113B', 124.09929526816273, 10),
        (-1137515111.3297467, '-1.1375151113B', 125.42499901441039, 11),
        (-1137515111.3297465, '-1.1375151113B', 126.75070276065799, 10),
        (-1137515111.3297462, '-1.1375151113B', 128.07640650690564, 11),
        (-1137515111.329746, '-1.1375151113B', 129.40211025315324, 10),
        (-1137515111.3297458, '-1.1375151113B', 130.7278139994009, 11),
        (-1137515111.3297455, '-1.1375151113B', 132.0535177456485, 10),
        (-1137515111.3297453, '-1.1375151113B', 133.37922149189615, 10),
        (-1137515111.329745, '-1.1375151113B', 134.70492523814374, 11),
        (-1137515111.3297448, '-1.1375151113B', 136.0306289843914, 10),
        (-1137515111.3297446, '-1.1375151113B', 137.356332730639, 11),
        (-1137515111.3297443, '-1.1375151113B', 138.6820364768866, 10),
        (-1137515111.329744, '-1.1375151113B', 140.00774022313425, 11),
        (-1137515111.3297439, '-1.1375151113B', 141.33344396938185, 10),
        (-1137515111.3297436, '-1.1375151113B', 142.6591477156295, 11),
        (-1137515111.3297434, '-1.1375151113B', 143.9848514618771, 10),
        (-1137515111.3297431, '-1.1375151113B', 145.31055520812475, 11),
        (-1137515111.329743, '-1.1375151113B', 146.63625895437235, 10),
        (-1137515111.3297427, '-1.1375151113B', 147.96196270062, 11),
        (-1137515111.3297424, '-1.1375151113B', 149.2876664468676, 10),
        (-1137515111.3297422, '-1.1375151113B', 150.61337019311526, 11),
        (-1137515111.329742, '-1.1375151113B', 151.93907393936286, 10),
        (-1137515111.3297417, '-1.1375151113B', 153.26477768561045, 11),
        (-1137515111.3297415, '-1.1375151113B', 154.59048143185805, 10),
        (-1137515111.3297412, '-1.1375151113B', 155.9161851781057, 11),
        (-1137515111.329741, '-1.1375151113B', 157.2418889243533, 10),
        (-1137515111.3297408, '-1.1375151113B', 158.56759267060096, 11),
        (-1137515111.3297405, '-1.1375151113B', 159.89329641684856, 10),
        (-1137515111.3297403, '-1.1375151113B', 161.2190001630962, 1),
      ];
      expect(r.length, 1280);
      expect(r, [
        for (final (value, formatted, position, copies) in runs)
          for (var i = 0; i < copies; i++)
            ('bottom', value, formatted, position, interval, min, max),
      ]);
    });
  });

  group(
      'SideTitlesWidget keeps the edge title when the data edge is panned '
      'off-screen', () {
    testWidgets('horizontal, min edge', (tester) async {
      final out = <_Title>[];
      final c = TransformationController();
      final r = await _capture(
        tester,
        out,
        LineChart(
          LineChartData(
            minX: 0.8,
            maxX: 10,
            titlesData: _titles(out, {'bottom': 1}),
            lineBarsData: [
              LineChartBarData(spots: const [FlSpot(0.8, 1), FlSpot(10, 2)]),
            ],
          ),
          transformationConfig: _config(FlScaleAxis.horizontal, c),
        ),
        controller: c,
        transform: _zoom(3, -5),
      );
      expect(r.first.$2, 1.0);
      expect(r, const <_Title>[
        ('bottom', 1.0, '1', 10.956521739130432, 1.0, 0.8, 10.0),
        ('bottom', 2.0, '2', 140.7391304347826, 1.0, 0.8, 10.0),
        ('bottom', 3.0, '3', 270.5217391304348, 1.0, 0.8, 10.0),
      ]);
    });

    testWidgets('horizontal, max edge', (tester) async {
      final out = <_Title>[];
      final c = TransformationController();
      final r = await _capture(
        tester,
        out,
        LineChart(
          LineChartData(
            minX: 0,
            maxX: 9.8,
            titlesData: _titles(out, {'bottom': 1}),
            lineBarsData: [
              LineChartBarData(spots: const [FlSpot(0, 1), FlSpot(9.8, 2)]),
            ],
          ),
          transformationConfig: _config(FlScaleAxis.horizontal, c),
        ),
        controller: c,
        transform: _zoom(3, -262),
      );
      expect(r.last.$2, 9.0);
      expect(r, const <_Title>[
        ('bottom', 7.0, '7', 66.85714285714278, 1.0, 0.0, 9.8),
        ('bottom', 8.0, '8', 188.69387755102025, 1.0, 0.0, 9.8),
        ('bottom', 9.0, '9', 310.53061224489784, 1.0, 0.0, 9.8),
      ]);
    });

    testWidgets('vertical, min edge', (tester) async {
      final out = <_Title>[];
      final c = TransformationController();
      final r = await _capture(
        tester,
        out,
        LineChart(
          LineChartData(
            minY: 0.8,
            maxY: 10,
            titlesData: _titles(out, {'left': 1}),
            lineBarsData: [
              LineChartBarData(spots: const [FlSpot(0, 0.8), FlSpot(1, 10)]),
            ],
          ),
          transformationConfig: _config(FlScaleAxis.vertical, c),
        ),
        controller: c,
        transform: _zoom(3, 0, -195),
      );
      expect(r.first.$2, 1.0);
      expect(r, const <_Title>[
        ('left', 1.0, '1', 289.5652173913044, 1.0, 0.8, 10.0),
        ('left', 2.0, '2', 192.39130434782612, 1.0, 0.8, 10.0),
        ('left', 3.0, '3', 95.21739130434776, 1.0, 0.8, 10.0),
      ]);
    });
  });
}
