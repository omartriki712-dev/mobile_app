import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/supplier.dart';
import 'package:mobile_app/data/api/api_client.dart';
import 'package:mobile_app/managers/post_actions/paginated_post_type_crud_manager.dart';
import 'package:mobile_app/managers/utils.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/schema/statistics.dart';

class SupplierApiRepository extends PaginatedPostTypeCrudManager<Supplier> {
  SupplierApiRepository(ApiClient api, {super.headersProvider})
    : super(
        api: api,
        baseUrl: '/suppliers',
        contentType: 'application/json',
        fieldsMapper: const {
          'name': {'type': 'string'},
        },
        fromJson: Supplier.fromJson,
        toJson: _supplierToJson,
      );

  Future<PaginatedResult<Supplier>> getPage({
    Map<String, dynamic>? filter,
    int pageSize = 10,
    int currentPage = 1,
    Map<String, dynamic>? annotate,
  }) {
    return paginatedList(
      filter: filter,
      pageSize: pageSize,
      currentPage: currentPage,
      annotate: annotate,
    );
  }

  /// Kept for callers that used the repository's previous method name.
  @override
  Future<List<Supplier>> list({
    Map<String, dynamic>? filter,
    Map<String, dynamic>? annotate,
  }) async {
    final result = await getPage(filter: filter, annotate: annotate);
    return result.instances;
  }

  Future<List<Supplier>> getAll() async {
    final response = await api.get(
      '/all_suppliers',
      headers: await getHeaders(),
    );
    if (response is! Iterable) {
      throw const FormatException(
        'Expected all suppliers endpoint to return a list.',
      );
    }
    return response
        .map(
          (item) => Supplier.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<List<CategoryOrSupplierExpense>> expenseStatistics({
    Map<String, dynamic>? params,
  }) async {
    final queryParams = <String, dynamic>{
      'group_by[supplier]': 'id,name',
      'filter[supplier][isnull]': false,
      'annotate[total_amount:total_amount]': 'sum',
      'annotate[net_amount:net_amount]': 'sum',
      'annotate[vat:vat]': 'sum',
    };
    if (params != null) {
      for (final entry in params.entries) {
        final filterPath = entry.key == 'year' ? 'date][year' : entry.key;
        queryParams['filter[$filterPath]'] = entry.value;
      }
    }
    final response = await _getRawList('/expenses', queryParams);
    return response.map(CategoryOrSupplierExpense.fromJson).toList();
  }

  Future<List<Map<String, dynamic>>> _getRawList(
    String endpoint,
    Map<String, dynamic>? params,
  ) async {
    final query = params?.map((key, value) => MapEntry(key, value.toString()));
    final uri = Uri(path: endpoint, queryParameters: query);
    final response = await api.get(
      uri.toString(),
      headers: await headersProvider(),
    );
    if (response is! Map || response['instances'] is! Iterable) {
      throw const FormatException(
        'Expected expenses endpoint to return grouped instances.',
      );
    }
    return (response['instances'] as Iterable)
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  Future<Supplier> getById(int id) => retrieve(id);

  Future<Supplier> updateSupplier(Supplier supplier) {
    if (supplier.id == null) {
      throw ArgumentError('Cannot update supplier without an id.');
    }
    return update(supplier.id!, supplier);
  }
}

Map<String, dynamic> _supplierToJson(Supplier supplier) => supplier.toJson();
