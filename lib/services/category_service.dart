import '../dashboard/plugins/qrcode_scanner/apis/category_api_repository.dart';
import '../data/api/paginated_post_type_crud_manager.dart';
import '../dashboard/plugins/qrcode_scanner/schema/category.dart';
import '../schema/statistics.dart';
import 'network_service.dart';

class CategoryService {
  final CategoryApiRepository apiRepo;

  CategoryService({required this.apiRepo});

  // ------------------------------------------------------------
  // GET LIST
  // ------------------------------------------------------------
  Future<PaginatedResult<Category>> getCategories({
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
      return const PaginatedResult<Category>(totals: {}, instances: []);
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
    return await apiRepo.updateCategory(category);
  }

  // ------------------------------------------------------------
  // DELETE
  // ------------------------------------------------------------
  Future<void> deleteCategory(int id) async {
    await apiRepo.delete(id);
  }
}
