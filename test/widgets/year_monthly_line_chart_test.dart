import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/widgets/charts/year_monthly_line_chart.dart';

const List<double> _total = [
  1200, 900, 1500, 1800, 2200, 1700, 1400, 2600, 3100, 2800, 2000, 2400,
];
const List<double> _net = [
  1000, 750, 1250, 1500, 1850, 1420, 1170, 2170, 2580, 2330, 1670, 2000,
];
const List<double> _vat = [
  200, 150, 250, 300, 350, 280, 230, 430, 520, 470, 330, 400,
];

Widget _wrap(Widget child) {
  return MaterialApp(
    home: Scaffold(
      body: SizedBox(width: 390, child: child),
    ),
  );
}

void main() {
  testWidgets('draws one line per series across twelve months', (tester) async {
    await tester.pumpWidget(
      _wrap(
        YearMonthlyLineChart(
          year: 2026,
          totalAmounts: _total,
          netAmounts: _net,
          vatAmounts: _vat,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final chart = tester.widget<LineChart>(find.byType(LineChart));
    expect(chart.data.lineBarsData, hasLength(3));
    for (final bar in chart.data.lineBarsData) {
      expect(bar.spots, hasLength(12));
      expect(bar.spots.first.x, 0);
      expect(bar.spots.last.x, 11);
    }
    expect(chart.data.minX, 0);
    expect(chart.data.maxX, 11);
    expect(chart.data.minY, 0);
    expect(chart.data.maxY, greaterThanOrEqualTo(3100));
  });

  testWidgets('labels every month and both axis titles', (tester) async {
    await tester.pumpWidget(
      _wrap(
        YearMonthlyLineChart(
          year: 2026,
          totalAmounts: _total,
          netAmounts: _net,
          vatAmounts: _vat,
        ),
      ),
    );
    await tester.pumpAndSettle();

    for (final month in ['Jan', 'Jun', 'Dec']) {
      expect(find.text(month), findsOneWidget);
    }
    expect(find.text('Total'), findsOneWidget);
    expect(find.text('Net amount'), findsOneWidget);
    expect(find.text('VAT'), findsOneWidget);
    expect(find.text('0'), findsOneWidget);
    expect(find.text('4.0k'), findsOneWidget);
  });

  testWidgets('keeps a readable axis when the year has no data', (tester) async {
    await tester.pumpWidget(
      _wrap(
        YearMonthlyLineChart(
          year: 2026,
          totalAmounts: List<double>.filled(12, 0),
          netAmounts: List<double>.filled(12, 0),
          vatAmounts: List<double>.filled(12, 0),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final chart = tester.widget<LineChart>(find.byType(LineChart));
    expect(chart.data.maxY, 100);
    expect(chart.data.gridData.horizontalInterval, 20);
  });
}
