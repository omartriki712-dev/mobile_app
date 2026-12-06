import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/shared/ui/charts/chart.dart';

void main() {
  testWidgets('renders chart header, description, actions and content', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChartContainer(
            title: 'Monthly totals',
            description: 'Revenue by month',
            actions: const Icon(Icons.more_horiz),
            child: const Text('Chart body'),
          ),
        ),
      ),
    );

    expect(find.text('Monthly totals'), findsOneWidget);
    expect(find.text('Revenue by month'), findsOneWidget);
    expect(find.byIcon(Icons.more_horiz), findsOneWidget);
    expect(find.text('Chart body'), findsOneWidget);
  });

  testWidgets('renders config labels and resolves tooltip config', (
    tester,
  ) async {
    const config = <String, ChartConfigItem>{
      'total': ChartConfigItem(label: 'Total sales', color: Colors.blue),
    };
    const payload = TooltipPayloadItem(
      dataKey: 'total',
      name: 'series',
      value: 42,
    );
    ChartConfigItem? resolved;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChartProvider(
            config: config,
            child: Builder(
              builder: (context) {
                resolved = getPayloadConfig(
                  ChartScope.of(context),
                  payload,
                  'series',
                );
                return const ChartLegendContent(config: config);
              },
            ),
          ),
        ),
      ),
    );

    expect(find.text('Total sales'), findsOneWidget);
    expect(resolved, same(config['total']));
  });

  testWidgets('tooltip can render without an optional chart scope', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ChartTooltipContent(
            label: 'January',
            payload: [TooltipPayloadItem(name: 'Sales', value: 1200)],
          ),
        ),
      ),
    );

    expect(find.text('Sales'), findsOneWidget);
    expect(find.text('1,200'), findsOneWidget);
  });
}
