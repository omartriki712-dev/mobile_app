import 'package:mobile_app/data/api/utils.dart';

import '../../schema/supplier.dart';
import 'api_client.dart';

class SupplierApiRepository {
  final ApiClient api;

  SupplierApiRepository(this.api);

  // GET ALL
  Future<List<Supplier>> list({Map<String, dynamic>? params}) async {
    final headers = await getHeaders();
    late String url = '/suppliers';
    if (params != null) {
      final result = params.entries.map((e) => "${e.key}=${e.value}").join("&");
      url += '?$result';
    }
    final response = await api.get(url, headers: headers);
    return (response as List).map((s) => Supplier.fromJson(s)).toList();
  }

  // GET BY ID
  Future<Supplier> getById(int id) async {
    final headers = await getHeaders();
    final response = await api.get('/suppliers/$id', headers: headers);
    return Supplier.fromJson(response as Map<String, dynamic>);
  }

  // CREATE
  Future<Supplier> create(Supplier supplier) async {
    final headers = await getHeaders();
    final response = await api.post(
      '/suppliers',
      headers: headers,
      supplier.toJson(),
    );
    return Supplier.fromJson(response);
  }

  // UPDATE
  Future<Supplier> update(Supplier supplier) async {
    final headers = await getHeaders();
    if (supplier.id == null) {
      throw Exception("Cannot update supplier without id");
    }
    final response = await api.put(
      '/suppliers/${supplier.id}',
      headers: headers,
      body: supplier.toJson(),
    );
    return Supplier.fromJson(response);
  }

  // DELETE
  Future<bool> delete(int id) async {
    final headers = await getHeaders();
    await api.delete('/suppliers/$id', headers: headers);
    return true;
  }
}
