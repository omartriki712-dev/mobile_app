import '../data/api/category_api_repository.dart';
import '../schema/category.dart';
import 'network_service.dart';

class CategoryService {
  final CategoryApiRepository apiRepo;

  CategoryService({required this.apiRepo});

  // ------------------------------------------------------------
  // GET LIST
  // ------------------------------------------------------------
  Future<List<Category>> getCategories({Map<String, dynamic>? params}) async {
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
  Future<Category?> getCategory(int id) async {
    final isOnline = await NetworkService.isOnline();

    if (isOnline) {
      return await apiRepo.getById(id);
    } else {
      return null;
    }
  }

  // ------------------------------------------------------------
  // CREATE
  // ------------------------------------------------------------
  Future<Category> createCategory(Category category) async {
    return await apiRepo.create(category);
  }

  // ------------------------------------------------------------
  // UPDATE
  // ------------------------------------------------------------
  Future<Category> updateCategory(Category category) async {
    return await apiRepo.update(category);
  }

  // ------------------------------------------------------------
  // DELETE
  // ------------------------------------------------------------
  Future<void> deleteCategory(int id) async {
    await apiRepo.delete(id);
  }
}
