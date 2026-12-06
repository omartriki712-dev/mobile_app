import '../query_builder.dart';
import 'abstract_post_type_crud_manager.dart';

class PaginatedResult<T> {
  final Map<String, dynamic> totals;
  final List<T> instances;

  const PaginatedResult({required this.totals, required this.instances});

  factory PaginatedResult.fromJson(
    dynamic value,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (value is! Map ||
        value['instances'] is! Iterable ||
        value['totals'] is! Map) {
      throw const FormatException(
        'Expected paginated response to contain totals and instances.',
      );
    }
    return PaginatedResult(
      totals: Map<String, dynamic>.from(value['totals'] as Map),
      instances: (value['instances'] as Iterable)
          .map((item) => fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
    );
  }
}

class PaginatedPostTypeCrudManager<T> extends AbstractPostTypeCrudManager<T> {
  PaginatedPostTypeCrudManager({
    required super.api,
    required super.baseUrl,
    required super.contentType,
    required super.fieldsMapper,
    required super.fromJson,
    required super.toJson,
    super.headersProvider,
  });

  Future<PaginatedResult<T>> paginatedList({
    Map<String, dynamic>? filter,
    int? pageSize,
    int? currentPage,
    Map<String, dynamic>? annotate,
    Map<String, dynamic>? aggregate,
  }) async {
    final queryParts = <String>[
      jsonToFilter(filter),
      if (pageSize != null) 'pageSize=$pageSize',
      if (currentPage != null) 'page=$currentPage',
      buildAnnotations(annotate),
      buildAggregations(aggregate),
    ].where((part) => part.isNotEmpty);
    final query = queryParts.join('&');
    final response = await api.get(
      query.isEmpty ? baseUrl : '$baseUrl?$query',
      headers: await headersProvider(),
    );
    return PaginatedResult<T>.fromJson(response, fromJson);
  }
}
