import '../data/db/app_database.dart';
import '../data/api/category_api_repository.dart';
import '../data/db/daos/category_dao.dart';
import '../schema/category.dart';
import 'network_service.dart';

class CategoryService {
  final CategoryApiRepository apiRepo;
  final CategoryDao categoryDao;

  CategoryService({required this.apiRepo, required this.categoryDao});

  // ------------------------------------------------------------
  // INTERNAL METHOD: Sync local → remote and clear local DB
  // ------------------------------------------------------------
  Future<void> syncAllLocalToServer() async {
    final isOnline = await NetworkService.isOnline();
    if (!isOnline) return;

    // 1. Get all local categories
    final localCategories = await categoryDao.getAllCategories();

    // 2. Push to API
    for (final c in localCategories) {
      await apiRepo.create(c);
    }

    // 3. Clear local DB
    await categoryDao.clearAll();
  }

  // ------------------------------------------------------------
  // GET LIST
  // ------------------------------------------------------------
  Future<List<Category>> getCategories() async {
    final isOnline = await NetworkService.isOnline();

    if (isOnline) {
      // Sync before using API
      await syncAllLocalToServer();

      // Get from API
      return await apiRepo.list();
    } else {
      // Offline → use local DB
      return await categoryDao.getAllCategories();
    }
  }

  // ------------------------------------------------------------
  // GET BY ID
  // ------------------------------------------------------------
  Future<Category?> getCategory(int id) async {
    final isOnline = await NetworkService.isOnline();

    if (isOnline) {
      await syncAllLocalToServer();
      return await apiRepo.getById(id);
    } else {
      return await categoryDao.getCategoryById(id);
    }
  }

  // ------------------------------------------------------------
  // CREATE
  // ------------------------------------------------------------
  Future<Category> createCategory(Category category) async {
    final isOnline = await NetworkService.isOnline();

    if (isOnline) {
      await syncAllLocalToServer();
      return await apiRepo.create(category);
    } else {
      // Save locally for later sync
      await categoryDao.insertCategory(category as CategoryTableCompanion);
      return category;
    }
  }

  // ------------------------------------------------------------
  // UPDATE
  // ------------------------------------------------------------
  Future<Category> updateCategory(Category category) async {
    final isOnline = await NetworkService.isOnline();

    if (isOnline) {
      await syncAllLocalToServer();
      return await apiRepo.update(category);
    } else {
      await categoryDao.updateCategory(category);
      return category;
    }
  }

  // ------------------------------------------------------------
  // DELETE
  // ------------------------------------------------------------
  Future<void> deleteCategory(int id) async {
    final isOnline = await NetworkService.isOnline();

    if (isOnline) {
      await syncAllLocalToServer();
      await apiRepo.delete(id);
    } else {
      // delete local record
      await categoryDao.deleteCategory(id);
    }
  }
}
