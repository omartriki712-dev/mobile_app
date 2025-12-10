
import 'package:mobile_app/data/db/app_database.dart';

import '../data/api/supplier_api_repository.dart';
import '../data/db/daos/supplier_dao.dart';
import '../schema/supplier.dart';
import 'network_service.dart';

class SupplierService {
  final SupplierApiRepository apiRepo;
  final SupplierDao supplierDao;

  SupplierService({
    required this.apiRepo,
    required this.supplierDao,
  });

  // ------------------------------------------------------------
  // INTERNAL SYNC: Push all local → remote, then clear DB
  // ------------------------------------------------------------
  Future<void> syncAllLocalToServer() async {
    final isOnline = await NetworkService.isOnline();
    if (!isOnline) return;

    // 1. Load local suppliers
    final localSuppliers = await supplierDao.getAllSuppliers();

    // 2. Push them to API
    for (final supplier in localSuppliers) {
      await apiRepo.create(supplier);
    }

    // 3. After successful upload, clear local DB
    await supplierDao.clearAll();
  }

  // ------------------------------------------------------------
  // GET ALL
  // ------------------------------------------------------------
  Future<List<Supplier>> getSuppliers() async {
    final isOnline = await NetworkService.isOnline();

    if (isOnline) {
      await syncAllLocalToServer();
      return await apiRepo.list();
    } else {
      return await supplierDao.getAllSuppliers();
    }
  }

  // ------------------------------------------------------------
  // GET BY ID
  // ------------------------------------------------------------
  Future<Supplier?> getSupplierById(int id) async {
    final isOnline = await NetworkService.isOnline();

    if (isOnline) {
      await syncAllLocalToServer();
      return await apiRepo.getById(id);
    } else {
      return await supplierDao.getSupplierById(id);
    }
  }

  // ------------------------------------------------------------
  // CREATE
  // ------------------------------------------------------------
  Future<Supplier> createSupplier(Supplier supplier) async {
    final isOnline = await NetworkService.isOnline();

    if (isOnline) {
      await syncAllLocalToServer();
      return await apiRepo.create(supplier);
    } else {
      await supplierDao.insertSupplier(supplier as SupplierTableCompanion);
      return supplier;
    }
  }

  // ------------------------------------------------------------
  // UPDATE
  // ------------------------------------------------------------
  Future<Supplier> updateSupplier(Supplier supplier) async {
    final isOnline = await NetworkService.isOnline();

    if (isOnline) {
      await syncAllLocalToServer();
      return await apiRepo.update(supplier);
    } else {
      await supplierDao.updateSupplier(supplier);
      return supplier;
    }
  }

  // ------------------------------------------------------------
  // DELETE
  // ------------------------------------------------------------
  Future<void> deleteSupplier(int id) async {
    final isOnline = await NetworkService.isOnline();

    if (isOnline) {
      await syncAllLocalToServer();
      await apiRepo.delete(id);
    } else {
      await supplierDao.deleteSupplier(id);
    }
  }
}
