import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/schema/expense_page.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/actions/expenses_api_repository.dart';

import '../../../../services/network_service.dart';

class ExpensesService {
  final ExpensesApiRepository apiRepo;

  ExpensesService({required this.apiRepo});

  Future<ExpensePage> getExpenses({
    int page = 1,
    int pageSize = 10,
    Map<String, dynamic>? params,
  }) async {
    if (!await NetworkService.isOnline()) {
      return ExpensePage(
        items: const [],
        currentPage: page,
        pageSize: pageSize,
        hasMore: false,
      );
    }
    return apiRepo.getPage(page: page, pageSize: pageSize, params: params);
  }
}
