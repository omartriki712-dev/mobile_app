import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/categories_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/invoices_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/suppliers_actions.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/schema/invoice_page.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/viewmodels/invoice_form_viewmodel.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/viewmodels/invoices_screen_viewmodel.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/screens/invoices_list_page.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/category.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/receipt.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/supplier.dart';
import 'package:provider/provider.dart';

class _FakeInvoicesActions implements InvoicesActions {
  final List<int> requestedPages = [];
  final List<int> requestedPageSizes = [];
  final List<Map<String, dynamic>?> requestedFilters = [];
  final List<int> deletedIds = [];
  int? requestedInvoiceId;
  Receipt? invoice;

  @override
  Future<InvoicePage> getInvoices({
    Map<String, dynamic>? filter,
    int pageSize = 10,
    int currentPage = 1,
  }) async {
    requestedPages.add(currentPage);
    requestedPageSizes.add(pageSize);
    requestedFilters.add(filter == null ? null : Map.of(filter));
    return InvoicePage(
      items: [_receipt(currentPage)],
      currentPage: currentPage,
      pageSize: pageSize,
      hasMore: currentPage == 1,
      totals: const {'total': 5, 'total_amount': 500, 'net_amount': 420},
    );
  }

  @override
  Future<Receipt?> getInvoice(int id) async {
    requestedInvoiceId = id;
    return invoice;
  }

  @override
  Future<void> deleteInvoice(int id) async {
    deletedIds.add(id);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeCategoriesActions implements CategoriesActions {
  int calls = 0;
  bool failFirstCall = false;

  @override
  Future<List<Category>> getAllCategories() async {
    calls++;
    if (failFirstCall && calls == 1) throw StateError('categories unavailable');
    return [Category(name: 'Travel')];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSuppliersActions implements SuppliersActions {
  int calls = 0;

  @override
  Future<List<Supplier>> getAllSuppliers() async {
    calls++;
    return [Supplier(name: 'Acme')];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Receipt _receipt(int id) => Receipt(
  id: id,
  dateInvoice: DateTime(2026, 1, 1),
  supplier: Supplier(name: 'Acme'),
  totalAmount: 100,
  vatRate: 16,
  vat: 16,
  netAmount: 84,
  currency: 'USD',
  category: Category(name: 'Travel'),
  paymentMethod: 'Cash',
);

void main() {
  group('InvoicesScreenViewModel', () {
    test('loads next page and refreshes page one after deletion', () async {
      final actions = _FakeInvoicesActions();
      final viewModel = InvoicesScreenViewModel(invoicesActions: actions);
      addTearDown(viewModel.dispose);

      await viewModel.loadInvoices();
      expect(viewModel.invoices.map((invoice) => invoice.id), [1]);
      expect(viewModel.hasMore, isTrue);

      await viewModel.loadInvoices(loadMore: true);
      expect(viewModel.invoices.map((invoice) => invoice.id), [1, 2]);
      expect(viewModel.currentPage, 2);

      await viewModel.deleteInvoice(1);
      expect(actions.deletedIds, [1]);
      await viewModel.loadInvoices();
      expect(actions.requestedPages, [1, 2, 1]);
      expect(viewModel.invoices.map((invoice) => invoice.id), [1]);
    });

    test('retains a load error for retry feedback', () async {
      final viewModel = InvoicesScreenViewModel(
        invoicesActions: _FailingInvoicesActions(),
      );
      addTearDown(viewModel.dispose);

      await viewModel.loadInvoices();
      expect(viewModel.error, isA<StateError>());
      expect(viewModel.isLoading, isFalse);
    });

    test('applies date, category, supplier and currency filters', () async {
      final actions = _FakeInvoicesActions();
      final viewModel = InvoicesScreenViewModel(invoicesActions: actions);
      addTearDown(viewModel.dispose);

      viewModel.setDateRange(DateTime(2026, 1, 1), DateTime(2026, 1, 31));
      viewModel.setCategoryId(3);
      viewModel.setSupplierId(8);
      viewModel.setCurrency('USD');
      await viewModel.applyFilters();

      expect(actions.requestedPages, [1]);
      expect(actions.requestedPageSizes, [10]);
      expect(actions.requestedFilters.single, {
        'date_invoice': {
          'type': 'date',
          'operator': 'between',
          'value': ['2026-01-01', '2026-01-31'],
        },
        'category': {'type': 'object_select', 'operator': 'exact', 'value': 3},
        'supplier': {'type': 'object_select', 'operator': 'exact', 'value': 8},
        'currency': {'type': 'string', 'operator': 'eq', 'value': 'USD'},
      });
      expect(viewModel.totalInvoices, 5);
      expect(viewModel.totalAmount, 500);
      expect(viewModel.netAmount, 420);

      await viewModel.changePageSize(20);
      expect(actions.requestedPageSizes, [10, 20]);
      expect(actions.requestedPages, [1, 1]);
      expect(actions.requestedFilters.last, actions.requestedFilters.first);

      await viewModel.clearFilters();
      expect(actions.requestedFilters.last, isNull);
      expect(viewModel.currency, isNull);
    });
  });

  testWidgets('invoice list displays summary, filters and invoice details', (
    tester,
  ) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<InvoicesActions>.value(value: _FakeInvoicesActions()),
          Provider<CategoriesActions>.value(value: _FakeCategoriesActions()),
          Provider<SuppliersActions>.value(value: _FakeSuppliersActions()),
        ],
        child: const MaterialApp(
          home: InvoicesListPage(editRoute: '/invoice/edit'),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Total invoices'), findsOneWidget);
    expect(find.text('Total amount'), findsOneWidget);
    expect(find.text('Net amount'), findsOneWidget);
    expect(find.text('Apply filters'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Invoice #1'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Invoice #1'), findsOneWidget);
  });

  group('InvoiceFormPageViewModel', () {
    test('loads route edit data and lookup data', () async {
      final invoicesActions = _FakeInvoicesActions()..invoice = _receipt(42);
      final categoriesActions = _FakeCategoriesActions();
      final suppliersActions = _FakeSuppliersActions();
      final viewModel = InvoiceFormPageViewModel(
        categoriesActions: categoriesActions,
        suppliersActions: suppliersActions,
        invoicesActions: invoicesActions,
        initialData: {'id': '42', 'controlled_invoice_number': 'CI-42'},
      );
      addTearDown(viewModel.dispose);

      final data = await viewModel.formData;
      expect(invoicesActions.requestedInvoiceId, 42);
      expect(data.invoice, same(invoicesActions.invoice));
      expect(data.categories.single.name, 'Travel');
      expect(data.suppliers.single.name, 'Acme');
      expect(viewModel.initialData?['controlled_invoice_number'], 'CI-42');
    });

    test('retry reloads lookup data after an initial failure', () async {
      final categoriesActions = _FakeCategoriesActions()..failFirstCall = true;
      final viewModel = InvoiceFormPageViewModel(
        categoriesActions: categoriesActions,
        suppliersActions: _FakeSuppliersActions(),
        invoicesActions: _FakeInvoicesActions(),
      );
      addTearDown(viewModel.dispose);

      await expectLater(viewModel.formData, throwsA(isA<StateError>()));
      viewModel.retry();
      final retriedData = await viewModel.formData;

      expect(retriedData.categories.single.name, 'Travel');
      expect(categoriesActions.calls, 2);
    });
  });
}

class _FailingInvoicesActions implements InvoicesActions {
  @override
  Future<InvoicePage> getInvoices({
    Map<String, dynamic>? filter,
    int pageSize = 10,
    int currentPage = 1,
  }) async => throw StateError('invoice service unavailable');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
