import 'package:mobile_app/data/api/api_client.dart';
import 'package:mobile_app/schema/receipt.dart'; // Assuming Receipt is your invoice model

class InvoiceApiRepository {
  final ApiClient apiClient;
  final String _endpoint = '/invoices'; // Assuming your invoice API endpoint

  InvoiceApiRepository({
    required this.apiClient,
  });

  Map<String, String> _getHeaders(String? accessToken) {
    final Map<String, String> headers = {'Content-Type': 'application/json'};
    if (accessToken != null) {
      headers['Authorization'] = 'Bearer $accessToken';
    }
    return headers;
  }

  Future<List<Receipt>> list({String? accessToken}) async {
    final responseData = await apiClient.get(
      _endpoint,
      headers: _getHeaders(accessToken),
    ); // ApiClient.get returns Map<String, dynamic>?

    if (responseData != null && responseData['data'] is Iterable) {
      Iterable l = responseData['data'] as Iterable;
      return List<Receipt>.from(l.map((model) => Receipt.fromJson(model)));
    } else if (responseData != null && responseData.isNotEmpty) {
      // If the API returns a single object but list() is called (e.g., empty data still returns a map)
      // or if data is not under 'data' key but directly iterable.
      // This is a fallback/assumption, adjust based on actual API response for an empty list
      return [];
    } else {
      // No data or error from API client already handled by ApiException
      throw Exception('Failed to load invoices or no data found.');
    }
  }

  Future<Receipt?> getById(int id, {String? accessToken}) async {
    final responseData = await apiClient.get(
      '$_endpoint/$id',
      headers: _getHeaders(accessToken),
    ); // ApiClient.get returns Map<String, dynamic>?

    if (responseData != null && responseData.isNotEmpty) {
      return Receipt.fromJson(responseData);
    } else if (responseData == null) {
      return null; // Not found (if ApiClient returns null for 404 or empty response)
    } else {
      throw Exception('Failed to load invoice or no data found.');
    }
  }

  Future<Receipt?> create(Receipt receipt, {String? accessToken}) async {
    final responseData = await apiClient.post(
      _endpoint,
      receipt.toJson(), // ApiClient.post expects Map<String, dynamic>
      headers: _getHeaders(accessToken),
    ); // ApiClient.post returns dynamic (Map<String, dynamic> on success)

    if (responseData != null && responseData is Map<String, dynamic>) {
      return Receipt.fromJson(responseData);
    } else {
      throw Exception('Failed to create invoice or invalid response.');
    }
  }

  Future<Receipt?> update(Receipt receipt, {String? accessToken}) async {
    if (receipt.controlledInvoiceNumber == null) {
      throw Exception('Cannot update invoice without a controlledInvoiceNumber (ID)');
    }
    final responseData = await apiClient.put(
      '$_endpoint/${receipt.controlledInvoiceNumber}',
      body: receipt.toJson(), // ApiClient.put expects dynamic body
      headers: _getHeaders(accessToken),
    ); // ApiClient.put returns Map<String, dynamic>

    if (responseData != null && responseData.isNotEmpty) {
      return Receipt.fromJson(responseData);
    } else {
      throw Exception('Failed to update invoice or invalid response.');
    }
  }

  Future<void> delete(int id, {String? accessToken}) async {
    final responseData = await apiClient.delete(
      '$_endpoint/$id',
      headers: _getHeaders(accessToken),
    ); // ApiClient.delete returns dynamic (Map<String, dynamic>? or null)

    // ApiClient.delete throws ApiException for non-2xx codes.
    // If it returns null or an empty map, it implies success (e.g., 204 No Content).
    if (responseData != null) {
      // Optionally check for specific success messages if API returns them for 2xx
    }
  }
}
