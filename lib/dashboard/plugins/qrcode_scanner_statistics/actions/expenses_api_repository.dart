import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/schema/expense.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/schema/expense_page.dart';
import 'package:mobile_app/data/api/api_client.dart';
import 'package:mobile_app/managers/post_actions/paginated_post_type_crud_manager.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/schema/statistics.dart';

class ExpensesApiRepository extends PaginatedPostTypeCrudManager<Expense> {
  final ApiClient apiClient;

  ExpensesApiRepository({required this.apiClient, super.headersProvider})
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

  Future<List<PerYear>> getExpenseTotalsPerYear() async {
    final rows = await _getStatisticsList(
      '/expenses',
      params: {
        'group_by[date]': 'year',
        'annotate[total_amount:total_amount]': 'sum',
        'annotate[net_amount:net_amount]': 'sum',
        'annotate[vat:vat]': 'sum',
      },
    );
    return rows.map(PerYear.fromJson).toList();
  }

  Future<List<PerMonth>> getExpenseTotalsPerMonth(int year) async {
    final rows = await _getStatisticsList(
      '/expenses',
      params: {
        'filter[date][year]': year,
        'group_by[date]': 'month',
        'annotate[total_amount:total_amount]': 'sum',
        'annotate[net_amount:net_amount]': 'sum',
        'annotate[vat:vat]': 'sum',
      },
    );
    return rows.map(PerMonth.fromJson).toList();
  }

  Future<List<Map<String, dynamic>>> _getStatisticsList(
    String endpoint, {
    Map<String, dynamic>? params,
  }) async {
    final query = params?.map((key, value) => MapEntry(key, value.toString()));
    final uri = Uri(path: endpoint, queryParameters: query);
    final response = await apiClient.get(
      uri.toString(),
      headers: await headersProvider(),
    );
    if (response is! Map || response['instances'] is! Iterable) {
      throw FormatException('Expected $endpoint to return grouped instances.');
    }
    return (response['instances'] as Iterable)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }
}

Map<String, dynamic> _expenseToJson(Expense expense) => expense.toJson();
