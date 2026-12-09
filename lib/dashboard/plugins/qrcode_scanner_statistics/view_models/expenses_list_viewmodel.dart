import 'package:mobile_app/dashboard/plugins/qrcode_scanner/actions/expenses_service.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/pages/schema/expense_page.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner_statistics/schema/expense.dart';
import 'package:mobile_app/core/view_models/base_view_model.dart';

class ExpensesListViewModel extends BaseViewModel {
  ExpensesListViewModel({required ExpensesService expensesService})
    : _expensesService = expensesService;

  static const int pageSize = 10;

  final ExpensesService _expensesService;
  final List<Expense> _expenses = [];
  int _currentPage = 0;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  Object? _error;

  List<Expense> get expenses => List.unmodifiable(_expenses);
  int get currentPage => _currentPage;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  Object? get error => _error;

  Future<void> loadExpenses({bool loadMore = false}) async {
    if (loadMore) {
      if (_isLoadingMore || _isLoading || !_hasMore) return;
      _isLoadingMore = true;
      _error = null;
    } else {
      _isLoading = true;
      _isLoadingMore = false;
      _error = null;
      _currentPage = 0;
      _hasMore = true;
      _expenses.clear();
    }
    notifyStateChanged();

    final requestedPage = loadMore ? _currentPage + 1 : 1;
    try {
      final ExpensePage page = await _expensesService.getExpenses(
        page: requestedPage,
        pageSize: pageSize,
      );
      if (isDisposed) return;
      _expenses.addAll(page.items);
      _currentPage = page.currentPage;
      _hasMore = page.hasMore;
      _isLoading = false;
      _isLoadingMore = false;
    } catch (error) {
      if (isDisposed) return;
      _error = error;
      _isLoading = false;
      _isLoadingMore = false;
    }
    notifyStateChanged();
  }
}
