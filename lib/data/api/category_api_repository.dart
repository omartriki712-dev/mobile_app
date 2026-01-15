import 'package:mobile_app/data/api/utils.dart';
import '../../schema/category.dart';
import 'api_client.dart';

class CategoryApiRepository {
  final ApiClient api;

  CategoryApiRepository(this.api);

  // GET ALL
  Future<List<Category>> list({Map<String, dynamic>? params}) async {
    late String url = '/categories';
    if (params != null) {
      final result = params.entries.map((e) => "${e.key}=${e.value}").join("&");
      url += '?$result';
    }
    final response = await api.get(url, headers: await getHeaders());
    return (response as List).map((s) => Category.fromJson(s)).toList();
  }

  // GET BY ID
  Future<Category> getById(int id) async {
    final headers = await getHeaders();
    final response = await api.get('/categories/$id', headers: headers);
    return Category.fromJson(response as Map<String, dynamic>);
  }

  // CREATE
  Future<Category> create(Category category) async {
    final headers = await getHeaders();
    final response = await api.post(
      '/categories',
      category.toJson(),
      headers: headers,
    );
    return Category.fromJson(response);
  }

  // UPDATE
  Future<Category> update(Category category) async {
    final headers = await getHeaders();
    if (category.id == null) {
      throw Exception("Cannot update supplier without id");
    }
    final response = await api.put(
      '/categories/${category.id}',
      headers: headers,
      body: category.toJson(),
    );
    return Category.fromJson(response);
  }

  // DELETE
  Future<bool> delete(int id) async {
    final headers = await getHeaders();
    await api.delete('/categories/$id', headers: headers);
    return true;
  }
}
