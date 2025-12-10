import '../../schema/category.dart';

import 'api_client.dart';

class CategoryApiRepository {
  final ApiClient api;

  CategoryApiRepository(this.api);

  // GET ALL
  Future<List<Category>> list() async {
    final response = await api.get('/categories', headers: {

    });
    return (response as List).map((s) => Category.fromJson(s)).toList();
  }

  // GET BY ID
  Future<Category> getById(int id) async {
    final response = await api.get('/categories/$id');
    return Category.fromJson(response as Map<String, dynamic>);
  }

  // CREATE
  Future<Category> create(Category category) async {
    final response = await api.post('/categories', category.toJson());
    return Category.fromJson(response);
  }

  // UPDATE
  Future<Category> update(Category category) async {
    if (category.id == null) {
      throw Exception("Cannot update supplier without id");
    }
    final response =
    await api.put('/categories/${category.id}', headers: {'Content-Type': 'application/json'}, body: category.toJson());
    return Category.fromJson(response);
  }

  // DELETE
  Future<bool> delete(int id) async {
    await api.delete('/categories/$id');
    return true;
  }
}