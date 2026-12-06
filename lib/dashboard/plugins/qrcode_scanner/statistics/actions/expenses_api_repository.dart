import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/schema/expense_page.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/expense.dart';
import 'package:mobile_app/data/api/api_client.dart';
import 'package:mobile_app/managers/post_actions/paginated_post_type_crud_manager.dart';

class ExpensesApiRepository extends PaginatedPostTypeCrudManager<Expense> {
  final ApiClient apiClient;

  ExpensesApiRepository({required this.apiClient})
    : super(
        api: apiClient,
        baseUrl: '/expenses',
        contentType: 'application/json',
        fieldsMapper: const {},
        fromJson: Expense.fromJson,
        toJson: _expenseToJson,
      );

  Future<ExpensePage> getPage({
    int page = 1,
    int pageSize = 10,
    Map<String, dynamic>? params,
  }) async {
    final response = await paginatedList(
      filter: params,
      pageSize: pageSize,
      currentPage: page,
    );
    final total = int.tryParse(response.totals['total']?.toString() ?? '');
    return ExpensePage(
      items: response.instances,
      currentPage: page,
      pageSize: pageSize,
      hasMore: total == null
          ? response.instances.length == pageSize
          : page * pageSize < total,
    );
  }
}

Map<String, dynamic> _expenseToJson(Expense expense) => expense.toJson();
