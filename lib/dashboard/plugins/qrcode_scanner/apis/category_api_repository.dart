import 'package:mobile_app/data/api/api_client.dart';
import 'package:mobile_app/data/api/paginated_post_type_crud_manager.dart';
import 'package:mobile_app/data/api/utils.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/category.dart';
import 'package:mobile_app/schema/statistics.dart';

class CategoryApiRepository extends PaginatedPostTypeCrudManager<Category> {
  CategoryApiRepository(ApiClient api)
    : super(
        api: api,
        baseUrl: '/categories',
        contentType: 'application/json',
        fieldsMapper: const {
          'name': {'type': 'string'},
        },
        fromJson: Category.fromJson,
        toJson: _categoryToJson,
      );

  Future<PaginatedResult<Category>> getPage({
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

  Future<List<Category>> getAll() async {
    final response = await api.get(
      '/all_categories',
      headers: await getHeaders(),
    );
    if (response is! Iterable) {
      throw const FormatException(
        'Expected all categories endpoint to return a list.',
      );
    }
    return response
        .map(
          (item) => Category.fromJson(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<List<CategoryOrSupplierExpense>> expenseStatistics({
    Map<String, dynamic>? params,
  }) async {
    final queryParams = <String, String>{
      'group_by': 'category',
      ...?params?.map((key, value) => MapEntry(key, value.toString())),
    };
    final response = await _getRawList(
      '/expenses_statistics',
      queryParams,
    );
    return response.map(CategoryOrSupplierExpense.fromJson).toList();
  }

  Future<List<Map<String, dynamic>>> _getRawList(
    String endpoint,
    Map<String, dynamic>? params,
  ) async {
    final query = params?.map((key, value) => MapEntry(key, value.toString()));
    final uri = Uri(path: endpoint, queryParameters: query);
    final response = await api.get(uri.toString(), headers: await getHeaders());
    if (response is! Iterable) {
      throw const FormatException(
        'Expected category statistics endpoint to return a list.',
      );
    }
    return response
        .map((item) => Map<String, dynamic>.from(item as Map))
        .toList();
  }

  Future<Category> getById(int id) async {
    return retrieve(id);
  }

  Future<Category> updateCategory(Category category) async {
    if (category.id == null) {
      throw ArgumentError('Cannot update category without an id.');
    }
    return update(category.id!, category);
  }
}

Map<String, dynamic> _categoryToJson(Category category) => category.toJson();
