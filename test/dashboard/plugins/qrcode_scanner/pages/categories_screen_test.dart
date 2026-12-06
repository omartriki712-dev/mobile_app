import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/screens/categories_screen.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/category.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/services/category_service.dart';
import 'package:mobile_app/managers/post_actions/paginated_post_type_crud_manager.dart';
import 'package:provider/provider.dart';

class _FakeCategoryService implements CategoryService {
  Map<String, dynamic>? requestedFilter;
  Map<String, dynamic>? requestedAnnotations;
  int? requestedPage;
  int? requestedPageSize;

  @override
  Future<PaginatedResult<Category>> getCategories({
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
        Category(
          id: 8,
          name: 'Books',
          slug: 'books',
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
  testWidgets('filters categories and displays annotated columns', (
    tester,
  ) async {
    final categoryService = _FakeCategoryService();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<CategoryService>.value(value: categoryService),
          ChangeNotifierProvider<AuthService>.value(value: _FakeAuthService()),
        ],
        child: const MaterialApp(home: Scaffold(body: CategoriesScreen())),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('List Categories'), findsOneWidget);
    expect(find.text('Books'), findsOneWidget);
    expect(find.text('Total Amount'), findsOneWidget);
    expect(find.text('VAT'), findsOneWidget);
    expect(find.text('Net Amount'), findsOneWidget);
    expect(categoryService.requestedAnnotations, contains('total_amount'));
    expect(categoryService.requestedPage, 1);
    expect(categoryService.requestedPageSize, 10);

    await tester.enterText(find.byType(TextFormField), 'books');
    await tester.tap(find.byTooltip('Search'));
    await tester.pumpAndSettle();

    expect(categoryService.requestedFilter?['name'], {
      'type': 'string',
      'operator': 'contains',
      'value': 'books',
    });
  });
}
