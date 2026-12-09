import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/apis/statistics_api_repository.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/schema/statistics.dart';
import 'package:mobile_app/services/network_service.dart';

class StatisticsActions {
  final StatisticsApiRepository apiRepo;

  const StatisticsActions({required this.apiRepo});

  Future<List<int>> getYearsWithData() async {
    if (!await NetworkService.isOnline()) return [];
    return apiRepo.getYearsWithData();
  }

  Future<Map<String, dynamic>> getGlobalStatistics(int year) async {
    if (!await NetworkService.isOnline()) {
      return {
        'totalAmount': 0.0,
        'netAmount': 0.0,
        'totalVat': 0.0,
        'months': <String, double>{},
        'monthsNet': <String, double>{},
        'monthsVat': <String, double>{},
      };
    }
    return apiRepo.getGlobalStatistics(year);
  }

  Future<List<CategoryOrSupplierExpense>> getSupplierExpenses(int year) async {
    if (!await NetworkService.isOnline()) return [];
    return apiRepo.getSupplierExpenses(year);
  }

  Future<List<CategoryOrSupplierExpense>> getCategoryExpenses(int year) async {
    if (!await NetworkService.isOnline()) return [];
    return apiRepo.getCategoryExpenses(year);
  }

  Future<String?> exportInvoices(String currency, String type) async {
    if (!await NetworkService.isOnline()) return null;
    return apiRepo.exportInvoices(currency, type);
  }
}
