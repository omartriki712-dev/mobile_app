import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/shared/ui/charts/line_chart.dart';

const _labels = ['Q1', 'Q2', 'Q3', 'Q4'];
const List<double> _primaryValues = [1200, 900, 1500, 3100];
const List<double> _secondaryValues = [1000, 750, 1250, 2580];

Widget _wrap(Widget child) {
  return MaterialApp(
    home: Scaffold(body: SizedBox(width: 390, child: child)),
  );
}

void main() {
  testWidgets('draws configurable series and x-axis labels', (tester) async {
    await tester.pumpWidget(
      _wrap(
        GenericLineChart(
          xAxisLabels: _labels,
          series: const [
            LineChartSeries(
              label: 'Primary',
              values: _primaryValues,
              color: Colors.blue,
            ),
            LineChartSeries(
              label: 'Secondary',
              values: _secondaryValues,
              color: Colors.green,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final chart = tester.widget<LineChart>(find.byType(LineChart));
    expect(chart.data.lineBarsData, hasLength(2));
    for (final bar in chart.data.lineBarsData) {
      expect(bar.spots, hasLength(4));
      expect(bar.spots.first.x, 0);
      expect(bar.spots.last.x, 3);
    }
    expect(chart.data.minX, 0);
    expect(chart.data.maxX, 3);
    expect(chart.data.minY, 0);
    expect(chart.data.maxY, greaterThanOrEqualTo(3100));
    expect(find.text('Q1'), findsOneWidget);
    expect(find.text('Q4'), findsOneWidget);
    expect(find.text('Primary'), findsOneWidget);
    expect(find.text('Secondary'), findsOneWidget);
    expect(find.text('4.0k'), findsOneWidget);
  });

  testWidgets('keeps a readable axis when there is no data', (tester) async {
    await tester.pumpWidget(
      _wrap(
        GenericLineChart(
          xAxisLabels: const ['A', 'B'],
          series: const [
            LineChartSeries(
              label: 'Empty series',
              values: [0, 0],
              color: Colors.blue,
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    final chart = tester.widget<LineChart>(find.byType(LineChart));
    expect(chart.data.maxY, 100);
    expect(chart.data.gridData.horizontalInterval, 20);
  });
}
