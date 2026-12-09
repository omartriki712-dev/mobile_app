import '../../../../managers/post_actions/paginated_post_type_crud_manager.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/schema/statistics.dart';
import '../../../../services/network_service.dart';
import '../apis/supplier_api_repository.dart';
import '../schema/supplier.dart';

class SupplierService {
  final SupplierApiRepository apiRepo;

  SupplierService({required this.apiRepo});

  // ------------------------------------------------------------
  // GET ALL
  // ------------------------------------------------------------
  Future<PaginatedResult<Supplier>> getSuppliers({
    Map<String, dynamic>? filter,
    int pageSize = 10,
    int currentPage = 1,
    Map<String, dynamic>? annotate,
  }) async {
    final isOnline = await NetworkService.isOnline();
    if (isOnline) {
      return apiRepo.getPage(
        filter: filter,
        pageSize: pageSize,
        currentPage: currentPage,
        annotate: annotate,
      );
    } else {
      return const PaginatedResult<Supplier>(totals: {}, instances: []);
    }
  }

  Future<List<CategoryOrSupplierExpense>> getExpenseStatistics({
    Map<String, dynamic>? params,
  }) async {
    if (!await NetworkService.isOnline()) return [];
    return apiRepo.expenseStatistics(params: params);
  }

  // ------------------------------------------------------------
  // GET BY ID
  // ------------------------------------------------------------
  Future<Supplier?> getSupplierById(int id) async {
    return await apiRepo.getById(id);
  }

  // ------------------------------------------------------------
  // CREATE
  // ------------------------------------------------------------
  Future<Supplier> createSupplier(Supplier supplier) async {
    return await apiRepo.create(supplier);
  }

  // ------------------------------------------------------------
  // UPDATE
  // ------------------------------------------------------------
  Future<Supplier> updateSupplier(Supplier supplier) async {
    return await apiRepo.updateSupplier(supplier);
  }

  // ------------------------------------------------------------
  // DELETE
  // ------------------------------------------------------------
  Future<void> deleteSupplier(int id) async {
    await apiRepo.delete(id);
  }
}
