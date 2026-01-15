import 'package:mobile_app/data/api/api_client.dart';
import 'package:mobile_app/data/api/utils.dart';
import 'package:mobile_app/schema/vat_report_item.dart';

class VatReportApiRepository {
  final ApiClient apiClient;

  VatReportApiRepository(this.apiClient);

  Future<List<VatReportItem>> getVatReport({
    required String type,
    required int year,
    int? month,
  }) async {
    final headers = await getHeaders();
    final queryParams = {
      'type': type,
      'year': year.toString(),
      if (month != null) 'month': month.toString(),
    };
    final endpoint = Uri(path: '/vat-report', queryParameters: queryParams).toString();

    final response = await apiClient.get(endpoint, headers: headers);

    if (response is List) {
      return response.map((json) => VatReportItem.fromJson(json)).toList();
    } else {
      return [];
    }
  }
}
