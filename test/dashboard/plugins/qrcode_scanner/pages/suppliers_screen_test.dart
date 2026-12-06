import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/screens/suppliers_screen.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/supplier.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/services/supplier_service.dart';
import 'package:mobile_app/managers/post_actions/paginated_post_type_crud_manager.dart';
import 'package:provider/provider.dart';

class _FakeSupplierService implements SupplierService {
  Map<String, dynamic>? requestedFilter;
  Map<String, dynamic>? requestedAnnotations;
  int? requestedPage;
  int? requestedPageSize;

  @override
  Future<PaginatedResult<Supplier>> getSuppliers({
    Map<String, dynamic>? filter,
    int pageSize = 10,
    int currentPage = 1,
    Map<String, dynamic>? annotate,
  }) async {
    requestedFilter = filter;
    requestedAnnotations = annotate;
    requestedPage = currentPage;
    requestedPageSize = pageSize;
    return PaginatedResult(
      totals: {'total': 1},
      instances: [
        Supplier(
          id: 12,
          name: 'Acme',
          slug: 'acme',
          totalAmount: 120,
          vat: 20,
          netAmount: 100,
        ),
      ],
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAuthService extends AuthService {
  _FakeAuthService() : super(baseUrl: '');

  @override
  Future<Map<String, dynamic>> getProfile() async => {'role': 'employee'};
}

void main() {
  testWidgets('filters suppliers and displays annotated columns', (
    tester,
  ) async {
    final supplierService = _FakeSupplierService();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<SupplierService>.value(value: supplierService),
          ChangeNotifierProvider<AuthService>.value(value: _FakeAuthService()),
        ],
        child: const MaterialApp(home: Scaffold(body: SuppliersScreen())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('List Suppliers'), findsOneWidget);
    expect(find.text('Acme'), findsOneWidget);
    expect(find.text('Total Amount'), findsOneWidget);
    expect(find.text('VAT'), findsOneWidget);
    expect(find.text('Net Amount'), findsOneWidget);
    expect(supplierService.requestedAnnotations, contains('total_amount'));
    expect(supplierService.requestedPage, 1);
    expect(supplierService.requestedPageSize, 10);

    await tester.enterText(find.byType(TextFormField), 'acme');
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();

    expect(supplierService.requestedFilter?['name'], {
      'type': 'string',
      'operator': 'contains',
      'value': 'acme',
    });
  });
}
