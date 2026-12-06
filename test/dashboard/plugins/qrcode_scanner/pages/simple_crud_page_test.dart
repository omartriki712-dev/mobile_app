import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/screens/simple_crud_page.dart';

class _Record {
  const _Record(this.id, this.name);

  final int id;
  final String name;
}

void main() {
  testWidgets('renders columns, records, and row actions', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SimpleCrudPage<_Record>(
            instances: const [_Record(1, 'Acme')],
            total: 1,
            currentPage: 1,
            pageSize: 10,
            columns: [
              SimpleCrudColumn(
                label: 'ID',
                numeric: true,
                buildCell: (context, record) => Text('${record.id}'),
              ),
              SimpleCrudColumn(
                label: 'Supplier',
                buildCell: (context, record) => Text(record.name),
              ),
            ],
            rowKey: (record) => record.id,
            notFoundMessage: 'No suppliers found',
            rowActionsBuilder: (context, record) => IconButton(
              tooltip: 'Edit ${record.name}',
              onPressed: () {},
              icon: const Icon(Icons.edit),
            ),
          ),
        ),
      ),
    );

    expect(find.text('ID'), findsOneWidget);
    expect(find.text('Supplier'), findsOneWidget);
    expect(find.text('Acme'), findsOneWidget);
    expect(find.text('Actions'), findsOneWidget);
    expect(find.byTooltip('Edit Acme'), findsOneWidget);
    expect(find.text('1 of 1'), findsOneWidget);
  });

  testWidgets('search and pagination invoke their callbacks', (tester) async {
    var searched = false;
    int? requestedPage;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SimpleCrudPage<_Record>(
            instances: const [_Record(1, 'Acme')],
            total: 30,
            currentPage: 1,
            pageSize: 10,
            columns: [
              SimpleCrudColumn(
                label: 'Supplier',
                buildCell: (context, record) => Text(record.name),
              ),
            ],
            notFoundMessage: 'No suppliers found',
            searchFields: [
              TextFormField(
                decoration: const InputDecoration(labelText: 'Name'),
              ),
            ],
            onSearch: () => searched = true,
            onPageChanged: (page) => requestedPage = page,
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Search'));
    await tester.pump();
    expect(searched, isTrue);

    await tester.tap(find.byTooltip('Next page'));
    await tester.pump();
    expect(requestedPage, 2);
  });

  testWidgets('shows the empty message and disables pagination', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SimpleCrudPage<_Record>(
            instances: const [],
            total: 0,
            currentPage: 1,
            pageSize: 10,
            columns: [
              SimpleCrudColumn(
                label: 'Supplier',
                buildCell: (context, record) => Text(record.name),
              ),
            ],
            notFoundMessage: 'No suppliers found',
            onPageChanged: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('No suppliers found'), findsOneWidget);
    final nextButton = tester.widget<IconButton>(
      find.byWidgetPredicate(
        (widget) => widget is IconButton && widget.tooltip == 'Next page',
      ),
    );
    expect(nextButton.onPressed, isNull);
  });
}
