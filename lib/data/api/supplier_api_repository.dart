import '../../schema/supplier.dart';
import 'api_client.dart';

class SupplierApiRepository {
  final ApiClient api;

  SupplierApiRepository(this.api);

  // GET ALL
  Future<List<Supplier>> list() async {
    final response = await api.get('/suppliers');
    return (response as List).map((s) => Supplier.fromJson(s)).toList();
  }

  // GET BY ID
  Future<Supplier> getById(int id) async {
    final response = await api.get('/suppliers/$id');
    return Supplier.fromJson(response as Map<String, dynamic>);
  }

  // CREATE
  Future<Supplier> create(Supplier supplier) async {
    final response = await api.post('/suppliers', supplier.toJson());
    return Supplier.fromJson(response);
  }

  // UPDATE
  Future<Supplier> update(Supplier supplier) async {
    if (supplier.id == null) {
      throw Exception("Cannot update supplier without id");
    }
    final response =
    await api.put('/suppliers/${supplier.id}', headers: {'Content-Type': 'application/json'}, body: supplier.toJson());
    return Supplier.fromJson(response);
  }

  // DELETE
  Future<bool> delete(int id) async {
    await api.delete('/suppliers/$id');
    return true;
  }
}
