import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/vat_report_item.dart';
import 'package:mobile_app/data/api/vat_report_api_repository.dart';

class VatReportService {
  final VatReportApiRepository apiRepo;

  VatReportService({required this.apiRepo});

  Future<List<VatReportItem>> getVatReport({
    required String type,
    required int year,
    int? month,
  }) {
    return apiRepo.getVatReport(type: type, year: year, month: month);
  }
}
