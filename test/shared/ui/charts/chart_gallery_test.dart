import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/shared/ui/charts/chart_catalog_entry.dart';
import 'package:mobile_app/shared/ui/charts/chart_gallery_screen.dart';
import 'package:mobile_app/shared/ui/charts/chart_gallery_view_model.dart';

void main() {
  test('catalog exposes seven chart families and 33 sample variations', () {
    expect(ChartCatalogEntry.all, hasLength(7));
    expect(
      ChartCatalogEntry.all.fold<int>(
        0,
        (total, entry) => total + entry.sampleCount,
      ),
      33,
    );
  });

  test('view model filters entries by search text and chart kind', () {
    final viewModel = ChartGalleryViewModel();
    expect(viewModel.entries, hasLength(7));

    viewModel.updateQuery('trend');
    expect(viewModel.entries.map((entry) => entry.kind), [ChartKind.line]);

    viewModel.selectKind(ChartKind.bar);
    expect(viewModel.entries, isEmpty);

    viewModel.updateQuery('');
    expect(viewModel.entries.map((entry) => entry.kind), [ChartKind.bar]);
    viewModel.dispose();
  });

  testWidgets('gallery searches and displays matching chart families', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ChartGalleryScreen()));

    expect(find.text('Chart gallery'), findsOneWidget);
    expect(find.text('Explore chart types'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'gauge');
    await tester.pumpAndSettle();

    expect(find.text('Gauge charts'), findsOneWidget);
    expect(find.text('Line charts'), findsNothing);
  });
}
