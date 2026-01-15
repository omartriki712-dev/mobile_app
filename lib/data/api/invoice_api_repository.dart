import 'package:mobile_app/data/api/api_client.dart';
import 'package:mobile_app/data/api/utils.dart';
import 'package:mobile_app/schema/receipt.dart';

class InvoiceApiRepository {
  final ApiClient apiClient;
  final String _endpoint = '/invoices'; // Assuming your invoice API endpoint

  InvoiceApiRepository({required this.apiClient});

  Future<List<Receipt>> list() async {
    final responseData = await apiClient.get(
      _endpoint,
      headers: await getHeaders(),
    );
    if (responseData != null && responseData is Iterable) {
      Iterable l = responseData;
      return List<Receipt>.from(l.map((model) => Receipt.fromJson(model)));
    } else if (responseData != null && responseData.isNotEmpty) {
      return [];
    } else {
      throw Exception('Failed to load invoices or no data found.');
    }
  }

  Future<List<Receipt>> getExpenses() async {
    final responseData = await apiClient.get(
      '/expenses',
      headers: await getHeaders(),
    );
    if (responseData != null && responseData is Iterable) {
      Iterable l = responseData;
      return List<Receipt>.from(l.map((model) => Receipt.fromJson(model)));
    } else if (responseData != null && responseData.isNotEmpty) {
      return [];
    } else {
      throw Exception('Failed to load invoices or no data found.');
    }
  }

  Future<Receipt?> getById(int id) async {
    final responseData = await apiClient.get(
      '$_endpoint/$id',
      headers: await getHeaders(),
    );
    if (responseData != null && responseData.isNotEmpty) {
      return Receipt.fromJson(responseData);
    } else if (responseData == null) {
      return null;
    } else {
      throw Exception('Failed to load invoice or no data found.');
    }
  }

  Future<Map<String, dynamic>?> create(Receipt receipt) async {
    final responseData = await apiClient.post(
      _endpoint,
      receipt.toJson(), // ApiClient.post expects Map<String, dynamic>
      headers: await getHeaders(),
    ); // ApiClient.post returns dynamic (Map<String, dynamic> on success)
    if (responseData != null && responseData is Map<String, dynamic>) {
      return {};
    } else {
      throw Exception('Failed to create invoice or invalid response.');
    }
  }

  Future<Map<String, dynamic>?> update(Receipt receipt) async {
    if (receipt.controlledInvoiceNumber == null) {
      throw Exception(
        'Cannot update invoice without a controlledInvoiceNumber (ID)',
      );
    }
    final responseData = await apiClient.post(
      '/update_invoice',
      receipt.toJson(), // ApiClient.put expects dynamic body
      headers: await getHeaders(),
    ); // ApiClient.put returns Map<String, dynamic>
    if (responseData.isNotEmpty) {
      return responseData;
    } else {
      return {
        'message': 'Failed to update invoice or invalid response.',
        'status': 500,
      };
    }
  }

  Future<Map<String, dynamic>> delete(int id, {String? accessToken}) async {
    return await apiClient.post(
      '/delete_invoice',
      {'id': id},
      headers: await getHeaders(),
    ); // ApiClient.delete returns dynamic (Map<String, dynamic>? or null)
  }

  Future<Map<String, dynamic>> getGlobalStatistics({
    Map<String, dynamic>? params,
  }) async {
    late String url = '/yearly-statistics';
    if (params != null) {
      final result = params.entries.map((e) => "${e.key}=${e.value}").join("&");
      url += '?$result';
    }
    return await apiClient.get(url, headers: await getHeaders());
  }

  Future<Map<String, dynamic>> getVatReport(
      {int? year, int? month, int? quarter}) async {
    final Map<String, dynamic> params = {};
    if (year != null) params['year'] = year.toString();
    if (month != null) params['month'] = month.toString();
    if (quarter != null) params['quarter'] = quarter.toString();

    String url = '/vat-report';
    if (params.isNotEmpty) {
      final queryString = Uri(queryParameters: params).query;
      url += '?$queryString';
    }

    return await apiClient.get(url, headers: await getHeaders());
  }

  Future<Map<String, dynamic>?> getFormMetaData() async {
    return (await apiClient.get(
      '/form_metadata',
      headers: await getHeaders(),
    ))!;
  }
}
