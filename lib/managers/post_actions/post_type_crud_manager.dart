import 'abstract_post_type_crud_manager.dart';
import '../../managers/query_builder.dart';

class PostTypeCrudManager<T> extends AbstractPostTypeCrudManager<T> {
  PostTypeCrudManager({
    required super.api,
    required super.baseUrl,
    required super.contentType,
    required super.fieldsMapper,
    required super.fromJson,
    required super.toJson,
    super.headersProvider,
  });

  @override
  Future<List<T>> list({
    Map<String, dynamic>? filter,
    Map<String, dynamic>? annotate,
  }) async {
    final queryParts = <String>[
      jsonToFilter(filter),
      buildAnnotations(annotate),
    ].where((part) => part.isNotEmpty);
    final query = queryParts.join('&');
    final response = await api.get(
      query.isEmpty ? baseUrl : '$baseUrl?$query',
      headers: await headersProvider(),
    );

    final Iterable<dynamic> items;
    if (response is Iterable) {
      items = response;
    } else if (response is Map && response['instances'] is Iterable) {
      items = response['instances'] as Iterable;
    } else {
      throw const FormatException(
        'Expected list endpoint to return a list or an instances list.',
      );
    }

    return items
        .map((item) => fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }
}
