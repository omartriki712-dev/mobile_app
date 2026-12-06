import 'package:flutter/foundation.dart' show ChangeNotifier;
import 'package:mobile_app/auth/actions/auth_service.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/schema/category.dart';
import 'package:mobile_app/dashboard/plugins/qrcode_scanner/services/category_service.dart';

class CategoriesScreenViewModel extends ChangeNotifier {
  CategoriesScreenViewModel({
    required CategoryService categoryService,
    required AuthService authService,
  }) : _categoryService = categoryService,
       _authService = authService;

  static const aggregateAnnotations = {
    'total_amount': {'expenses__total_amount': 'sum'},
    'net_amount': {'expenses__net_amount': 'sum'},
    'vat': {'expenses__vat': 'sum'},
  };

  final CategoryService _categoryService;
  final AuthService _authService;

  List<Category> _categories = [];
  int _pageSize = 10;
  int _currentPage = 1;
  int _total = 0;
  bool _hasNextPage = false;
  bool _isAdmin = false;
  bool _isLoading = true;
  bool _roleLoaded = false;
  int _loadGeneration = 0;
  int _lastRequestedPage = 1;
  bool _disposed = false;
  Object? _error;

  List<Category> get categories => _categories;
  int get pageSize => _pageSize;
  int get currentPage => _currentPage;
  int get total => _total;
  bool get hasNextPage => _hasNextPage;
  bool get isAdmin => _isAdmin;
  bool get isLoading => _isLoading;
  int get lastRequestedPage => _lastRequestedPage;
  Object? get error => _error;

  Future<void> loadCategories({
    int? page,
    String name = '',
    bool refreshRole = false,
  }) async {
    final requestGeneration = ++_loadGeneration;
    final requestedPage = page ?? _currentPage;
    _lastRequestedPage = requestedPage;
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      if (!_roleLoaded || refreshRole) {
        final profile = await _authService.getProfile();
        if (_isStale(requestGeneration)) return;
        _isAdmin = profile['role']?.toString().toLowerCase() == 'admin';
        _roleLoaded = true;
      }

      final filter = <String, dynamic>{};
      final trimmedName = name.trim();
      if (trimmedName.isNotEmpty) {
        filter['name'] = {
          'type': 'string',
          'operator': 'contains',
          'value': trimmedName,
        };
      }

      final result = await _categoryService.getCategories(
        filter: filter,
        pageSize: _pageSize,
        currentPage: requestedPage,
        annotate: _isAdmin ? null : aggregateAnnotations,
      );
      if (_isStale(requestGeneration)) return;

      final totalIsAvailable = result.totals.containsKey('total');
      final total = int.tryParse(result.totals['total']?.toString() ?? '') ?? 0;
      _categories = result.instances;
      _currentPage = requestedPage;
      _total = total;
      _hasNextPage = totalIsAvailable
          ? requestedPage * _pageSize < total
          : result.instances.length == _pageSize;
      _isLoading = false;
      notifyListeners();
    } catch (error) {
      if (_isStale(requestGeneration)) return;
      _error = error;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> changePageSize(int? pageSize, {required String name}) async {
    if (pageSize == null || pageSize == _pageSize) return;
    _pageSize = pageSize;
    await loadCategories(page: 1, name: name);
  }

  bool _isStale(int generation) => _disposed || generation != _loadGeneration;

  @override
  void dispose() {
    _disposed = true;
    _loadGeneration++;
    super.dispose();
  }
}
