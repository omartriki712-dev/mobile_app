import '../../../../managers/post_actions/paginated_post_type_crud_manager.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/schema/statistics.dart';
import '../../../../services/network_service.dart';
import '../apis/supplier_api_repository.dart';
import '../schema/supplier.dart';

class SuppliersActions {
  final SupplierApiRepository apiRepo;

  SuppliersActions({required this.apiRepo});

  Future<PaginatedResult<Supplier>> getSuppliers({
    Map<String, dynamic>? filter,
    int pageSize = 10,
    int currentPage = 1,
  }) async {
    if (!await NetworkService.isOnline()) {
      return const PaginatedResult<Supplier>(totals: {}, instances: []);
    }
    return apiRepo.getPage(
      filter: filter,
      pageSize: pageSize,
      currentPage: currentPage,
    );
  }

  Future<List<Supplier>> getAllSuppliers() async {
    if (!await NetworkService.isOnline()) return [];
    return apiRepo.getAll();
  }

  Future<List<CategoryOrSupplierExpense>> getExpenseStatistics({
    Map<String, dynamic>? params,
  }) async {
    if (!await NetworkService.isOnline()) return [];
    return apiRepo.expenseStatistics(params: params);
  }

  Future<Supplier?> getSupplier(int id) async {
    if (!await NetworkService.isOnline()) return null;
    return apiRepo.getById(id);
  }

  Future<Supplier> createSupplier(Supplier supplier) =>
      apiRepo.create(supplier);

  Future<Supplier> updateSupplier(Supplier supplier) =>
      apiRepo.updateSupplier(supplier);

  Future<void> deleteSupplier(int id) async {
    await apiRepo.delete(id);
  }
}
