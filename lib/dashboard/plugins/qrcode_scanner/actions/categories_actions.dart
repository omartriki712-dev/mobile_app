import '../../../../managers/post_actions/paginated_post_type_crud_manager.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/schema/statistics.dart';
import '../../../../services/network_service.dart';
import '../apis/category_api_repository.dart';
import '../schema/category.dart';

class CategoriesActions {
  final CategoryApiRepository apiRepo;

  CategoriesActions({required this.apiRepo});

  Future<PaginatedResult<Category>> getCategories({
    Map<String, dynamic>? filter,
    int pageSize = 10,
    int currentPage = 1,
    Map<String, dynamic>? annotate,
  }) async {
    if (!await NetworkService.isOnline()) {
      return const PaginatedResult<Category>(totals: {}, instances: []);
    }
    return apiRepo.getPage(
      filter: filter,
      pageSize: pageSize,
      currentPage: currentPage,
      annotate: annotate,
    );
  }

  Future<List<Category>> getAllCategories() async {
    if (!await NetworkService.isOnline()) return [];
    return apiRepo.getAll();
  }

  Future<List<CategoryOrSupplierExpense>> getExpenseStatistics({
    Map<String, dynamic>? params,
  }) async {
    if (!await NetworkService.isOnline()) return [];
    return apiRepo.expenseStatistics(params: params);
  }

  Future<Category?> getCategory(int id) async {
    if (!await NetworkService.isOnline()) return null;
    return apiRepo.getById(id);
  }

  Future<Category> createCategory(Category category) =>
      apiRepo.create(category);

  Future<Category> updateCategory(Category category) =>
      apiRepo.updateCategory(category);

  Future<void> deleteCategory(int id) async {
    await apiRepo.delete(id);
  }
}
