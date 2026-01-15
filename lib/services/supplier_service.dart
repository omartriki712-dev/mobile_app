import '../data/api/supplier_api_repository.dart';
import '../schema/supplier.dart';
import 'network_service.dart';

class SupplierService {
  final SupplierApiRepository apiRepo;

  SupplierService({required this.apiRepo});

  // ------------------------------------------------------------
  // GET ALL
  // ------------------------------------------------------------
  Future<List<Supplier>> getSuppliers({Map<String, dynamic>? params}) async {
    final isOnline = await NetworkService.isOnline();
    if (isOnline) {
      return await apiRepo.list(params: params);
    } else {
      // Offline → use local DB
      return [];
    }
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
    return await apiRepo.update(supplier);
  }

  // ------------------------------------------------------------
  // DELETE
  // ------------------------------------------------------------
  Future<void> deleteSupplier(int id) async {
    await apiRepo.delete(id);
  }
}
