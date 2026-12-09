import '../../../../managers/post_actions/paginated_post_type_crud_manager.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/schema/statistics.dart';
import '../../../../services/network_service.dart';
import '../apis/category_api_repository.dart';
import '../schema/category.dart';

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
